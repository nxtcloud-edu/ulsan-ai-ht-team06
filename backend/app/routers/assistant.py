"""
AI Assistant router — endpoints 16 and 17.
POST /api/assistant/chat    — Gemini-powered conversational assistant (customer-only)
POST /api/assistant/confirm  — Execute a previously proposed action (customer-only)
"""
import logging
import math
import os
from datetime import datetime, timedelta
from typing import Any
from zoneinfo import ZoneInfo

import psycopg
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from app.auth import get_current_user
from app.database import get_conn
from app.routers.reservation_helpers import create_reservation_logic, cancel_reservation_logic

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/assistant", tags=["assistant"])

SEOUL = ZoneInfo("Asia/Seoul")
DEFAULT_LAT = 35.5384
DEFAULT_LNG = 129.3114

MAX_HISTORY_LENGTH = 20
MAX_TOOL_ITERATIONS = 6
GEMINI_TIMEOUT = 30  # seconds

# Tools that are executed immediately (read-only)
READ_TOOLS = {"search_karaokes", "get_karaoke_detail", "get_availability", "list_my_reservations", "search_songs"}
# Tools that are only proposed (state-changing)
WRITE_TOOLS = {"create_reservation", "cancel_reservation"}
ALL_TOOLS = READ_TOOLS | WRITE_TOOLS


# --- Auth dependency that returns customer_required ---

def require_assistant_customer(user: dict = Depends(get_current_user)) -> dict:
    if user["role"] != "customer":
        raise HTTPException(status_code=403, detail="customer_required")
    return user


# --- Request / Response models ---

class HistoryEntry(BaseModel):
    role: str
    content: str


class ChatRequest(BaseModel):
    message: str
    history: list[HistoryEntry] = []


class ConfirmRequest(BaseModel):
    action: str
    args: dict


# --- Haversine ---

def _haversine(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    R = 6371.0
    rlat1, rlat2 = math.radians(lat1), math.radians(lat2)
    dlat = math.radians(lat2 - lat1)
    dlng = math.radians(lng2 - lng1)
    a = math.sin(dlat / 2) ** 2 + math.cos(rlat1) * math.cos(rlat2) * math.sin(dlng / 2) ** 2
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


# --- Tool execution (read-only tools) ---

def _exec_search_karaokes(args: dict, conn: psycopg.Connection) -> list[dict]:
    """Execute search_karaokes tool. Returns venue list items."""
    keyword = str(args.get("keyword", "")).strip() if args.get("keyword") else None
    songs_per_1000 = args.get("songs_per_1000")
    if songs_per_1000 is not None:
        try:
            songs_per_1000 = int(songs_per_1000)
            if songs_per_1000 not in (2, 3):
                songs_per_1000 = None
        except (ValueError, TypeError):
            songs_per_1000 = None

    try:
        center_lat = float(args.get("lat", DEFAULT_LAT))
        center_lng = float(args.get("lng", DEFAULT_LNG))
    except (ValueError, TypeError):
        center_lat, center_lng = DEFAULT_LAT, DEFAULT_LNG

    now_seoul = datetime.now(SEOUL)
    current_hour = now_seoul.hour
    today = now_seoul.date()

    cur = conn.execute(
        "SELECT id, name, address, lat, lng, phone, open_hour, close_hour, thumbnail, songs_per_1000 FROM karaokes"
    )
    venues = cur.fetchall()

    results = []
    for v in venues:
        vid, name, address, vlat, vlng, phone, open_hour, close_hour, thumbnail, spt = v

        # Filter by songs_per_1000
        if songs_per_1000 is not None and spt != songs_per_1000:
            continue

        # Filter by keyword in name or address
        if keyword and keyword.lower() not in name.lower() and keyword.lower() not in address.lower():
            continue

        distance = _haversine(center_lat, center_lng, vlat, vlng)

        # Available rooms
        if current_hour < open_hour or current_hour >= close_hour:
            available_rooms = 0
        else:
            total_rooms_row = conn.execute(
                "SELECT COUNT(*) FROM rooms WHERE karaoke_id = %s", (vid,)
            ).fetchone()
            total_rooms = total_rooms_row[0]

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
            "songs_per_1000": spt,
            "distance_km": round(distance, 2),
            "available_rooms": available_rooms,
        })

    results.sort(key=lambda x: x["distance_km"])
    return results


