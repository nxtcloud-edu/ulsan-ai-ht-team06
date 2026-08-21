from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.auth import require_customer
from app.database import get_conn
from app.routers.reservation_helpers import (
    _build_reservation_response,
    create_reservation_logic,
    cancel_reservation_logic,
)

router = APIRouter(prefix="/api/reservations", tags=["reservations"])

SEOUL = ZoneInfo("Asia/Seoul")


class ReservationCreate(BaseModel):
    room_id: int
    res_date: str
    start_hour: int
    end_hour: int
    party_size: int


@router.post("", status_code=201)
def create_reservation(
    body: ReservationCreate,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    args = {
        "room_id": body.room_id,
        "res_date": body.res_date,
        "start_hour": body.start_hour,
        "end_hour": body.end_hour,
        "party_size": body.party_size,
    }
    return create_reservation_logic(args, user, conn)


@router.get("/me")
def my_reservations(
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    rows = conn.execute(
        """SELECT id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at
           FROM reservations WHERE user_id = %s
           ORDER BY res_date DESC, start_hour DESC""",
        (user["id"],),
    ).fetchall()

    return [_build_reservation_response(conn, r) for r in rows]


@router.delete("/{reservation_id}", status_code=204)
def cancel_reservation(
    reservation_id: int,
    user: dict = Depends(require_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    # cancel_reservation_logic returns the updated reservation dict,
    # but endpoint 8 returns 204 No Content, so we call the logic and discard the result.
    cancel_reservation_logic({"reservation_id": reservation_id}, user, conn)
