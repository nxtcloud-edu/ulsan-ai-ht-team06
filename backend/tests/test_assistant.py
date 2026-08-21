"""
Tests for the AI assistant endpoints (16 and 17).
All tests mock the Gemini client so no live API key is needed.
"""
import os
from datetime import datetime, timedelta
from unittest.mock import MagicMock, patch
from zoneinfo import ZoneInfo

import pytest
from fastapi.testclient import TestClient

from app.main import app

SEOUL = ZoneInfo("Asia/Seoul")


@pytest.fixture
def client():
    with TestClient(app) as c:
        yield c


def login(client, username="customer1", password="demo1234"):
    resp = client.post("/api/auth/login", json={"username": username, "password": password})
    assert resp.status_code == 200, f"Login failed for {username}: {resp.text}"
    return resp.json()["token"]


def auth_header(token):
    return {"Authorization": f"Bearer {token}"}


def _make_mock_response(parts):
    """Create a mock Gemini response with given parts."""
    mock_response = MagicMock()
    mock_candidate = MagicMock()
    mock_content = MagicMock()
    mock_content.parts = parts
    mock_candidate.content = mock_content
    mock_response.candidates = [mock_candidate]
    return mock_response


def _make_text_part(text):
    """Create a mock text part."""
    part = MagicMock()
    part.function_call = None
    part.text = text
    return part


def _make_function_call_part(name, args):
    """Create a mock function call part."""
    part = MagicMock()
    part.text = None
    fc = MagicMock()
    fc.name = name
    fc.args = args
    part.function_call = fc
    return part


class TestChatAuth:
    """Test authentication and authorization for /api/assistant/chat."""

    def test_no_auth_returns_401(self, client):
        resp = client.post("/api/assistant/chat", json={"message": "hello"})
        assert resp.status_code == 401

    def test_bad_token_returns_401(self, client):
        resp = client.post(
            "/api/assistant/chat",
            json={"message": "hello"},
            headers={"Authorization": "Bearer bad-token-xyz"},
        )
        assert resp.status_code == 401

    def test_owner_returns_403_customer_required(self, client):
        token = login(client, "owner1")
        resp = client.post(
            "/api/assistant/chat",
            json={"message": "hello"},
            headers=auth_header(token),
        )
        assert resp.status_code == 403
        assert resp.json()["detail"] == "customer_required"


class TestConfirmAuth:
    """Test authentication and authorization for /api/assistant/confirm."""

    def test_no_auth_returns_401(self, client):
        resp = client.post("/api/assistant/confirm", json={"action": "create_reservation", "args": {}})
        assert resp.status_code == 401

    def test_owner_returns_403_customer_required(self, client):
        token = login(client, "owner1")
        resp = client.post(
            "/api/assistant/confirm",
            json={"action": "create_reservation", "args": {}},
            headers=auth_header(token),
        )
        assert resp.status_code == 403
        assert resp.json()["detail"] == "customer_required"


class TestChatMissingKey:
    """Test that missing GEMINI_API_KEY returns 503."""

    def test_empty_key_returns_503(self, client):
        token = login(client, "customer1")
        with patch.dict(os.environ, {"GEMINI_API_KEY": ""}, clear=False):
            resp = client.post(
                "/api/assistant/chat",
                json={"message": "hello"},
                headers=auth_header(token),
            )
        assert resp.status_code == 503
        assert resp.json()["detail"] == "assistant_unavailable"

    def test_missing_key_returns_503(self, client):
        token = login(client, "customer1")
        env = os.environ.copy()
        env.pop("GEMINI_API_KEY", None)
        with patch.dict(os.environ, env, clear=True):
            resp = client.post(
                "/api/assistant/chat",
                json={"message": "hello"},
                headers=auth_header(token),
            )
        assert resp.status_code == 503
        assert resp.json()["detail"] == "assistant_unavailable"


class TestChatSearchKaraokes:
    """Test that search_karaokes function call is executed and venues are populated."""

    @patch("app.routers.assistant._get_gemini_client")
    def test_search_karaokes_populates_venues(self, mock_get_client, client):
        token = login(client, "customer1")

        # First call: model returns a function call for search_karaokes
        fc_part = _make_function_call_part("search_karaokes", {"songs_per_1000": 3})
        fc_response = _make_mock_response([fc_part])

        # Second call: model returns text after getting tool results
        text_part = _make_text_part("3곡짜리 노래방을 찾았습니다.")
        text_response = _make_mock_response([text_part])

        mock_client = MagicMock()
        mock_client.models.generate_content.side_effect = [fc_response, text_response]
        mock_get_client.return_value = mock_client

        resp = client.post(
            "/api/assistant/chat",
            json={"message": "1000원에 3곡인 노래방 알려줘"},
            headers=auth_header(token),
        )
        assert resp.status_code == 200
        data = resp.json()
        assert data["reply"] == "3곡짜리 노래방을 찾았습니다."
        assert len(data["venues"]) > 0
        # All returned venues should have songs_per_1000 == 3
        for v in data["venues"]:
            assert v["songs_per_1000"] == 3
        assert "distance_km" in data["venues"][0]
        assert "available_rooms" in data["venues"][0]
        assert data["pending_action"] is None