def _exec_get_karaoke_detail(args: dict, conn: psycopg.Connection) -> dict | None:
    """Execute get_karaoke_detail tool."""
    try:
        karaoke_id = int(args.get("karaoke_id", 0))
    except (ValueError, TypeError):
        return None

    row = conn.execute(
        "SELECT id, name, address, lat, lng, phone, open_hour, close_hour, thumbnail, songs_per_1000 FROM karaokes WHERE id = %s",
        (karaoke_id,),
    ).fetchone()
    if not row:
        return None

    vid, name, address, vlat, vlng, phone, open_hour, close_hour, thumbnail, songs_per_1000 = row
    rooms = conn.execute(
        "SELECT id, name, room_type, capacity FROM rooms WHERE karaoke_id = %s ORDER BY id",
        (karaoke_id,),
    ).fetchall()

    return {
        "karaoke": {
            "id": vid, "name": name, "address": address,
            "lat": vlat, "lng": vlng, "phone": phone,
            "open_hour": open_hour, "close_hour": close_hour,
            "thumbnail": thumbnail, "coin_price": 1000, "songs_per_1000": songs_per_1000,
        },
        "rooms": [{"id": r[0], "name": r[1], "room_type": r[2], "capacity": r[3]} for r in rooms],
    }


def _exec_get_availability(args: dict, conn: psycopg.Connection) -> dict | None:
    """Execute get_availability tool."""
    try:
        karaoke_id = int(args.get("karaoke_id", 0))
    except (ValueError, TypeError):
        return None

    date_str = str(args.get("date", "")).strip()

    venue_row = conn.execute(
        "SELECT open_hour, close_hour FROM karaokes WHERE id = %s", (karaoke_id,)
    ).fetchone()
    if not venue_row:
        return None
    open_hour, close_hour = venue_row

    try:
        req_date = datetime.strptime(date_str, "%Y-%m-%d").date()
    except ValueError:
        return {"error": "invalid_date"}

    now_seoul = datetime.now(SEOUL)
    today = now_seoul.date()
    max_date = today + timedelta(days=6)
    if req_date < today or req_date > max_date:
        return {"error": "date_out_of_range", "today": today.isoformat(), "max_date": max_date.isoformat()}

    rooms = conn.execute(
        "SELECT id FROM rooms WHERE karaoke_id = %s ORDER BY id", (karaoke_id,)
    ).fetchall()

    reservations = conn.execute(
        """SELECT room_id, start_hour, end_hour FROM reservations
           WHERE room_id IN (SELECT id FROM rooms WHERE karaoke_id = %s)
           AND res_date = %s AND status = 'booked'""",
        (karaoke_id, req_date),
    ).fetchall()

    booked_set = set()
    for room_id, sh, eh in reservations:
        for h in range(sh, eh):
            booked_set.add((room_id, h))

    slots = []
    for (room_id,) in rooms:
        for h in range(open_hour, close_hour):
            status = "booked" if (room_id, h) in booked_set else "available"
            slots.append({"room_id": room_id, "hour": h, "status": status})

    return {"date": date_str, "open_hour": open_hour, "close_hour": close_hour, "slots": slots}


def _exec_list_my_reservations(args: dict, user_id: int, conn: psycopg.Connection) -> list[dict]:
    """Execute list_my_reservations tool. user_id from token only."""
    rows = conn.execute(
        """SELECT id, room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at
           FROM reservations WHERE user_id = %s
           ORDER BY res_date DESC, start_hour DESC""",
        (user_id,),
    ).fetchall()

    results = []
    for r in rows:
        res_id, room_id, uid, res_date, start_hour, end_hour, party_size, status, created_at = r
        room = conn.execute(
            "SELECT id, name, room_type, capacity FROM rooms WHERE id = %s", (room_id,)
        ).fetchone()
        karaoke = conn.execute(
            "SELECT k.id, k.name, k.address FROM karaokes k JOIN rooms rm ON rm.karaoke_id = k.id WHERE rm.id = %s",
            (room_id,),
        ).fetchone()
        results.append({
            "id": res_id,
            "res_date": res_date.isoformat() if hasattr(res_date, "isoformat") else str(res_date),
            "start_hour": start_hour,
            "end_hour": end_hour,
            "party_size": party_size,
            "status": status,
            "room": {"id": room[0], "name": room[1], "room_type": room[2], "capacity": room[3]},
            "karaoke": {"id": karaoke[0], "name": karaoke[1], "address": karaoke[2]},
        })
    return results


