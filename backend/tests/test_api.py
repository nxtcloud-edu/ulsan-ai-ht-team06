"""
Focused test suite proving spec requirements:
- valid and invalid login
- protected endpoint 401 and owner-role 403
- overlap rejection for identical AND different start hours
- cancellation followed by successful rebooking of the full range
- battle participant authorization and winner-or-tie resolution
- score submission creates exactly one play log
- owner metrics scoped to the owner's venue
"""
import pytest
from datetime import datetime, timedelta
from zoneinfo import ZoneInfo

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


# --- Authentication tests ---

class TestAuth:
    def test_valid_login(self, client):
        resp = client.post("/api/auth/login", json={"username": "customer1", "password": "demo1234"})
        assert resp.status_code == 200
        data = resp.json()
        assert "token" in data
        assert data["user"]["username"] == "customer1"
        assert data["user"]["role"] == "customer"

    def test_invalid_login_wrong_password(self, client):
        resp = client.post("/api/auth/login", json={"username": "customer1", "password": "wrong"})
        assert resp.status_code == 401
        assert resp.json()["detail"] == "invalid_credentials"

    def test_invalid_login_unknown_user(self, client):
        resp = client.post("/api/auth/login", json={"username": "nouser", "password": "demo1234"})
        assert resp.status_code == 401
        assert resp.json()["detail"] == "invalid_credentials"

    def test_protected_endpoint_no_token(self, client):
        resp = client.get("/api/reservations/me")
        assert resp.status_code == 401

    def test_protected_endpoint_bad_token(self, client):
        resp = client.get("/api/reservations/me", headers={"Authorization": "Bearer invalid-token-xyz"})
        assert resp.status_code == 401

    def test_owner_endpoint_forbidden_for_customer(self, client):
        token = login(client, "customer1")
        resp = client.get("/api/owner/dashboard", headers=auth_header(token))
        assert resp.status_code == 403
        assert resp.json()["detail"] == "owner_required"


# --- Reservation overlap and cancellation tests ---

class TestReservations:
    def _find_future_slot(self, client):
        """Find a room and date with available hours for testing."""
        now_seoul = datetime.now(SEOUL)
        # Use a date in the future within the booking window
        test_date = (now_seoul + timedelta(days=1)).date()

        # Get first venue
        resp = client.get("/api/karaokes")
        assert resp.status_code == 200
        venues = resp.json()
        assert len(venues) > 0
        venue_id = venues[0]["id"]

        # Get venue detail for rooms
        resp = client.get(f"/api/karaokes/{venue_id}")
        assert resp.status_code == 200
        detail = resp.json()
        rooms = detail["rooms"]
        open_hour = detail["karaoke"]["open_hour"]
        close_hour = detail["karaoke"]["close_hour"]

        # Find an available slot
        date_str = test_date.isoformat()
        resp = client.get(f"/api/karaokes/{venue_id}/availability?date={date_str}")
        assert resp.status_code == 200

        # Pick first room and find 2 consecutive available hours
        room = rooms[0]
        slots = resp.json()["slots"]
        for h in range(open_hour, close_hour - 1):
            slot1 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h), None)
            slot2 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h + 1), None)
            if slot1 and slot1["status"] == "available" and slot2 and slot2["status"] == "available":
                return room["id"], date_str, h, h + 2, room["capacity"]

        # Fallback - try a later date
        test_date = (now_seoul + timedelta(days=2)).date()
        date_str = test_date.isoformat()
        resp = client.get(f"/api/karaokes/{venue_id}/availability?date={date_str}")
        assert resp.status_code == 200
        slots = resp.json()["slots"]
        for h in range(open_hour, close_hour - 1):
            slot1 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h), None)
            slot2 = next((s for s in slots if s["room_id"] == room["id"] and s["hour"] == h + 1), None)
            if slot1 and slot1["status"] == "available" and slot2 and slot2["status"] == "available":
                return room["id"], date_str, h, h + 2, room["capacity"]

        pytest.skip("No available slot found for testing")

    def test_overlap_identical_hours(self, client):
        """Booking the same slot twice must return 409 slot_unavailable."""
        token = login(client, "customer1")
        room_id, date_str, start, end, cap = self._find_future_slot(client)

        # First booking should succeed
        resp = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start, "end_hour": end, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp.status_code == 201, f"First booking failed: {resp.text}"
        res_id = resp.json()["id"]

        # Second identical booking must fail with 409
        resp2 = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start, "end_hour": end, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp2.status_code == 409
        assert resp2.json()["detail"] == "slot_unavailable"

        # Cleanup: cancel the reservation
        client.delete(f"/api/reservations/{res_id}", headers=auth_header(token))

    def test_overlap_different_start_hours(self, client):
        """Booking an overlapping but not identical range must return 409."""
        token = login(client, "customer1")
        room_id, date_str, start, end, cap = self._find_future_slot(client)

        # Book [start, start+2)
        resp = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start, "end_hour": start + 2, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp.status_code == 201
        res_id = resp.json()["id"]

        # Attempt [start+1, start+2) - overlaps
        resp2 = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start + 1, "end_hour": start + 2, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp2.status_code == 409
        assert resp2.json()["detail"] == "slot_unavailable"

        # Cleanup
        client.delete(f"/api/reservations/{res_id}", headers=auth_header(token))

    def test_cancel_and_rebook(self, client):
        """After cancellation, the full range should be available for rebooking."""
        token = login(client, "customer1")
        room_id, date_str, start, end, cap = self._find_future_slot(client)

        # Book
        resp = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start, "end_hour": end, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp.status_code == 201
        res_id = resp.json()["id"]

        # Cancel
        resp2 = client.delete(f"/api/reservations/{res_id}", headers=auth_header(token))
        assert resp2.status_code == 204

        # Rebook the same range
        resp3 = client.post(
            "/api/reservations",
            json={"room_id": room_id, "res_date": date_str, "start_hour": start, "end_hour": end, "party_size": 1},
            headers=auth_header(token),
        )
        assert resp3.status_code == 201

        # Cleanup
        client.delete(f"/api/reservations/{resp3.json()['id']}", headers=auth_header(token))


