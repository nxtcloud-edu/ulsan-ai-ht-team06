from datetime import datetime
from typing import Optional
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel

from app.auth import require_customer
from app.database import get_conn

router = APIRouter(prefix="/api/battles", tags=["battles"])

SEOUL = ZoneInfo("Asia/Seoul")


def _is_reservation_active(res_date, start_hour, end_hour) -> bool:
    """Check if reservation is currently active (within its time range)."""
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    current_hour = now_seoul.hour
    if res_date != today:
        return False
    return start_hour <= current_hour < end_hour


def _build_battle_response(conn, battle_row) -> dict:
    """Build a Battle response object."""
    bid, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at = battle_row

    # Get challenger info
    ch_row = conn.execute(
        """SELECT r.id, r.user_id, u.nickname, r.room_id, rm.name
           FROM reservations r
           JOIN users u ON u.id = r.user_id
           JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (challenger_res_id,),
    ).fetchone()

    # Get opponent info
    op_row = conn.execute(
        """SELECT r.id, r.user_id, u.nickname, r.room_id, rm.name
           FROM reservations r
           JOIN users u ON u.id = r.user_id
           JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (opponent_res_id,),
    ).fetchone()

    # Determine is_tie
    is_tie = None
    if status == "finished":
        if winner_res_id is None:
            is_tie = True
        else:
            is_tie = False

    return {
        "id": bid,
        "status": status,
        "challenger": {
            "reservation_id": ch_row[0],
            "user_id": ch_row[1],
            "nickname": ch_row[2],
            "room_id": ch_row[3],
            "room_name": ch_row[4],
            "score": challenger_score,
        },
        "opponent": {
            "reservation_id": op_row[0],
            "user_id": op_row[1],
            "nickname": op_row[2],
            "room_id": op_row[3],
            "room_name": op_row[4],
            "score": opponent_score,
        },
        "winner_res_id": winner_res_id,
        "is_tie": is_tie,
    }