def _exec_search_songs(args: dict, conn: psycopg.Connection) -> list[dict]:
    """Search songs by title or artist substring."""
    query = str(args.get("query", "")).strip()
    if not query:
        return []

    rows = conn.execute(
        """SELECT number, title, artist FROM songs
           WHERE title ILIKE %s OR artist ILIKE %s
           ORDER BY number LIMIT 20""",
        (f"%{query}%", f"%{query}%"),
    ).fetchall()

    return [{"number": r[0], "title": r[1], "artist": r[2]} for r in rows]


def _execute_tool(name: str, args: dict, user_id: int, conn: psycopg.Connection) -> Any:
    """Dispatch a read-only tool call. Returns the result data."""
    # Strip any user_id/owner_id the model might have injected
    args.pop("user_id", None)
    args.pop("owner_id", None)

    if name == "search_karaokes":
        return _exec_search_karaokes(args, conn)
    elif name == "get_karaoke_detail":
        return _exec_get_karaoke_detail(args, conn)
    elif name == "get_availability":
        return _exec_get_availability(args, conn)
    elif name == "list_my_reservations":
        return _exec_list_my_reservations(args, user_id, conn)
    elif name == "search_songs":
        return _exec_search_songs(args, conn)
    else:
        return {"error": f"unknown tool: {name}"}


# --- Gemini SDK interaction ---

def _get_gemini_client():
    """Get Google GenAI client. Returns None if key is missing."""
    api_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if not api_key:
        return None
    from google import genai
    client = genai.Client(api_key=api_key)
    return client


