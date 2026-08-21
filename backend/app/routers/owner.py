from datetime import datetime, timedelta, date
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Depends, HTTPException

from app.auth import require_owner
from app.database import get_conn

router = APIRouter(prefix="/api/owner", tags=["owner"])

SEOUL = ZoneInfo("Asia/Seoul")


@router.get("/dashboard")
def dashboard(
    user: dict = Depends(require_owner),
    conn: psycopg.Connection = Depends(get_conn),
):
    karaoke_id = user["karaoke_id"]
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    seven_days_ago = today - timedelta(days=6)

    # Get venue info
    venue = conn.execute(
        "SELECT open_hour, close_hour, songs_per_1000 FROM karaokes WHERE id = %s",
        (karaoke_id,),
    ).fetchone()
    open_hour, close_hour, songs_per_1000 = venue

    # Get room count
    room_count_row = conn.execute(
        "SELECT COUNT(*) FROM rooms WHERE karaoke_id = %s", (karaoke_id,)
    ).fetchone()
    room_count = room_count_row[0]

    # today_reservation_count
    today_res_count_row = conn.execute(
        """SELECT COUNT(*) FROM reservations r
           JOIN rooms rm ON rm.id = r.room_id
           WHERE rm.karaoke_id = %s AND r.res_date = %s AND r.status = 'booked'""",
        (karaoke_id, today),
    ).fetchone()
    today_reservation_count = today_res_count_row[0]

    # occupancy_rate: sum of today's booked room-hours / (room_count * (close_hour - open_hour))
    occ_row = conn.execute(
        """SELECT COALESCE(SUM(r.end_hour - r.start_hour), 0) FROM reservations r
           JOIN rooms rm ON rm.id = r.room_id
           WHERE rm.karaoke_id = %s AND r.res_date = %s AND r.status = 'booked'""",
        (karaoke_id, today),
    ).fetchone()
    total_possible = room_count * (close_hour - open_hour)
    occupancy_rate = round(occ_row[0] / total_possible, 2) if total_possible > 0 else 0.0

    # avg_score_7d and total_plays_7d
    score_row = conn.execute(
        """SELECT AVG(score), COUNT(*) FROM play_logs
           WHERE karaoke_id = %s AND played_at >= %s AND played_at < %s""",
        (karaoke_id, datetime(seven_days_ago.year, seven_days_ago.month, seven_days_ago.day, tzinfo=SEOUL),
         datetime(today.year, today.month, today.day, tzinfo=SEOUL) + timedelta(days=1)),
    ).fetchone()
    avg_score_7d = round(float(score_row[0]), 1) if score_row[0] is not None else None
    total_plays_7d = score_row[1]

    # top_songs: top 10 by play count then song number ascending
    top_songs_rows = conn.execute(
        """SELECT s.number, s.title, s.artist, COUNT(*) as play_count, AVG(pl.score) as avg_score
           FROM play_logs pl
           JOIN songs s ON s.id = pl.song_id
           WHERE pl.karaoke_id = %s AND pl.played_at >= %s AND pl.played_at < %s
           GROUP BY s.id, s.number, s.title, s.artist
           ORDER BY play_count DESC, s.number ASC
           LIMIT 10""",
        (karaoke_id, datetime(seven_days_ago.year, seven_days_ago.month, seven_days_ago.day, tzinfo=SEOUL),
         datetime(today.year, today.month, today.day, tzinfo=SEOUL) + timedelta(days=1)),
    ).fetchall()

    top_songs = []
    for i, row in enumerate(top_songs_rows, 1):
        top_songs.append({
            "rank": i,
            "song_number": row[0],
            "title": row[1],
            "artist": row[2],
            "play_count": row[3],
            "avg_score": round(float(row[4]), 1) if row[4] is not None else None,
        })

    # daily_scores: exactly 7 rows ascending
    daily_scores = []
    for i in range(7):
        d = seven_days_ago + timedelta(days=i)
        day_start = datetime(d.year, d.month, d.day, tzinfo=SEOUL)
        day_end = day_start + timedelta(days=1)
        day_row = conn.execute(
            """SELECT AVG(score), COUNT(*) FROM play_logs
               WHERE karaoke_id = %s AND played_at >= %s AND played_at < %s""",
            (karaoke_id, day_start, day_end),
        ).fetchone()
        daily_scores.append({
            "date": d.isoformat(),
            "avg_score": round(float(day_row[0]), 1) if day_row[0] is not None else None,
            "play_count": day_row[1],
        })

    # revenue_by_hour: exactly 24 rows
    revenue_by_hour = []
    period_start = datetime(seven_days_ago.year, seven_days_ago.month, seven_days_ago.day, tzinfo=SEOUL)
    period_end = datetime(today.year, today.month, today.day, tzinfo=SEOUL) + timedelta(days=1)

    hour_counts = conn.execute(
        """SELECT EXTRACT(HOUR FROM played_at AT TIME ZONE 'Asia/Seoul')::int as h, COUNT(*)
           FROM play_logs
           WHERE karaoke_id = %s AND played_at >= %s AND played_at < %s
           GROUP BY h""",
        (karaoke_id, period_start, period_end),
    ).fetchall()
    hour_map = {int(r[0]): int(r[1]) for r in hour_counts}

    for h in range(24):
        pc = hour_map.get(h, 0)
        revenue_by_hour.append({
            "hour": h,
            "play_count": pc,
            "estimated_revenue": round(pc * 1000.0 / songs_per_1000) if pc > 0 else 0,
        })

    # today_timeline
    timeline_rows = conn.execute(
        """SELECT r.id, r.room_id, rm.name, u.nickname, r.start_hour, r.end_hour, r.party_size, r.status
           FROM reservations r
           JOIN rooms rm ON rm.id = r.room_id
           JOIN users u ON u.id = r.user_id
           WHERE rm.karaoke_id = %s AND r.res_date = %s AND r.status = 'booked'
           ORDER BY rm.id, r.start_hour""",
        (karaoke_id, today),
    ).fetchall()

    today_timeline = []
    for row in timeline_rows:
        today_timeline.append({
            "reservation_id": row[0],
            "room_id": row[1],
            "room_name": row[2],
            "nickname": row[3],
            "start_hour": row[4],
            "end_hour": row[5],
            "party_size": row[6],
            "status": row[7],
        })

    return {
        "today_reservation_count": today_reservation_count,
        "occupancy_rate": occupancy_rate,
        "avg_score_7d": avg_score_7d,
        "total_plays_7d": total_plays_7d,
        "top_songs": top_songs,
        "daily_scores": daily_scores,
        "revenue_by_hour": revenue_by_hour,
        "today_timeline": today_timeline,
    }