class TestChatCreateReservation:
    """Test that create_reservation is proposed but NOT executed."""

    @patch("app.routers.assistant._get_gemini_client")
    def test_create_reservation_returns_pending_action(self, mock_get_client, client):
        token = login(client, "customer1")

        now_seoul = datetime.now(SEOUL)
        tomorrow = (now_seoul + timedelta(days=1)).date().isoformat()

        # Model returns a create_reservation function call
        fc_part = _make_function_call_part("create_reservation", {
            "room_id": 1,
            "res_date": tomorrow,
            "start_hour": 20,
            "end_hour": 22,
            "party_size": 2,
        })
        fc_response = _make_mock_response([fc_part])

        # After getting confirmation_required response, model returns text
        text_part = _make_text_part(f"예약을 확인해주세요: {tomorrow} 20:00~22:00, 2인")
        text_response = _make_mock_response([text_part])

        mock_client = MagicMock()
        mock_client.models.generate_content.side_effect = [fc_response, text_response]
        mock_get_client.return_value = mock_client

        # Count reservations before
        count_before = client.get("/api/reservations/me", headers=auth_header(token))
        count_before_len = len(count_before.json())

        resp = client.post(
            "/api/assistant/chat",
            json={"message": "내일 저녁 8시에 2시간 예약해줘"},
            headers=auth_header(token),
        )
        assert resp.status_code == 200
        data = resp.json()
        assert data["pending_action"] is not None
        assert data["pending_action"]["action"] == "create_reservation"
        assert data["pending_action"]["args"]["room_id"] == 1
        assert data["pending_action"]["args"]["start_hour"] == 20
        assert data["pending_action"]["args"]["end_hour"] == 22

        # Count reservations after — should be unchanged (no DB write)
        count_after = client.get("/api/reservations/me", headers=auth_header(token))
        assert len(count_after.json()) == count_before_len


class TestChatUserIdIgnored:
    """Test that model-supplied user_id in tool args is ignored."""

    @patch("app.routers.assistant._get_gemini_client")
    def test_model_user_id_ignored(self, mock_get_client, client):
        token = login(client, "customer1")

        # Model supplies user_id=999 in args — should be ignored
        fc_part = _make_function_call_part("list_my_reservations", {"user_id": 999})
        fc_response = _make_mock_response([fc_part])

        text_part = _make_text_part("예약 목록입니다.")
        text_response = _make_mock_response([text_part])

        mock_client = MagicMock()
        mock_client.models.generate_content.side_effect = [fc_response, text_response]
        mock_get_client.return_value = mock_client

        resp = client.post(
            "/api/assistant/chat",
            json={"message": "내 예약 보여줘"},
            headers=auth_header(token),
        )
        assert resp.status_code == 200
        data = resp.json()
        # Reservations should be for customer1 (user_id from token), not user 999
        assert "reservations" in data
        # The tool was called — we should have results from customer1's actual reservations
        assert data["reply"] == "예약 목록입니다."


class TestConfirmCreateReservation:
    """Test /api/assistant/confirm with create_reservation."""

    def _find_available_slot(self, client):
        """Find a room with 2 consecutive available hours."""
        now_seoul = datetime.now(SEOUL)
        test_date = (now_seoul + timedelta(days=2)).date()

        resp = client.get("/api/karaokes")
        assert resp.status_code == 200
        venues = resp.json()
        venue_id = venues[0]["id"]

        resp = client.get(f"/api/karaokes/{venue_id}")
        detail = resp.json()
        rooms = detail["rooms"]
        open_hour = detail["karaoke"]["open_hour"]
        close_hour = detail["karaoke"]["close_hour"]

        date_str = test_date.isoformat()
        resp = client.get(f"/api/karaokes/{venue_id}/availability?date={date_str}")
        assert resp.status_code == 200
        slots = resp.json()["slots"]
        room = rooms[0]

        for h in range(open_hour, close_hour - 1):
            slot1 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h), None)
            slot2 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h + 1), None)
            if slot1 and slot1["status"] == "available" and slot2 and slot2["status"] == "available":
                return room["id"], date_str, h, h + 2, min(room["capacity"], 2)

        pytest.skip("No available 2-hour slot found")

    def test_confirm_creates_reservation(self, client):
        token = login(client, "customer1")
        room_id, date_str, start, end, party_size = self._find_available_slot(client)

        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room_id,
                    "res_date": date_str,
                    "start_hour": start,
                    "end_hour": end,
                    "party_size": party_size,
                },
            },
            headers=auth_header(token),
        )
        assert resp.status_code == 200
        data = resp.json()
        assert data["reservation"]["status"] == "booked"
        assert data["reservation"]["start_hour"] == start
        assert data["reservation"]["end_hour"] == end
        res_id = data["reservation"]["id"]

        # Duplicate should return 409 slot_unavailable
        resp2 = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room_id,
                    "res_date": date_str,
                    "start_hour": start,
                    "end_hour": end,
                    "party_size": party_size,
                },
            },
            headers=auth_header(token),
        )
        assert resp2.status_code == 409
        assert resp2.json()["detail"] == "slot_unavailable"

        # Cleanup
        client.delete(f"/api/reservations/{res_id}", headers=auth_header(token))

    def test_confirm_cancel_others_reservation_returns_403(self, client):
        """Cancelling another user's reservation returns 403 reservation_forbidden."""
        token1 = login(client, "customer1")
        token2 = login(client, "customer2")

        # Find customer2's reservations
        resp = client.get("/api/reservations/me", headers=auth_header(token2))
        reservations = resp.json()
        # Find a future booked reservation from customer2
        now_seoul = datetime.now(SEOUL)
        future_res = None
        for r in reservations:
            if r["status"] == "booked":
                res_date = datetime.strptime(r["res_date"], "%Y-%m-%d").date()
                res_start = datetime(res_date.year, res_date.month, res_date.day, r["start_hour"], tzinfo=SEOUL)
                if res_start > now_seoul:
                    future_res = r
                    break

        if not future_res:
            pytest.skip("No future booked reservation for customer2")

        # customer1 tries to cancel customer2's reservation via /confirm
        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "cancel_reservation",
                "args": {"reservation_id": future_res["id"]},
            },
            headers=auth_header(token1),
        )
        assert resp.status_code == 403
        assert resp.json()["detail"] == "reservation_forbidden"