def _build_system_instruction() -> str:
    """Build the system instruction for the Gemini model."""
    now_seoul = datetime.now(SEOUL)
    today_str = now_seoul.strftime("%Y-%m-%d")
    weekday_names = ["\uc6d4\uc694\uc77c", "\ud654\uc694\uc77c", "\uc218\uc694\uc77c", "\ubaa9\uc694\uc77c", "\uae08\uc694\uc77c", "\ud1a0\uc694\uc77c", "\uc77c\uc694\uc77c"]
    weekday = weekday_names[now_seoul.weekday()]

    return (
        f"\ub2f9\uc2e0\uc740 '\ubaa8\ub450\uc758 \ub178\ub798\ubc29' \ub370\ubaa8 \ud50c\ub7ab\ud3fc\uc758 AI \uc5b4\uc2dc\uc2a4\ud134\ud2b8\uc785\ub2c8\ub2e4.\n"
        f"\uc624\ub298 \ub0a0\uc9dc: {today_str} ({weekday}), \ud604\uc7ac \uc2dc\uac01: {now_seoul.strftime('%H:%M')} (Asia/Seoul \uae30\uc900)\n\n"
        "\uc5ed\ud560:\n"
        "- \uc6b8\uc0b0 \uc9c0\uc5ed \ub178\ub798\ubc29 \uac80\uc0c9, \uc608\uc57d \uac00\ub2a5 \uc5ec\ubd80 \ud655\uc778, \uc608\uc57d \uad00\ub9ac\ub97c \ub3c4\uc640\uc90d\ub2c8\ub2e4.\n"
        "- \ud56d\uc0c1 \ud55c\uad6d\uc5b4\ub85c \uc751\ub2f5\ud569\ub2c8\ub2e4.\n"
        "- \ub3c4\uad6c \uacb0\uacfc\uc5d0\ub9cc \uae30\ubc18\ud574\uc11c \uc751\ub2f5\ud558\uba70, \uc808\ub300\ub85c \uc5c5\uc18c\ub098 \uc2dc\uac04\uc744 \uc784\uc758\ub85c \ub9cc\ub4e4\uc5b4\ub0b4\uc9c0 \uc54a\uc2b5\ub2c8\ub2e4.\n"
        "- \uc608\uc57d\uc740 \uc815\uc2dc \ub2e8\uc704(1~3\uc2dc\uac04)\ub85c\ub9cc \uac00\ub2a5\ud558\uba70, \uc5c5\uc18c \uc601\uc5c5\uc2dc\uac04 \ub0b4\uc5d0\uc11c\ub9cc \uac00\ub2a5\ud569\ub2c8\ub2e4.\n"
        "- \uc608\uc57d \uac00\ub2a5\uc77c\uc740 \uc624\ub298\ubd80\ud130 7\uc77c \uc774\ub0b4\uc785\ub2c8\ub2e4.\n"
        "- \ubc29, \ub0a0\uc9dc, \uc2dc\uac04, \uc778\uc6d0 \uc911 \ud558\ub098\ub77c\ub3c4 \ubd88\uba85\ud655\ud558\uba74 \ubc18\ub4dc\uc2dc \uc9c8\ubb38\uc73c\ub85c \ud655\uc778\ud569\ub2c8\ub2e4.\n"
        "- \uc774 \ud50c\ub7ab\ud3fc\uc740 \ub370\ubaa8\uc774\uba70, \uc608\uc57d\uc740 \uc2e4\uc81c \uc5c5\uc18c\uc5d0 \uc804\ub2ec\ub418\uc9c0 \uc54a\uc2b5\ub2c8\ub2e4. \uc608\uc57d \ud655\uc778 \uc2dc \uc774 \uc810\uc744 \uc548\ub0b4\ud569\ub2c8\ub2e4.\n\n"
        "\ub3c4\uad6c \uc0ac\uc6a9 \uaddc\uce59:\n"
        "- search_karaokes: \ub178\ub798\ubc29 \uac80\uc0c9 (keyword, songs_per_1000, lat, lng \ud30c\ub77c\ubbf8\ud130)\n"
        "- get_karaoke_detail: \ud2b9\uc815 \ub178\ub798\ubc29\uc758 \uc0c1\uc138 \uc815\ubcf4\uc640 \ubc29 \ubaa9\ub85d \uc870\ud68c (karaoke_id)\n"
        "- get_availability: \ud2b9\uc815 \ub178\ub798\ubc29\uc758 \ud2b9\uc815 \ub0a0\uc9dc \uc608\uc57d \ud604\ud669 \uc870\ud68c (karaoke_id, date)\n"
        "- list_my_reservations: \ud604\uc7ac \uc0ac\uc6a9\uc790\uc758 \uc608\uc57d \ubaa9\ub85d \uc870\ud68c (\ud30c\ub77c\ubbf8\ud130 \uc5c6\uc74c)\n"
        "- search_songs: \ub178\ub798 \uac80\uc0c9 (query)\n"
        "- create_reservation: \uc608\uc57d \uc0dd\uc131 \uc81c\uc548 (room_id, res_date, start_hour, end_hour, party_size)\n"
        "- cancel_reservation: \uc608\uc57d \ucde8\uc18c \uc81c\uc548 (reservation_id)\n\n"
        "create_reservation\uacfc cancel_reservation\uc740 \uc81c\uc548\ub9cc \ud558\uc138\uc694. \uc2e4\uc81c \uc2e4\ud589\uc740 \uc0ac\uc6a9\uc790 \ud655\uc778 \ud6c4 \uc2dc\uc2a4\ud15c\uc774 \ucc98\ub9ac\ud569\ub2c8\ub2e4."
    )