@router.get("/open")
def get_open_battles(
    challenger_res_id: int = Query(...),
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    # Validate challenger reservation belongs to user and is currently active
    ch_res = conn.execute(
        """SELECT r.id, r.user_id, r.res_date, r.start_hour, r.end_hour, r.status, rm.karaoke_id
           FROM reservations r JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (challenger_res_id,),
    ).fetchone()

    if not ch_res:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    if ch_res[1] != user["id"]:
        raise HTTPException(status_code=403, detail="battle_forbidden")

    if ch_res[5] != "booked":
        raise HTTPException(status_code=409, detail="battle_unavailable")

    if not _is_reservation_active(ch_res[2], ch_res[3], ch_res[4]):
        raise HTTPException(status_code=409, detail="battle_unavailable")

    karaoke_id = ch_res[6]

    # Find candidate opponents: different customer, active, same venue, overlapping time, different room
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    current_hour = now_seoul.hour

    candidates = conn.execute(
        """SELECT r.id, u.nickname, r.room_id, rm.name, r.start_hour, r.end_hour
           FROM reservations r
           JOIN rooms rm ON rm.id = r.room_id
           JOIN users u ON u.id = r.user_id
           WHERE rm.karaoke_id = %s
           AND r.res_date = %s
           AND r.status = 'booked'
           AND r.start_hour <= %s AND r.end_hour > %s
           AND r.user_id != %s
           AND r.room_id != (SELECT room_id FROM reservations WHERE id = %s)
           AND r.id NOT IN (
               SELECT challenger_res_id FROM battles WHERE status IN ('pending', 'accepted')
               UNION
               SELECT opponent_res_id FROM battles WHERE status IN ('pending', 'accepted')
           )
           ORDER BY r.id""",
        (karaoke_id, today, current_hour, current_hour, user["id"], challenger_res_id),
    ).fetchall()

    return [
        {
            "opponent_res_id": c[0],
            "nickname": c[1],
            "room_id": c[2],
            "room_name": c[3],
            "start_hour": c[4],
            "end_hour": c[5],
        }
        for c in candidates
    ]


@router.get("/me")
def my_battles(
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    current_hour = now_seoul.hour

    # Get all user's reservation IDs
    user_res_ids = conn.execute(
        "SELECT id FROM reservations WHERE user_id = %s", (user["id"],)
    ).fetchall()
    user_res_id_list = [r[0] for r in user_res_ids]

    if not user_res_id_list:
        return {"incoming": [], "outgoing": [], "active": []}

    placeholders = ",".join(["%s"] * len(user_res_id_list))

    # Incoming: pending battles where user owns opponent_res_id and both reservations are current
    incoming_rows = conn.execute(
        f"""SELECT b.id, b.challenger_res_id, b.opponent_res_id, b.status,
                   b.challenger_score, b.opponent_score, b.winner_res_id, b.created_at
            FROM battles b
            JOIN reservations rc ON rc.id = b.challenger_res_id
            JOIN reservations ro ON ro.id = b.opponent_res_id
            WHERE b.status = 'pending'
            AND b.opponent_res_id IN ({placeholders})
            AND rc.res_date = %s AND rc.start_hour <= %s AND rc.end_hour > %s
            AND ro.res_date = %s AND ro.start_hour <= %s AND ro.end_hour > %s
            ORDER BY b.created_at DESC""",
        (*user_res_id_list, today, current_hour, current_hour, today, current_hour, current_hour),
    ).fetchall()

    # Outgoing: pending battles where user owns challenger_res_id and both reservations are current
    outgoing_rows = conn.execute(
        f"""SELECT b.id, b.challenger_res_id, b.opponent_res_id, b.status,
                   b.challenger_score, b.opponent_score, b.winner_res_id, b.created_at
            FROM battles b
            JOIN reservations rc ON rc.id = b.challenger_res_id
            JOIN reservations ro ON ro.id = b.opponent_res_id
            WHERE b.status = 'pending'
            AND b.challenger_res_id IN ({placeholders})
            AND rc.res_date = %s AND rc.start_hour <= %s AND rc.end_hour > %s
            AND ro.res_date = %s AND ro.start_hour <= %s AND ro.end_hour > %s
            ORDER BY b.created_at DESC""",
        (*user_res_id_list, today, current_hour, current_hour, today, current_hour, current_hour),
    ).fetchall()

    # Active: accepted battles where user owns either reservation
    active_rows = conn.execute(
        f"""SELECT b.id, b.challenger_res_id, b.opponent_res_id, b.status,
                   b.challenger_score, b.opponent_score, b.winner_res_id, b.created_at
            FROM battles b
            WHERE b.status = 'accepted'
            AND (b.challenger_res_id IN ({placeholders}) OR b.opponent_res_id IN ({placeholders}))
            ORDER BY b.created_at DESC""",
        (*user_res_id_list, *user_res_id_list),
    ).fetchall()

    return {
        "incoming": [_build_battle_response(conn, r) for r in incoming_rows],
        "outgoing": [_build_battle_response(conn, r) for r in outgoing_rows],
        "active": [_build_battle_response(conn, r) for r in active_rows],
    }


class BattleCreate(BaseModel):
    challenger_res_id: int
    opponent_res_id: int


@router.post("", status_code=201)
def create_battle(
    body: BattleCreate,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    current_hour = now_seoul.hour

    # Validate challenger reservation
    ch_res = conn.execute(
        """SELECT r.id, r.user_id, r.res_date, r.start_hour, r.end_hour, r.status, rm.karaoke_id, r.room_id
           FROM reservations r JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (body.challenger_res_id,),
    ).fetchone()

    if not ch_res:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    if ch_res[1] != user["id"]:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    if ch_res[5] != "booked":
        raise HTTPException(status_code=409, detail="battle_unavailable")

    if not _is_reservation_active(ch_res[2], ch_res[3], ch_res[4]):
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Validate opponent reservation
    op_res = conn.execute(
        """SELECT r.id, r.user_id, r.res_date, r.start_hour, r.end_hour, r.status, rm.karaoke_id, r.room_id
           FROM reservations r JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (body.opponent_res_id,),
    ).fetchone()

    if not op_res:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must be different user
    if op_res[1] == user["id"]:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must be booked
    if op_res[5] != "booked":
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must be currently active
    if not _is_reservation_active(op_res[2], op_res[3], op_res[4]):
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must be same venue
    if ch_res[6] != op_res[6]:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must be different rooms
    if ch_res[7] == op_res[7]:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Must have overlapping time ranges
    if ch_res[3] >= op_res[4] or op_res[3] >= ch_res[4]:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Neither reservation already in a pending/accepted battle
    existing = conn.execute(
        """SELECT id FROM battles
           WHERE status IN ('pending', 'accepted')
           AND (challenger_res_id = %s OR opponent_res_id = %s
                OR challenger_res_id = %s OR opponent_res_id = %s)""",
        (body.challenger_res_id, body.challenger_res_id, body.opponent_res_id, body.opponent_res_id),
    ).fetchone()

    if existing:
        raise HTTPException(status_code=409, detail="battle_unavailable")

    # Create battle
    battle_row = conn.execute(
        """INSERT INTO battles (challenger_res_id, opponent_res_id, status)
           VALUES (%s, %s, 'pending')
           RETURNING id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at""",
        (body.challenger_res_id, body.opponent_res_id),
    ).fetchone()

    return _build_battle_response(conn, battle_row)


@router.post("/{battle_id}/accept")
def accept_battle(
    battle_id: int,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    battle_row = conn.execute(
        """SELECT id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at
           FROM battles WHERE id = %s""",
        (battle_id,),
    ).fetchone()

    if not battle_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    bid, challenger_res_id, opponent_res_id, status, *_ = battle_row

    # Check user owns opponent reservation
    op_res = conn.execute(
        "SELECT user_id, res_date, start_hour, end_hour FROM reservations WHERE id = %s",
        (opponent_res_id,),
    ).fetchone()

    if op_res[0] != user["id"]:
        raise HTTPException(status_code=403, detail="battle_forbidden")

    if status != "pending":
        raise HTTPException(status_code=409, detail="battle_not_pending")

    # Both reservations must still be currently active
    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    current_hour = now_seoul.hour

    ch_res = conn.execute(
        "SELECT res_date, start_hour, end_hour FROM reservations WHERE id = %s",
        (challenger_res_id,),
    ).fetchone()

    if not _is_reservation_active(ch_res[0], ch_res[1], ch_res[2]):
        raise HTTPException(status_code=409, detail="battle_not_pending")

    if not _is_reservation_active(op_res[1], op_res[2], op_res[3]):
        raise HTTPException(status_code=409, detail="battle_not_pending")

    conn.execute("UPDATE battles SET status = 'accepted' WHERE id = %s", (battle_id,))

    updated = conn.execute(
        """SELECT id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at
           FROM battles WHERE id = %s""",
        (battle_id,),
    ).fetchone()

    return _build_battle_response(conn, updated)


class ScoreSubmit(BaseModel):
    res_id: int
    song_number: str
    score: int


@router.post("/{battle_id}/score")
def submit_score(
    battle_id: int,
    body: ScoreSubmit,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    battle_row = conn.execute(
        """SELECT id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at
           FROM battles WHERE id = %s FOR UPDATE""",
        (battle_id,),
    ).fetchone()

    if not battle_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    bid, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at = battle_row

    if status != "accepted":
        raise HTTPException(status_code=409, detail="battle_not_pending")

    # Validate res_id is one of the participants
    if body.res_id not in (challenger_res_id, opponent_res_id):
        raise HTTPException(status_code=403, detail="battle_forbidden")

    # Validate user owns this reservation
    res_row = conn.execute(
        """SELECT r.user_id, r.room_id, rm.karaoke_id
           FROM reservations r JOIN rooms rm ON rm.id = r.room_id
           WHERE r.id = %s""",
        (body.res_id,),
    ).fetchone()

    if res_row[0] != user["id"]:
        raise HTTPException(status_code=403, detail="battle_forbidden")

    # Determine which side
    is_challenger = (body.res_id == challenger_res_id)

    # Check if already submitted
    if is_challenger and challenger_score is not None:
        raise HTTPException(status_code=409, detail="score_already_submitted")
    if not is_challenger and opponent_score is not None:
        raise HTTPException(status_code=409, detail="score_already_submitted")

    # Validate song exists
    song_row = conn.execute(
        "SELECT id FROM songs WHERE number = %s", (body.song_number,)
    ).fetchone()
    if not song_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")
    song_id = song_row[0]

    # Validate score range
    if body.score < 0 or body.score > 100:
        raise HTTPException(status_code=422, detail="date_out_of_range")

    # Update battle score
    if is_challenger:
        new_challenger_score = body.score
        new_opponent_score = opponent_score
        conn.execute(
            "UPDATE battles SET challenger_score = %s WHERE id = %s",
            (body.score, battle_id),
        )
    else:
        new_challenger_score = challenger_score
        new_opponent_score = body.score
        conn.execute(
            "UPDATE battles SET opponent_score = %s WHERE id = %s",
            (body.score, battle_id),
        )

    # Insert play_log
    karaoke_id = res_row[2]
    user_id = res_row[0]
    now_seoul = datetime.now(SEOUL)

    conn.execute(
        """INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
           VALUES (%s, %s, %s, %s, %s, %s)""",
        (body.res_id, karaoke_id, user_id, song_id, body.score, now_seoul),
    )

    # Check if both scores are now present -> finish
    if new_challenger_score is not None and new_opponent_score is not None:
        if new_challenger_score > new_opponent_score:
            winner = challenger_res_id
        elif new_opponent_score > new_challenger_score:
            winner = opponent_res_id
        else:
            winner = None  # tie

        conn.execute(
            "UPDATE battles SET status = 'finished', winner_res_id = %s WHERE id = %s",
            (winner, battle_id),
        )

    # Return updated battle
    updated = conn.execute(
        """SELECT id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at
           FROM battles WHERE id = %s""",
        (battle_id,),
    ).fetchone()

    return _build_battle_response(conn, updated)


@router.get("/{battle_id}")
def get_battle(
    battle_id: int,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    battle_row = conn.execute(
        """SELECT id, challenger_res_id, opponent_res_id, status, challenger_score, opponent_score, winner_res_id, created_at
           FROM battles WHERE id = %s""",
        (battle_id,),
    ).fetchone()

    if not battle_row:
        raise HTTPException(status_code=404, detail="karaoke_not_found")

    bid, challenger_res_id, opponent_res_id, *_ = battle_row

    # Check user is a participant
    ch_user = conn.execute("SELECT user_id FROM reservations WHERE id = %s", (challenger_res_id,)).fetchone()
    op_user = conn.execute("SELECT user_id FROM reservations WHERE id = %s", (opponent_res_id,)).fetchone()

    if user["id"] not in (ch_user[0], op_user[0]):
        raise HTTPException(status_code=403, detail="battle_forbidden")

    return _build_battle_response(conn, battle_row)
