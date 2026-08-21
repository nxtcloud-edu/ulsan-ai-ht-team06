import math
from datetime import date, datetime, timedelta
from typing import Optional
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Depends, HTTPException, Query

from app.database import get_conn

router = APIRouter(prefix="/api/karaokes", tags=["karaokes"])

SEOUL = ZoneInfo("Asia/Seoul")
DEFAULT_LAT = 35.5384
DEFAULT_LNG = 129.3114


def _haversine(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Return distance in km between two points."""
    R = 6371.0
    rlat1, rlat2 = math.radians(lat1), math.radians(lat2)
    dlat = math.radians(lat2 - lat1)
    dlng = math.radians(lng2 - lng1)
    a = math.sin(dlat / 2) ** 2 + math.cos(rlat1) * math.cos(rlat2) * math.sin(dlng / 2) ** 2
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


@router.get("")
def list_karaokes(
    lat: Optional[float] = Query(None),
    lng: Optional[float] = Query(None),
    conn: psycopg.Connection = Depends(get_conn),
):
    # lat and lng must be supplied together
    if (lat is None) != (lng is None):
        raise HTTPException(status_code=422, detail="lat and lng must be supplied together")
    ref_lat = lat if lat is not None else DEFAULT_LAT
    ref_lng = lng if lng is not None else DEFAULT_LNG

    now_seoul = datetime.now(SEOUL)
    current_hour = now_seoul.hour
    today = now_seoul.date()

    cur = conn.execute("SELECT id, name, address, lat, lng, phone, open_hour, close_hour, thumbnail, songs_per_1000 FROM karaokes")
    venues = cur.fetchall()

    results = []
    for v in venues:
        vid, name, address, vlat, vlng, phone, open_hour, close_hour, thumbnail, songs_per_1000 = v
        distance = _haversine(ref_lat, ref_lng, vlat, vlng)

        # available_rooms: rooms free during current Seoul hour
        if current_hour < open_hour or current_hour >= close_hour:
            available_rooms = 0
        else:
            # Count total rooms for this venue
            total_rooms_row = conn.execute(
                "SELECT COUNT(*) FROM rooms WHERE karaoke_id = %s", (vid,)
            ).fetchone()
            total_rooms = total_rooms_row[0]

            # Count rooms booked at this hour today
            booked_row = conn.execute(
                """SELECT COUNT(DISTINCT r.room_id) FROM reservations r
                   JOIN rooms rm ON rm.id = r.room_id
                   WHERE rm.karaoke_id = %s AND r.res_date = %s
                   AND r.start_hour <= %s AND r.end_hour > %s
                   AND r.status = 'booked'""",
                (vid, today, current_hour, current_hour),
            ).fetchone()
            booked_rooms = booked_row[0]
            available_rooms = total_rooms - booked_rooms

        results.append({
            "id": vid,
            "name": name,
            "address": address,
            "lat": vlat,
            "lng": vlng,
            "phone": phone,
            "open_hour": open_hour,
            "close_hour": close_hour,
            "thumbnail": thumbnail,
            "coin_price": 1000,
            "songs_per_1000": songs_per_1000,
            "distance_km": round(distance, 2),
            "available_rooms": available_rooms,
        })

    results.sort(key=lambda x: x["distance_km"])
    return results


@router.get("/{karaoke_id}")
def get_karaoke(karaoke_id: int, conn: psycopg.Connection = Depends(get_conn)):
    row = conn.execute(
        "SELECT id, name, address, lat, lng, phone, open_hour, close_hour, thumbnail, songs_per_1000 FROM karaokes WHERE id = %s",
        (karaoke_id,),
    ).fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    vid, name, address, vlat, vlng, phone, open_hour, close_hour, thumbnail, songs_per_1000 = row

    rooms = conn.execute(
        "SELECT id, name, room_type, capacity FROM rooms WHERE karaoke_id = %s ORDER BY id",
        (karaoke_id,),
    ).fetchall()

    return {
        "karaoke": {
            "id": vid,
            "name": name,
            "address": address,
            "lat": vlat,
            "lng": vlng,
            "phone": phone,
            "open_hour": open_hour,
            "close_hour": close_hour,
            "thumbnail": thumbnail,
            "coin_price": 1000,
            "songs_per_1000": songs_per_1000,
        },
        "rooms": [
            {"id": r[0], "name": r[1], "room_type": r[2], "capacity": r[3]}
            for r in rooms
        ],
    }


@router.get("/{karaoke_id}/availability")
def get_availability(
    karaoke_id: int,
    date: str = Query(...),
    conn: psycopg.Connection = Depends(get_conn),
):
    # Validate venue exists
    venue_row = conn.execute(
        "SELECT open_hour, close_hour FROM karaokes WHERE id = %s", (karaoke_id,)
    ).fetchone()
    if not venue_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    open_hour, close_hour = venue_row

    # Parse and validate date
    try:
        req_date = datetime.strptime(date, "%Y-%m-%d").date()
    except ValueError:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    max_date = today + timedelta(days=6)

    if req_date < today or req_date > max_date:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Get rooms
    rooms = conn.execute(
        "SELECT id FROM rooms WHERE karaoke_id = %s ORDER BY id", (karaoke_id,)
    ).fetchall()

    # Get booked reservations for this date
    reservations = conn.execute(
        """SELECT room_id, start_hour, end_hour FROM reservations
           WHERE room_id IN (SELECT id FROM rooms WHERE karaoke_id = %s)
           AND res_date = %s AND status = 'booked'""",
        (karaoke_id, req_date),
    ).fetchall()

    # Build booked set: (room_id, hour)
    booked_set = set()
    for room_id, sh, eh in reservations:
        for h in range(sh, eh):
            booked_set.add((room_id, h))

    slots = []
    for (room_id,) in rooms:
        for h in range(open_hour, close_hour):
            status = "booked" if (room_id, h) in booked_set else "available"
            slots.append({"room_id": room_id, "hour": h, "status": status})

    return {
        "date": date,
        "open_hour": open_hour,
        "close_hour": close_hour,
        "slots": slots,
    }