def _build_tool_declarations() -> list[dict]:
    """Build Gemini function declarations."""
    return [
        {
            "name": "search_karaokes",
            "description": "\uc6b8\uc0b0 \uc9c0\uc5ed \ub178\ub798\ubc29\uc744 \uac80\uc0c9\ud569\ub2c8\ub2e4. \uc774\ub984/\uc8fc\uc18c \ud0a4\uc6cc\ub4dc, \uace1 \uc218 \ud544\ud130(songs_per_1000: 2 \ub610\ub294 3), \uc911\uc2ec \uc88c\ud45c\ub85c \uac70\ub9ac \uc815\ub82c\uc744 \uc9c0\uc6d0\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "keyword": {"type": "string", "description": "\uc5c5\uc18c\uba85 \ub610\ub294 \uc8fc\uc18c \ud0a4\uc6cc\ub4dc"},
                    "songs_per_1000": {"type": "integer", "description": "1000\uc6d0\ub2f9 \uace1 \uc218 (2 \ub610\ub294 3)"},
                    "lat": {"type": "number", "description": "\uc911\uc2ec \uc704\ub3c4 (\uae30\ubcf8: 35.5384)"},
                    "lng": {"type": "number", "description": "\uc911\uc2ec \uacbd\ub3c4 (\uae30\ubcf8: 129.3114)"},
                },
            },
        },
        {
            "name": "get_karaoke_detail",
            "description": "\ud2b9\uc815 \ub178\ub798\ubc29\uc758 \uc0c1\uc138 \uc815\ubcf4\uc640 \ubc29 \ubaa9\ub85d\uc744 \uc870\ud68c\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "karaoke_id": {"type": "integer", "description": "\ub178\ub798\ubc29 ID"},
                },
                "required": ["karaoke_id"],
            },
        },
        {
            "name": "get_availability",
            "description": "\ud2b9\uc815 \ub178\ub798\ubc29\uc758 \ud2b9\uc815 \ub0a0\uc9dc \uc608\uc57d \ud604\ud669(\uc2dc\uac04\ubcc4 \uc2ac\ub86f)\uc744 \uc870\ud68c\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "karaoke_id": {"type": "integer", "description": "\ub178\ub798\ubc29 ID"},
                    "date": {"type": "string", "description": "\uc870\ud68c\ud560 \ub0a0\uc9dc (YYYY-MM-DD \ud615\uc2dd)"},
                },
                "required": ["karaoke_id", "date"],
            },
        },
        {
            "name": "list_my_reservations",
            "description": "\ud604\uc7ac \ub85c\uadf8\uc778\ud55c \uc0ac\uc6a9\uc790\uc758 \uc608\uc57d \ubaa9\ub85d\uc744 \uc870\ud68c\ud569\ub2c8\ub2e4. \ud30c\ub77c\ubbf8\ud130\uac00 \ud544\uc694 \uc5c6\uc2b5\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {},
            },
        },
        {
            "name": "search_songs",
            "description": "\uc81c\ubaa9 \ub610\ub294 \uc544\ud2f0\uc2a4\ud2b8\uba85\uc73c\ub85c \ub178\ub798\ub97c \uac80\uc0c9\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "query": {"type": "string", "description": "\uac80\uc0c9\uc5b4 (\uc81c\ubaa9 \ub610\ub294 \uc544\ud2f0\uc2a4\ud2b8)"},
                },
                "required": ["query"],
            },
        },
        {
            "name": "create_reservation",
            "description": "\ub178\ub798\ubc29 \uc608\uc57d\uc744 \uc0dd\uc131\ud569\ub2c8\ub2e4. \uc774 \ub3c4\uad6c\ub97c \ud638\ucd9c\ud558\uba74 \uc0ac\uc6a9\uc790\uc5d0\uac8c \ud655\uc778\uc744 \uc694\uccad\ud569\ub2c8\ub2e4. \uc815\uc2dc \ub2e8\uc704 1~3\uc2dc\uac04, \uc601\uc5c5\uc2dc\uac04 \ub0b4, 7\uc77c \uc774\ub0b4\ub9cc \uac00\ub2a5\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "room_id": {"type": "integer", "description": "\ubc29 ID"},
                    "res_date": {"type": "string", "description": "\uc608\uc57d \ub0a0\uc9dc (YYYY-MM-DD)"},
                    "start_hour": {"type": "integer", "description": "\uc2dc\uc791 \uc2dc\uac04 (0-23)"},
                    "end_hour": {"type": "integer", "description": "\uc885\ub8cc \uc2dc\uac04 (1-24)"},
                    "party_size": {"type": "integer", "description": "\uc778\uc6d0 \uc218"},
                },
                "required": ["room_id", "res_date", "start_hour", "end_hour", "party_size"],
            },
        },
        {
            "name": "cancel_reservation",
            "description": "\uc608\uc57d\uc744 \ucde8\uc18c\ud569\ub2c8\ub2e4. \uc774 \ub3c4\uad6c\ub97c \ud638\ucd9c\ud558\uba74 \uc0ac\uc6a9\uc790\uc5d0\uac8c \ud655\uc778\uc744 \uc694\uccad\ud569\ub2c8\ub2e4.",
            "parameters": {
                "type": "object",
                "properties": {
                    "reservation_id": {"type": "integer", "description": "\uc608\uc57d ID"},
                },
                "required": ["reservation_id"],
            },
        },
    ]


