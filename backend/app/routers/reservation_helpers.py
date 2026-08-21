"""
Shared reservation logic for endpoints 6, 8, and 17.
Factored out so both reservations.py and assistant.py call the same validation.
"""
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import psycopg
from fastapi import HTTPException

SEOUL = ZoneInfo("Asia/Seoul")


def _build_reservation_response(conn, res_row) -> dict:
    """Build a Reservation response object from a reservations row."""
    res_id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at = res_row

    room = conn.execute(
        "SELECT id, name, room_type, capacity FROM rooms WHERE id = %s", (room_id,)
    ).fetchone()

    karaoke = conn.execute(
        "SELECT k.id, k.name, k.address FROM karaokes k JOIN rooms r ON r.karaoke_id = k.id WHERE r.id = %s",
        (room_id,),
    ).fetchone()

    return {
        "id": res_id,
        "res_date": res_date.isoformat() if hasattr(res_date, "isoformat") else str(res_date),
        "start_hour": start_hour,
        "end_hour": end_hour,
        "party_size": party_size,
        "status": status,
        "room": {
            "id": room[0],
            "name": room[1],
            "room_type": room[2],
            "capacity": room[3],
        },
        "karaoke": {
            "id": karaoke[0],
            "name": karaoke[1],
            "address": karaoke[2],
        },
    }


def create_reservation_logic(args: dict, user: dict, conn) -> dict:
    """
    Create a reservation. Raises HTTPException on validation failure.
    Returns the reservation response dict on success.
    Reuses the exact validation and error codes of endpoint 6.
    """
    # Extract and validate args
    try:
        room_id = int(args["room_id"])
        res_date_str = str(args["res_date"])
        start_hour = int(args["start_hour"])
        end_hour = int(args["end_hour"])
        party_size = int(args["party_size"])
    except (KeyError, ValueError, TypeError):
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Parse date
    try:
        req_date = datetime.strptime(res_date_str, "%Y-%m-%d").date()
    except ValueError:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    max_date = today + timedelta(days=6)

    if req_date < today or req_date > max_date:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Duration check
    duration = end_hour - start_hour
    if duration < 1 or duration > 3:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Get room and venue info
    room_row = conn.execute(
        "SELECT r.id, r.capacity, r.karaoke_id FROM rooms r WHERE r.id = %s", (room_id,)
    ).fetchone()
    if not room_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    _, capacity, karaoke_id = room_row

    # Get venue hours
    venue_row = conn.execute(
        "SELECT open_hour, close_hour FROM karaokes WHERE id = %s", (karaoke_id,)
    ).fetchone()
    open_hour, close_hour = venue_row

    # Validate hours within venue operating hours
    if start_hour < open_hour or end_hour > close_hour:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Validate party size
    if party_size > capacity:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    if party_size < 1:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Insert reservation - let DB exclusion constraint handle overlap
    try:
        row = conn.execute(
            """INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
               VALUES (%s, %s, %s, %s, %s, %s, 'booked')
               RETURNING id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at""",
            (room_id, user["id"], req_date, start_hour, end_hour, party_size),
        ).fetchone()
    except psycopg.errors.ExclusionViolation:
        raise HTTPException(status_code=409, detail="slot_unavailable")

    return _build_reservation_response(conn, row)


def cancel_reservation_logic(args: dict, user: dict, conn) -> dict:
    """
    Cancel a reservation. Raises HTTPException on validation failure.
    Returns the reservation response dict on success.
    Reuses the exact validation and error codes of endpoint 8.
    """
    try:
        reservation_id = int(args["reservation_id"])
    except (KeyError, ValueError, TypeError):
        raise HTTPException(status_code=422, detail="invalid_reservation_id")

    row = conn.execute(
        "SELECT id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at FROM reservations WHERE id = %s",
        (reservation_id,),
    ).fetchone()
    if not row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    res_id, room_id, owner_id, res_date, start_hour, end_hour, party_size, status, created_at = row

    # Check ownership
    if owner_id != user["id"]:
        raise HTTPException(status_code=403, detail="reservation_forbidden")

    # Check if already cancelled
    if status == "cancelled":
        raise HTTPException(status_code=409, detail="reservation_already_cancelled")

    # Check if started or past
    now_seoul = datetime.now(SEOUL)
    res_start = datetime(res_date.year, res_date.month, res_date.day, start_hour, 0, 0, tzinfo=SEOUL)
    if now_seoul >= res_start:
        raise HTTPException(status_code=409, detail="reservation_already_started")

    conn.execute(
        "UPDATE reservations SET status = 'cancelled' WHERE id = %s", (reservation_id,)
    )

    # Re-read the updated row
    updated_row = conn.execute(
        "SELECT id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at FROM reservations WHERE id = %s",
        (reservation_id,),
    ).fetchone()

    return _build_reservation_response(conn, updated_row)