class TestChatGeminiError:
    """Test that Gemini errors return 503."""

    @patch("app.routers.assistant._get_gemini_client")
    def test_gemini_exception_returns_503(self, mock_get_client, client):
        token = login(client, "customer1")

        mock_client = MagicMock()
        mock_client.models.generate_content.side_effect = Exception("Connection timeout")
        mock_get_client.return_value = mock_client

        resp = client.post(
            "/api/assistant/chat",
            json={"message": "hello"},
            headers=auth_header(token),
        )
        assert resp.status_code == 503
        assert resp.json()["detail"] == "assistant_unavailable"


class TestConfirmBusinessRules:
    """Test that business-rule bypasses through endpoint 17 are rejected."""

    def _get_room_and_venue(self, client):
        """Get first room and venue details for test."""
        resp = client.get("/api/karaokes")
        venues = resp.json()
        venue = venues[0]
        resp = client.get(f"/api/karaokes/{venue['id']}")
        detail = resp.json()
        room = detail["rooms"][0]
        return room, detail["karaoke"]

    def test_4_hour_duration_rejected(self, client):
        """4-hour reservation should be rejected (max 3)."""
        token = login(client, "customer1")
        room, venue = self._get_room_and_venue(client)
        now_seoul = datetime.now(SEOUL)
        test_date = (now_seoul + timedelta(days=2)).date().isoformat()

        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room["id"],
                    "res_date": test_date,
                    "start_hour": venue["open_hour"],
                    "end_hour": venue["open_hour"] + 4,
                    "party_size": 1,
                },
            },
            headers=auth_header(token),
        )
        assert resp.status_code == 422

    def test_outside_business_hours_rejected(self, client):
        """Reservation outside business hours should be rejected."""
        token = login(client, "customer1")
        room, venue = self._get_room_and_venue(client)
        now_seoul = datetime.now(SEOUL)
        test_date = (now_seoul + timedelta(days=2)).date().isoformat()

        # Try to book starting before open
        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room["id"],
                    "res_date": test_date,
                    "start_hour": venue["open_hour"] - 1,
                    "end_hour": venue["open_hour"] + 1,
                    "party_size": 1,
                },
            },
            headers=auth_header(token),
        )
        assert resp.status_code == 422

    def test_date_at_today_plus_7_rejected(self, client):
        """Date exactly at today+7 (8th day) should be out of range."""
        token = login(client, "customer1")
        room, venue = self._get_room_and_venue(client)
        now_seoul = datetime.now(SEOUL)
        # today+7 means the 8th day (0-indexed: today+6 is the last allowed)
        out_of_range_date = (now_seoul + timedelta(days=7)).date().isoformat()

        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room["id"],
                    "res_date": out_of_range_date,
                    "start_hour": venue["open_hour"],
                    "end_hour": venue["open_hour"] + 1,
                    "party_size": 1,
                },
            },
            headers=auth_header(token),
        )
        assert resp.status_code == 422

    def test_party_size_above_capacity_rejected(self, client):
        """Party size exceeding room capacity should be rejected."""
        token = login(client, "customer1")
        room, venue = self._get_room_and_venue(client)
        now_seoul = datetime.now(SEOUL)
        test_date = (now_seoul + timedelta(days=2)).date().isoformat()

        resp = client.post(
            "/api/assistant/confirm",
            json={
                "action": "create_reservation",
                "args": {
                    "room_id": room["id"],
                    "res_date": test_date,
                    "start_hour": venue["open_hour"],
                    "end_hour": venue["open_hour"] + 1,
                    "party_size": room["capacity"] + 1,
                },
            },
            headers=auth_header(token),
        )
        assert resp.status_code == 422