# --- Chat endpoint ---

@router.post("/chat")
def assistant_chat(
    body: ChatRequest,
    user: dict = Depends(require_assistant_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    client = _get_gemini_client()
    if client is None:
        raise HTTPException(status_code=503, detail="assistant_unavailable")

    # Trim history to max length
    history = body.history[:MAX_HISTORY_LENGTH]

    # Build contents for Gemini
    from google.genai import types

    contents = []
    for h in history:
        role = "user" if h.role == "user" else "model"
        contents.append(types.Content(role=role, parts=[types.Part.from_text(text=h.content)]))
    contents.append(types.Content(role="user", parts=[types.Part.from_text(text=body.message)]))

    system_instruction = _build_system_instruction()
    tool_declarations = _build_tool_declarations()

    tools = [types.Tool(function_declarations=[
        types.FunctionDeclaration(**td) for td in tool_declarations
    ])]

    # Response accumulators
    collected_venues: list[dict] = []
    collected_reservations: list[dict] = []
    collected_tool_calls: list[dict] = []
    pending_action: dict | None = None

    model_name = os.environ.get("GEMINI_MODEL", "gemini-3.5-flash-lite")

    try:
        response = None
        for iteration in range(MAX_TOOL_ITERATIONS):
            response = client.models.generate_content(
                model=model_name,
                contents=contents,
                config=types.GenerateContentConfig(
                    system_instruction=system_instruction,
                    tools=tools,
                    temperature=0.0,
                    http_options=types.HttpOptions(timeout=GEMINI_TIMEOUT * 1000),
                ),
            )

            # Check for valid response
            if not response.candidates or not response.candidates[0].content:
                break

            candidate = response.candidates[0]
            content_obj = candidate.content

            # Check for function calls
            function_calls = []
            text_parts = []
            for part in content_obj.parts:
                if part.function_call:
                    function_calls.append(part)
                elif part.text:
                    text_parts.append(part.text)

            if not function_calls:
                # No tool calls - we have the final text response
                break

            # Process function calls
            # Append the model's response content as-is (preserves thought signatures)
            contents.append(content_obj)

            function_responses = []
            for part in function_calls:
                fc = part.function_call
                tool_name = fc.name
                tool_args = dict(fc.args) if fc.args else {}

                # Strip any user identity from args
                tool_args.pop("user_id", None)
                tool_args.pop("owner_id", None)

                # Whitelist check
                if tool_name not in ALL_TOOLS:
                    function_responses.append(types.Part.from_function_response(
                        name=tool_name,
                        response={"error": "unknown_tool"},
                    ))
                    collected_tool_calls.append({"name": tool_name, "args": tool_args, "summary": "\uc54c \uc218 \uc5c6\ub294 \ub3c4\uad6c"})
                    continue

                # Write tools -> propose only, don't execute
                if tool_name in WRITE_TOOLS:
                    if tool_name == "create_reservation":
                        room_id = tool_args.get("room_id")
                        res_date = tool_args.get("res_date", "")
                        start_hour = tool_args.get("start_hour")
                        end_hour = tool_args.get("end_hour")
                        party_size = tool_args.get("party_size")

                        # Try to get venue/room name for summary
                        summary_parts = []
                        if room_id:
                            try:
                                room_info = conn.execute(
                                    """SELECT rm.name, k.name FROM rooms rm
                                       JOIN karaokes k ON k.id = rm.karaoke_id
                                       WHERE rm.id = %s""",
                                    (int(room_id),),
                                ).fetchone()
                                if room_info:
                                    summary_parts.append(f"{room_info[1]} {room_info[0]}")
                            except (ValueError, TypeError):
                                pass
                        summary_parts.append(f"{res_date}")
                        if start_hour is not None and end_hour is not None:
                            summary_parts.append(f"{start_hour}:00~{end_hour}:00")
                        if party_size:
                            summary_parts.append(f"{party_size}\uc778")
                        summary = " / ".join(summary_parts)

                        pending_action = {
                            "action": "create_reservation",
                            "args": tool_args,
                            "summary": summary,
                        }
                    elif tool_name == "cancel_reservation":
                        res_id = tool_args.get("reservation_id")
                        summary = f"\uc608\uc57d #{res_id} \ucde8\uc18c"
                        pending_action = {
                            "action": "cancel_reservation",
                            "args": tool_args,
                            "summary": summary,
                        }

                    # Return confirmation-needed to model
                    function_responses.append(types.Part.from_function_response(
                        name=tool_name,
                        response={"status": "confirmation_required", "message": "\uc0ac\uc6a9\uc790 \ud655\uc778\uc774 \ud544\uc694\ud569\ub2c8\ub2e4."},
                    ))
                    collected_tool_calls.append({"name": tool_name, "args": tool_args, "summary": pending_action["summary"]})
                    continue

                # Read tools -> execute immediately
                result = _execute_tool(tool_name, tool_args, user["id"], conn)

                # Collect results for response
                if tool_name == "search_karaokes" and isinstance(result, list):
                    collected_venues = result
                elif tool_name == "get_karaoke_detail" and isinstance(result, dict) and "karaoke" in result:
                    k = result["karaoke"]
                    collected_venues = [{
                        "id": k["id"], "name": k["name"], "address": k["address"],
                        "lat": k["lat"], "lng": k["lng"], "phone": k["phone"],
                        "open_hour": k["open_hour"], "close_hour": k["close_hour"],
                        "thumbnail": k["thumbnail"], "coin_price": k["coin_price"],
                        "songs_per_1000": k["songs_per_1000"],
                        "distance_km": 0.0, "available_rooms": len(result.get("rooms", [])),
                    }]
                elif tool_name == "list_my_reservations" and isinstance(result, list):
                    collected_reservations = result

                function_responses.append(types.Part.from_function_response(
                    name=tool_name,
                    response={"result": result},
                ))
                collected_tool_calls.append({
                    "name": tool_name,
                    "args": tool_args,
                    "summary": f"{tool_name} \uc2e4\ud589 \uc644\ub8cc",
                })

            # Append function responses
            contents.append(types.Content(role="user", parts=function_responses))

        # Extract final text reply
        reply = ""
        if response and response.candidates and response.candidates[0].content:
            for part in response.candidates[0].content.parts:
                if part.text:
                    reply += part.text

        if not reply and pending_action:
            reply = f"\uc608\uc57d\uc744 \uc9c4\ud589\ud560\uae4c\uc694? {pending_action['summary']}"

        if not reply:
            reply = "\uc8c4\uc1a1\ud569\ub2c8\ub2e4. \uc694\uccad\uc744 \ucc98\ub9ac\ud558\ub294 \uc911\uc5d0 \ubb38\uc81c\uac00 \ubc1c\uc0dd\ud588\uc2b5\ub2c8\ub2e4."

    except Exception as e:
        logger.error(f"Gemini API error: {type(e).__name__}: {e}")
        raise HTTPException(status_code=503, detail="assistant_unavailable")

    return {
        "reply": reply,
        "tool_calls": collected_tool_calls,
        "venues": collected_venues,
        "reservations": collected_reservations,
        "pending_action": pending_action,
    }


# --- Confirm endpoint ---

@router.post("/confirm")
def assistant_confirm(
    body: ConfirmRequest,
    user: dict = Depends(require_assistant_customer),
    conn: psycopg.Connection = Depends(get_conn),
):
    if body.action not in WRITE_TOOLS:
        raise HTTPException(status_code=422, detail="invalid_action")

    if body.action == "create_reservation":
        reservation = create_reservation_logic(body.args, user, conn)
        return {
            "reply": "\uc608\uc57d\uc774 \uc644\ub8cc\ub418\uc5c8\uc2b5\ub2c8\ub2e4! (\ub370\ubaa8 \ud50c\ub7ab\ud3fc\uc774\ubbc0\ub85c \uc2e4\uc81c \uc5c5\uc18c\uc5d0\ub294 \uc804\ub2ec\ub418\uc9c0 \uc54a\uc2b5\ub2c8\ub2e4)",
            "reservation": reservation,
        }
    elif body.action == "cancel_reservation":
        reservation = cancel_reservation_logic(body.args, user, conn)
        return {
            "reply": "\uc608\uc57d\uc774 \ucde8\uc18c\ub418\uc5c8\uc2b5\ub2c8\ub2e4.",
            "reservation": reservation,
        }