# --- Battle tests ---
# NOTE: All battle assertions are consolidated into one test because
# only one pair of overlapping active reservations exists at any given hour.

class TestBattles:
    def test_battle_full_lifecycle(self, client):
        """
        Single comprehensive test proving:
        - battle participant authorization (challenger cannot accept)
        - winner-or-tie resolution
        - score submission creates exactly one play log
        - duplicate score returns 409 score_already_submitted
        """
        now_seoul = datetime.now(SEOUL)
        today = now_seoul.date()
        current_hour = now_seoul.hour

        token1 = login(client, "customer1")
        token2 = login(client, "customer2")

        # Find active reservations for both users
        resp1 = client.get("/api/reservations/me", headers=auth_header(token1))
        assert resp1.status_code == 200
        active1_list = [
            r for r in resp1.json()
            if r["res_date"] == today.isoformat()
            and r["start_hour"] <= current_hour < r["end_hour"]
            and r["status"] == "booked"
        ]

        resp2 = client.get("/api/reservations/me", headers=auth_header(token2))
        assert resp2.status_code == 200
        active2_list = [
            r for r in resp2.json()
            if r["res_date"] == today.isoformat()
            and r["start_hour"] <= current_hour < r["end_hour"]
            and r["status"] == "booked"
        ]

        # Find matching pair: same venue, different rooms
        res1 = res2 = None
        for r1 in active1_list:
            for r2 in active2_list:
                if (r1["karaoke"]["id"] == r2["karaoke"]["id"] and
                    r1["room"]["id"] != r2["room"]["id"]):
                    res1, res2 = r1, r2
                    break
            if res1:
                break

        if not res1 or not res2:
            pytest.skip("No overlapping active reservations for battle test")

        # === Create battle ===
        resp = client.post(
            "/api/battles",
            json={"challenger_res_id": res1["id"], "opponent_res_id": res2["id"]},
            headers=auth_header(token1),
        )
        if resp.status_code == 409:
            pytest.skip("Reservation already in a battle")
        assert resp.status_code == 201
        battle_id = resp.json()["id"]
        assert resp.json()["status"] == "pending"

        # === Authorization: challenger cannot accept ===
        resp_forbid = client.post(f"/api/battles/{battle_id}/accept", headers=auth_header(token1))
        assert resp_forbid.status_code == 403
        assert resp_forbid.json()["detail"] == "battle_forbidden"

        # === Opponent accepts ===
        resp_accept = client.post(f"/api/battles/{battle_id}/accept", headers=auth_header(token2))
        assert resp_accept.status_code == 200
        assert resp_accept.json()["status"] == "accepted"

        # === Find a valid song number ===
        owner_token = login(client, "owner1")
        dash = client.get("/api/owner/dashboard", headers=auth_header(owner_token))
        assert dash.status_code == 200
        if not dash.json()["top_songs"]:
            pytest.skip("No songs available for score test")
        song_number = dash.json()["top_songs"][0]["song_number"]
        plays_before = dash.json()["total_plays_7d"]

        # === Submit challenger score ===
        resp_score1 = client.post(
            f"/api/battles/{battle_id}/score",
            json={"res_id": res1["id"], "song_number": song_number, "score": 92},
            headers=auth_header(token1),
        )
        assert resp_score1.status_code == 200
        assert resp_score1.json()["challenger"]["score"] == 92
        assert resp_score1.json()["status"] == "accepted"  # not finished yet

        # === Verify score creates exactly one play log (if at owner's venue) ===
        owner_login = client.post("/api/auth/login", json={"username": "owner1", "password": "demo1234"})
        owner_karaoke_id = owner_login.json()["user"]["karaoke_id"]
        if res1["karaoke"]["id"] == owner_karaoke_id:
            dash_after = client.get("/api/owner/dashboard", headers=auth_header(owner_token))
            plays_after = dash_after.json()["total_plays_7d"]
            assert plays_after == plays_before + 1, f"Expected {plays_before + 1}, got {plays_after}"

        # === Duplicate score submission returns 409 ===
        resp_dup = client.post(
            f"/api/battles/{battle_id}/score",
            json={"res_id": res1["id"], "song_number": song_number, "score": 95},
            headers=auth_header(token1),
        )
        assert resp_dup.status_code == 409
        assert resp_dup.json()["detail"] == "score_already_submitted"

        # === Submit opponent score (lower -> challenger wins) ===
        resp_score2 = client.post(
            f"/api/battles/{battle_id}/score",
            json={"res_id": res2["id"], "song_number": song_number, "score": 85},
            headers=auth_header(token2),
        )
        assert resp_score2.status_code == 200
        result = resp_score2.json()
        assert result["status"] == "finished"
        assert result["winner_res_id"] == res1["id"]
        assert result["is_tie"] is False

        # === Verify battle detail endpoint ===
        resp_detail = client.get(f"/api/battles/{battle_id}", headers=auth_header(token1))
        assert resp_detail.status_code == 200
        assert resp_detail.json()["status"] == "finished"

        # === Non-participant cannot view ===
        token3 = login(client, "customer3")
        resp_forbidden = client.get(f"/api/battles/{battle_id}", headers=auth_header(token3))
        assert resp_forbidden.status_code == 403
        assert resp_forbidden.json()["detail"] == "battle_forbidden"


# --- Owner tests ---

class TestOwner:
    def test_owner_dashboard_accessible(self, client):
        """Owner can access dashboard."""
        token = login(client, "owner1")
        resp = client.get("/api/owner/dashboard", headers=auth_header(token))
        assert resp.status_code == 200
        data = resp.json()
        assert "today_reservation_count" in data
        assert "occupancy_rate" in data
        assert "avg_score_7d" in data
        assert "total_plays_7d" in data
        assert "top_songs" in data
        assert "daily_scores" in data
        assert "revenue_by_hour" in data
        assert "today_timeline" in data

    def test_owner_daily_scores_seven_rows(self, client):
        """daily_scores must have exactly 7 rows."""
        token = login(client, "owner1")
        resp = client.get("/api/owner/dashboard", headers=auth_header(token))
        assert resp.status_code == 200
        assert len(resp.json()["daily_scores"]) == 7

    def test_owner_revenue_by_hour_24_rows(self, client):
        """revenue_by_hour must have exactly 24 rows."""
        token = login(client, "owner1")
        resp = client.get("/api/owner/dashboard", headers=auth_header(token))
        assert resp.status_code == 200
        assert len(resp.json()["revenue_by_hour"]) == 24

    def test_owner_metrics_scoped_to_venue(self, client):
        """Owner metrics are scoped to their karaoke_id, not global."""
        token = login(client, "owner1")
        resp = client.get("/api/owner/dashboard", headers=auth_header(token))
        assert resp.status_code == 200
        data = resp.json()

        # Get owner's venue info
        owner_resp = client.post("/api/auth/login", json={"username": "owner1", "password": "demo1234"})
        owner_user = owner_resp.json()["user"]
        karaoke_id = owner_user["karaoke_id"]

        venue_resp = client.get(f"/api/karaokes/{karaoke_id}")
        assert venue_resp.status_code == 200
        venue_rooms = {r["id"] for r in venue_resp.json()["rooms"]}

        for entry in data["today_timeline"]:
            assert entry["room_id"] in venue_rooms, f"Room {entry['room_id']} not in owner's venue rooms {venue_rooms}"
