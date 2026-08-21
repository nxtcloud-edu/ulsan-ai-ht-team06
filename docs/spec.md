---
status: current
version: 3.2
updated: 2026-08-21
scope: karaoke-discovery-reservations-battles-owner-dashboard
---

# 모두의 노래방

## One Platform for Every Karaoke

<summary>
Customers discover seeded Ulsan karaoke venues on a Kakao map, compare each venue's coin rate, inspect live room availability, and reserve a room. Customers in active rooms can challenge another room in the same venue. Owners see booking, song, score, and estimated revenue metrics for their venue.
</summary>

This document is the canonical product, schema, API, execution, and verification specification. Implementations must not invent fields or behavior outside this document. Contract changes require lead approval before dependent work continues.

## 1. Goals

### Customer goals

- Discover karaoke venues on a map or fallback list.
- Compare a venue-wide coin rate of either 2 or 3 songs per KRW 1,000.
- See room availability for today through the next six days.
- Reserve one room for one to three whole hours.
- List and cancel personal reservations.
- Challenge another currently occupied room in the same venue.

### Owner goals

- See today's booking count and occupancy.
- See seven-day song, score, and play-count metrics.
- See estimated revenue derived from play logs and the venue's coin rate.
- See today's room timeline.

### Demo disclaimer

The application is a hackathon demo. Venue names, addresses, and coordinates are a fixed snapshot of real Ulsan businesses. Rooms, availability, reservations, coin rates, usage logs, and dashboard metrics are simulated and are not connected to those businesses. The UI and README must state that reservations are not transmitted to a real venue.

## 2. Frozen Product Decisions

<decision id="venue-source">
The runtime venue list comes only from PostgreSQL seed data. Kakao Maps JavaScript SDK renders those coordinates. Kakao Local keyword search is not used at runtime.
</decision>

<decision id="coin-rate">
Each venue has one `songs_per_1000` value, either `2` or `3`, shared by all rooms. There is no `price_items` table. Reservation requests contain no price or payment field.
</decision>

<decision id="estimated-revenue">
Estimated revenue is proportional: `round(play_count * 1000 / songs_per_1000)`. No bundle rounding is applied. It is an estimate, not an accounting total.
</decision>

<decision id="reservation-time">
Reservations start on a whole hour, use an exclusive `end_hour`, and last one to three hours. A venue operates within one calendar date with `0 <= open_hour < close_hour <= 24`. Overnight business hours are out of scope.
</decision>

<decision id="availability-count">
`available_rooms` means rooms available during the current Asia/Seoul hour. It is `0` when the venue is closed.
</decision>

<decision id="booking-window">
Customers may book today through today plus six days, using Asia/Seoul dates. Past dates and dates beyond this seven-day window are rejected.
</decision>

<decision id="battle-scope">
A battle can be created only between two different customers whose booked reservations are currently active, overlap, and belong to rooms in the same venue.
</decision>

<decision id="browser-session">
The bearer token and user object are stored in `sessionStorage`, not `localStorage`, so two tabs can use different demo accounts while each tab still survives refresh.
</decision>

<decision id="tunnel-readiness">
An owned Cloudflare domain and named tunnel are not currently available. Local execution is the required path. The `cloudflared` service remains behind an optional Compose profile until `TUNNEL_HOST` and `TUNNEL_TOKEN` are supplied.
</decision>

## 3. Scope

### In scope

- Kakao Maps JavaScript SDK initialization and marker rendering.
- Ten fixed, seeded Ulsan venues with real names, addresses, and coordinates.
- Venue detail, venue-wide coin rate, room list, and hourly availability grid.
- Reservation creation, personal list, cancellation, and concurrent overlap rejection.
- Room-versus-room battle with manual song number and score entry.
- Three-second polling for battle lobby and scoreboard state.
- Owner KPIs, top songs, daily score activity, estimated hourly revenue, and today's timeline.
- Deterministic mock data sufficient for every demo path.
- Map failure fallback using the same API venue data.

### Out of scope

- Signup, password reset, logout, token expiry, and production authentication.
- Payments or tracking actual coin insertion.
- Reviews, notifications, and admin CRUD screens.
- WebSockets.
- Kakao Local keyword search or runtime synchronization with Kakao place data.
- Overnight reservations or hours greater than `24`.
- Real venue booking integration.
- Production deployment hardening.

## 4. Success Criteria

The implementation is complete only when all of the following are demonstrated after a clean volume rebuild:

1. `docker compose up --build` starts `db`, `backend`, and `frontend`; `db` becomes healthy.
2. `GET http://localhost:5173/api/health` reaches the backend through the Vite proxy and reports a healthy database.
3. All four demo accounts log in and reach the correct customer or owner route.
4. The map shows ten markers; with no Kakao key, the same ten venues remain usable as a list.
5. A customer books a one-to-three-hour range and every covered grid cell immediately becomes unavailable.
6. An overlapping booking returns `409`; cancellation frees the full range for rebooking.
7. Two tabs using different customer accounts create, accept, score, and finish a battle within one polling interval.
8. The owner dashboard shows a visible 20:00-23:00 activity peak and concentrated top songs from the seeded data.
9. Backend tests pass and the frontend production build or typecheck succeeds.

## 5. Architecture

```mermaid
graph LR
  U[Browser] -->|local| F[frontend<br/>Vite :5173]
  U -. optional public path .-> CF[Cloudflare]
  CF --> CD[cloudflared<br/>optional profile]
  CD --> F
  F -. server.proxy /api .-> B[backend<br/>FastAPI :8000]
  B --> D[(db<br/>PostgreSQL 16 :5432)]
  U -. JavaScript SDK .-> K[Kakao Maps]
```

### Services

| Service | Runtime | Required behavior |
| --- | --- | --- |
| `db` | `postgres:16` | Named volume, initialization scripts, healthcheck, Asia/Seoul timezone |
| `backend` | `python:3.12-slim` | Uvicorn reload, source mount, waits for healthy `db` |
| `frontend` | `node:20-alpine` | Vite dev server on `0.0.0.0:5173`, source mount |
| `cloudflared` | official Cloudflare image | Optional `tunnel` Compose profile; forwards to `frontend:5173` |

No nginx or CORS layer is used. The browser calls relative `/api` URLs and Vite proxies them to `http://backend:8000`.

### Vite requirements

```ts
server: {
  host: "0.0.0.0",
  proxy: { "/api": "http://backend:8000" },
  hmr: false,
  // Include TUNNEL_HOST only when it is configured.
  allowedHosts: ["localhost", "127.0.0.1"]
}
```

`TUNNEL_HOST` must be appended to `allowedHosts` through Vite environment loading when present. Do not use `allowedHosts: true`.

### Environment contract

`.env.example` contains exactly these user-supplied variables:

```dotenv
POSTGRES_DB=karaoke
POSTGRES_USER=karaoke
POSTGRES_PASSWORD=karaoke_dev
VITE_KAKAO_JS_KEY=
TUNNEL_HOST=
TUNNEL_TOKEN=
TZ=Asia/Seoul
```

Compose constructs `DATABASE_URL` for the backend from the PostgreSQL variables. `.env` is ignored by Git. `VITE_KAKAO_JS_KEY` is a Kakao JavaScript key, not a REST API key.

### Tunnel activation

Local startup does not require Cloudflare:

```bash
docker compose up --build
```

After an owned domain, named tunnel, DNS route, token, and Kakao site-domain registration exist:

```bash
docker compose --profile tunnel up --build
```

`TUNNEL_HOST` is a hostname without a scheme. The Kakao console site domain uses `https://<TUNNEL_HOST>`. Quick tunnels are not supported because their rotating hostnames break Kakao domain allowlisting.

For local map verification, the same Kakao application must register `http://localhost:5173` as a Web platform site domain.

## 6. Data Model

```mermaid
erDiagram
  karaokes ||--o{ users : owns
  karaokes ||--o{ rooms : has
  karaokes ||--o{ play_logs : aggregates
  users ||--o{ reservations : books
  users ||--o{ play_logs : sings
  rooms ||--o{ reservations : receives
  reservations ||--o{ play_logs : contains
  reservations ||--o{ battles : participates
  songs ||--o{ play_logs : identifies
```

There are seven tables. PostgreSQL identity IDs are `BIGINT` throughout.

### `karaokes`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `name` | `VARCHAR(120)` | Not null |
| `address` | `TEXT` | Not null |
| `lat` | `DOUBLE PRECISION` | Not null, `-90 <= lat <= 90` |
| `lng` | `DOUBLE PRECISION` | Not null, `-180 <= lng <= 180` |
| `phone` | `VARCHAR(30)` | Nullable when not verified |
| `open_hour` | `SMALLINT` | Not null, `0 <= open_hour < 24` |
| `close_hour` | `SMALLINT` | Not null, `0 < close_hour <= 24`, greater than `open_hour` |
| `thumbnail` | `TEXT` | Not null, local application asset path |
| `songs_per_1000` | `SMALLINT` | Not null, only `2` or `3` |

The KRW amount is the fixed product constant `1000`; only `songs_per_1000` varies by venue.

### `users`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `username` | `VARCHAR(50)` | Unique, not null |
| `password` | `VARCHAR(100)` | Not null; plaintext demo credential only |
| `nickname` | `VARCHAR(50)` | Not null |
| `role` | `VARCHAR(10)` | `customer` or `owner` |
| `karaoke_id` | `BIGINT` | Nullable FK to `karaokes.id` |

An owner must have `karaoke_id`; a customer must have `karaoke_id IS NULL`. Enforce this with a check constraint.

### `rooms`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `karaoke_id` | `BIGINT` | Not-null FK to `karaokes.id` |
| `name` | `VARCHAR(50)` | Not null |
| `room_type` | `VARCHAR(10)` | `small`, `medium`, or `party` |
| `capacity` | `SMALLINT` | Not null, greater than `0` |

Use an index on `rooms(karaoke_id)`.

### `reservations`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `room_id` | `BIGINT` | Not-null FK to `rooms.id` |
| `user_id` | `BIGINT` | Not-null FK to `users.id` |
| `res_date` | `DATE` | Not null |
| `start_hour` | `SMALLINT` | Not null, `0 <= start_hour < 24` |
| `end_hour` | `SMALLINT` | Not null, `0 < end_hour <= 24`, greater than `start_hour` |
| `party_size` | `SMALLINT` | Not null, greater than `0` |
| `status` | `VARCHAR(10)` | `booked` or `cancelled` |
| `created_at` | `TIMESTAMPTZ` | Not null, default `now()` |

The API enforces venue hours, one-to-three-hour duration, booking window, room capacity, ownership, and future cancellation rules.

Reservation overlap is a database invariant, not an application-only precheck:

```sql
CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE reservations
ADD CONSTRAINT reservations_no_overlap
EXCLUDE USING gist (
  room_id WITH =,
  res_date WITH =,
  int4range(start_hour, end_hour, '[)') WITH &&
)
WHERE (status = 'booked');
```

The backend maps PostgreSQL exclusion violation SQLSTATE `23P01` to `409 Conflict`. Cancelling updates `status` to `cancelled`, which removes the row from the exclusion predicate and frees the range.

Use indexes on `reservations(user_id, res_date)` and `reservations(room_id, res_date)`.

### `songs`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `number` | `VARCHAR(6)` | Unique, not null, 5-6 decimal digits |
| `title` | `VARCHAR(200)` | Not null |
| `artist` | `VARCHAR(120)` | Not null |

### `play_logs`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `reservation_id` | `BIGINT` | Not-null FK to `reservations.id` |
| `karaoke_id` | `BIGINT` | Not-null FK to `karaokes.id` |
| `user_id` | `BIGINT` | Not-null FK to `users.id` |
| `song_id` | `BIGINT` | Not-null FK to `songs.id` |
| `score` | `SMALLINT` | Not null, `0 <= score <= 100` |
| `played_at` | `TIMESTAMPTZ` | Not null |

The application derives `karaoke_id` and `user_id` from the reservation when writing battle scores; clients never submit them. Use an index on `play_logs(karaoke_id, played_at)`.

### `battles`

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `BIGINT GENERATED BY DEFAULT AS IDENTITY` | Primary key |
| `challenger_res_id` | `BIGINT` | Not-null FK to `reservations.id` |
| `opponent_res_id` | `BIGINT` | Not-null FK to `reservations.id`; different from challenger |
| `status` | `VARCHAR(10)` | `pending`, `accepted`, or `finished` |
| `challenger_score` | `SMALLINT` | Nullable, `0 <= score <= 100` |
| `opponent_score` | `SMALLINT` | Nullable, `0 <= score <= 100` |
| `winner_res_id` | `BIGINT` | Nullable FK to `reservations.id`; one of the two participants |
| `created_at` | `TIMESTAMPTZ` | Not null, default `now()` |

A finished tie has both scores, `winner_res_id IS NULL`, and API field `is_tie: true`. Use indexes on `battles(challenger_res_id, status)` and `battles(opponent_res_id, status)`.

## 7. Time and Money Semantics

- All business dates, current-session checks, and dashboard date boundaries use `Asia/Seoul`.
- API dates use `YYYY-MM-DD`.
- Hours are integers. A reservation from `20` to `22` covers `[20:00, 22:00)` and occupies grid hours `20` and `21`.
- `close_hour=24` means midnight at the end of `res_date`.
- The current room-availability slot is `[current hour, current hour + 1)`.
- `available_rooms` is zero outside `[open_hour, close_hour)`.
- All currency fields are integer KRW.
- A venue's display rate is `1,000원에 {songs_per_1000}곡`.
- Seven-day metrics include today and the previous six Asia/Seoul calendar dates.
- Estimated revenue per aggregate bucket is `round(play_count * 1000.0 / songs_per_1000)`.

## 8. API Contract

This section defines exactly 15 endpoints.

### Conventions

- Base path: `/api`.
- JSON request and response keys use `snake_case`.
- Protected endpoints require `Authorization: Bearer <token>`.
- Tokens are UUID strings held in one in-memory dictionary in a single Uvicorn worker.
- Tokens have no expiry and disappear on backend restart.
- Except for the health endpoint's fixed status object and `204` responses, errors use `{"detail":"<error_code>"}`.
- `401` means missing, malformed, or unknown bearer token.
- `403` means the authenticated user lacks the required role or does not own the target resource.
- `404` means the target ID or song number does not exist.
- `409` means valid input conflicts with current state.
- FastAPI validation failures use `422`.

### Shared objects

#### User

```json
{
  "id": 1,
  "username": "customer1",
  "nickname": "민수",
  "role": "customer",
  "karaoke_id": null
}
```

#### Room

```json
{
  "id": 1,
  "name": "1번방",
  "room_type": "small",
  "capacity": 2
}
```

#### Reservation

```json
{
  "id": 1,
  "res_date": "2026-08-21",
  "start_hour": 20,
  "end_hour": 22,
  "party_size": 2,
  "status": "booked",
  "room": {
    "id": 1,
    "name": "1번방",
    "room_type": "small",
    "capacity": 2
  },
  "karaoke": {
    "id": 1,
    "name": "Venue name",
    "address": "Venue address"
  }
}
```

#### Battle

```json
{
  "id": 1,
  "status": "accepted",
  "challenger": {
    "reservation_id": 11,
    "user_id": 1,
    "nickname": "민수",
    "room_id": 3,
    "room_name": "3번방",
    "score": 92
  },
  "opponent": {
    "reservation_id": 12,
    "user_id": 2,
    "nickname": "지윤",
    "room_id": 4,
    "room_name": "4번방",
    "score": null
  },
  "winner_res_id": null,
  "is_tie": null
}
```

`is_tie` is `null` before finish, `true` for a finished tie, and `false` for a finished battle with a winner.

### 1. `GET /api/health`

Public health endpoint.

`200 OK`:

```json
{"status":"ok","database":true}
```

Run `SELECT 1`. Return `503` with `{"status":"error","database":false}` when the database check fails.

### 2. `POST /api/auth/login`

Public request:

```json
{"username":"customer1","password":"demo1234"}
```

`200 OK`:

```json
{
  "token": "5ec15e49-c41f-443f-b377-90c2fd67a42e",
  "user": {
    "id": 1,
    "username": "customer1",
    "nickname": "민수",
    "role": "customer",
    "karaoke_id": null
  }
}
```

Invalid credentials return `401` with `{"detail":"invalid_credentials"}`.

### 3. `GET /api/karaokes?lat={lat}&lng={lng}`

Public endpoint. `lat` and `lng` are optional but must be supplied together. The default point is `35.5384,129.3114`. Results are sorted by Haversine distance ascending.

`200 OK`:

```json
[
  {
    "id": 1,
    "name": "Venue name",
    "address": "Venue address",
    "lat": 35.540723,
    "lng": 129.337753,
    "phone": null,
    "open_hour": 10,
    "close_hour": 24,
    "thumbnail": "/venues/venue-01.webp",
    "coin_price": 1000,
    "songs_per_1000": 3,
    "distance_km": 1.82,
    "available_rooms": 4
  }
]
```

`distance_km` is rounded to two decimals. `available_rooms` applies the current-hour definition in Section 7 and excludes cancelled reservations.

### 4. `GET /api/karaokes/{id}`

Public endpoint.

`200 OK`:

```json
{
  "karaoke": {
    "id": 1,
    "name": "Venue name",
    "address": "Venue address",
    "lat": 35.540723,
    "lng": 129.337753,
    "phone": null,
    "open_hour": 10,
    "close_hour": 24,
    "thumbnail": "/venues/venue-01.webp",
    "coin_price": 1000,
    "songs_per_1000": 3
  },
  "rooms": [
    {"id":1,"name":"1번방","room_type":"small","capacity":2}
  ]
}
```

Unknown IDs return `404` with `{"detail":"karaoke_not_found"}`.

### 5. `GET /api/karaokes/{id}/availability?date={YYYY-MM-DD}`

Public endpoint. `date` is required and must be in the seven-day booking window.

`200 OK`:

```json
{
  "date": "2026-08-21",
  "open_hour": 10,
  "close_hour": 24,
  "slots": [
    {"room_id":1,"hour":10,"status":"available"},
    {"room_id":1,"hour":11,"status":"booked"}
  ]
}
```

Every room has one row per hour from `open_hour` through `close_hour - 1`. A multi-hour booked reservation marks every covered hour `booked`. Cancelled reservations do not occupy slots. An invalid date returns `422` with `{"detail":"date_out_of_range"}`.

### 6. `POST /api/reservations`

Customer request:

```json
{
  "room_id": 1,
  "res_date": "2026-08-21",
  "start_hour": 20,
  "end_hour": 22,
  "party_size": 2
}
```

`201 Created` returns a Reservation object.

Validation rules:

- User role is `customer`.
- Date is within the seven-day booking window.
- Start and end are whole hours within the venue's same-day business hours.
- Duration is one, two, or three hours.
- `party_size` does not exceed room capacity.
- The entire range is free.

Any exclusion-constraint collision returns `409` with `{"detail":"slot_unavailable"}`. The frontend maps this code to `이미 예약된 시간입니다`.

### 7. `GET /api/reservations/me`

Customer endpoint. `200 OK` returns Reservation objects owned by the authenticated user, newest `res_date` and `start_hour` first. Include booked and cancelled records. The frontend derives upcoming and past groups from Asia/Seoul time and status.

### 8. `DELETE /api/reservations/{id}`

Customer endpoint. Only the reservation owner may cancel. Cancellation is allowed only while status is `booked` and current Asia/Seoul time is before its start.

`204 No Content` has no body. The row is updated to `cancelled`.

- Another user's reservation: `403`, `{"detail":"reservation_forbidden"}`.
- Already cancelled: `409`, `{"detail":"reservation_already_cancelled"}`.
- Started or past reservation: `409`, `{"detail":"reservation_already_started"}`.

### 9. `GET /api/battles/open?challenger_res_id={id}`

Customer endpoint. `challenger_res_id` is required and must identify the authenticated user's currently active booked reservation.

Candidates must be another customer's currently active booked reservation, in a different room, at the same venue, with an overlapping reservation range.

`200 OK`:

```json
[
  {
    "opponent_res_id": 12,
    "nickname": "지윤",
    "room_id": 4,
    "room_name": "4번방",
    "start_hour": 20,
    "end_hour": 22
  }
]
```

The requester's own reservations and reservations already participating in a pending or accepted battle are excluded.

### 10. `GET /api/battles/me`

Customer polling endpoint.

`200 OK`:

```json
{
  "incoming": [],
  "outgoing": [],
  "active": []
}
```

- `incoming`: pending battles where the user owns `opponent_res_id` and both reservations are still current.
- `outgoing`: pending battles where the user owns `challenger_res_id` and both reservations are still current.
- `active`: accepted battles where the user owns either reservation.

Every array contains Battle objects ordered by newest first. Finished battles are retrieved through endpoint 14 and are not listed here.

### 11. `POST /api/battles`

Customer request:

```json
{"challenger_res_id":11,"opponent_res_id":12}
```

`201 Created` returns the pending Battle object.

The server repeats every eligibility rule from endpoint 9 inside the creation transaction. It must not trust a previously fetched candidate list. An ineligible or already-engaged reservation returns `409` with `{"detail":"battle_unavailable"}`.

### 12. `POST /api/battles/{id}/accept`

Customer endpoint with no body. Only the owner of `opponent_res_id` may accept. Both reservations must still be currently active.

`200 OK` returns the accepted Battle object.

- Wrong participant: `403`, `{"detail":"battle_forbidden"}`.
- Non-pending or expired battle: `409`, `{"detail":"battle_not_pending"}`.

### 13. `POST /api/battles/{id}/score`

Customer request:

```json
{"res_id":11,"song_number":"12345","score":92}
```

`200 OK` returns the updated Battle object.

Rules:

- Battle status must be `accepted`.
- `res_id` must be one battle participant and must belong to the authenticated user.
- `song_number` must identify an existing song.
- `score` is an integer from `0` through `100`.
- Each side submits only once; a repeat returns `409` with `{"detail":"score_already_submitted"}`.
- The battle update and `play_logs` insert occur in one database transaction.
- Once both scores exist, status becomes `finished`; higher score wins and equal scores produce a tie.

An accepted battle may still be scored after the reservation end time so an hour-boundary transition cannot interrupt an active demo.

### 14. `GET /api/battles/{id}`

Customer polling endpoint. Only either participant may access it. `200 OK` returns the Battle object with current scores, winner, and tie state. Non-participants receive `403` with `{"detail":"battle_forbidden"}`.

### 15. `GET /api/owner/dashboard`

Owner-only endpoint, always scoped to `user.karaoke_id`.

`200 OK`:

```json
{
  "today_reservation_count": 14,
  "occupancy_rate": 0.63,
  "avg_score_7d": 86.4,
  "total_plays_7d": 382,
  "top_songs": [
    {
      "rank": 1,
      "song_number": "12345",
      "title": "Song title",
      "artist": "Artist",
      "play_count": 37,
      "avg_score": 89.2
    }
  ],
  "daily_scores": [
    {"date":"2026-08-15","avg_score":85.1,"play_count":44}
  ],
  "revenue_by_hour": [
    {"hour":20,"play_count":38,"estimated_revenue":12667}
  ],
  "today_timeline": [
    {
      "reservation_id": 1,
      "room_id": 1,
      "room_name": "1번방",
      "nickname": "민수",
      "start_hour": 20,
      "end_hour": 22,
      "party_size": 2,
      "status": "booked"
    }
  ]
}
```

Metric definitions:

- `today_reservation_count`: today's booked, non-cancelled reservations.
- `occupancy_rate`: sum of today's booked room-hours divided by `room_count * (close_hour - open_hour)`.
- `avg_score_7d`: average score over seven days, rounded to one decimal; `null` when no plays exist.
- `total_plays_7d`: play-log count over seven days.
- `top_songs`: top ten by play count, then song number ascending; average score rounded to one decimal.
- `daily_scores`: exactly seven date rows in ascending order; days with no plays use `avg_score: null` and `play_count: 0`.
- `revenue_by_hour`: exactly 24 rows, grouped by Asia/Seoul `played_at` hour over seven days. Formula is `round(play_count * 1000.0 / songs_per_1000)`.
- `today_timeline`: today's booked, non-cancelled reservations ordered by room then start hour.

A customer receives `403` with `{"detail":"owner_required"}`.

## 9. Seed Contract

Seed scripts run only when PostgreSQL initializes a fresh volume. They must be ordered lexically under `/docker-entrypoint-initdb.d` and remain deterministic.

### Venue snapshot

- Seed exactly ten real karaoke businesses in Ulsan.
- Use Kakao Map place pages to verify each name, road address, latitude, and longitude at implementation time.
- Freeze the verified source URL and verification date in `db/seed/venue-sources.csv`; no runtime Local API call is permitted.
- Prefer Samsan-dong and Seongnam-dong while keeping markers geographically distinguishable.
- Use only verified phone numbers; otherwise seed `NULL`.
- Use local generic venue thumbnails under `frontend/public/venues/`; do not hotlink business photos.
- Seed demo same-day hours. At least the owner's venue uses `open_hour=0` and `close_hour=24` so current-session battle data is always valid after a clean rebuild.
- Seed five venues with `songs_per_1000=2` and five with `songs_per_1000=3` so rate comparison is visible.
- Treat rooms, hours, rates, availability, and metrics as simulated data even when venue identity is real.

### Demo users

Seed venues before the owner account because `users.karaoke_id` is a foreign key.

| Username | Password | Nickname | Role | Venue |
| --- | --- | --- | --- | --- |
| `customer1` | `demo1234` | `민수` | `customer` | `NULL` |
| `customer2` | `demo1234` | `지윤` | `customer` | `NULL` |
| `customer3` | `demo1234` | `서준` | `customer` | `NULL` |
| `owner1` | `demo1234` | `사장님` | `owner` | First seeded venue |

### Rooms

- Seed four to six rooms per venue.
- Include `small`, `medium`, and `party` in every venue.
- Use representative capacities such as 2, 4, 6, and 10.

### Songs and activity

- Seed 60 unique, real popular song titles and artists with unique 5-6 digit TJ-style numbers.
- Seed historical reservations before their play logs so every foreign key is valid.
- Seed seven Asia/Seoul calendar days of play logs.
- Make 20:00-23:00 the clear peak for the owner's venue, not only for the global dataset.
- Make the top five songs approximately 30% of plays in the owner's venue.
- Generate scores primarily in the 70-99 range with a center in the mid-80s.
- Ensure play counts demonstrate different estimated revenue for 2-song and 3-song venues.

### Today's reservations

- Use Asia/Seoul `CURRENT_DATE`; do not hardcode a date.
- Seed 12-18 booked reservations today across the owner's venue and other venues.
- Seed at least two different customers in different rooms at the owner's venue for the current hour so the battle demo has candidates immediately after a clean rebuild.
- Use non-overlapping ranges that satisfy the exclusion constraint.
- Seed several future reservations within the seven-day booking window for the customer list.

## 10. Frontend Contract

### Routes

| Route | Access | Screen |
| --- | --- | --- |
| `/login` | Public | Credentials and four one-tap demo account buttons |
| `/` | Customer | Map discovery and fallback list |
| `/karaoke/:id` | Customer | Venue detail, coin rate, rooms, availability, reservation flow |
| `/my` | Customer | Upcoming, past, and cancelled personal reservations |
| `/battle` | Customer | Active reservation selection, candidates, incoming and outgoing challenges |
| `/battle/:id` | Customer participant | Scoreboard, score submission, winner or tie state |
| `/owner` | Owner | Dashboard |

Unknown routes redirect to the authenticated role's landing route or `/login`.

### Visual system

- Mobile first, width `100%`, centered `max-width: 420px` on larger screens.
- Primary `#FEE500`, text `#191600`.
- Pretendard with a system sans-serif fallback.
- Radius tokens `12px` and `16px`.
- Card lists, bottom sheets, top bar, and bottom customer tab bar.
- Shared components: `Button`, `Card`, `BottomSheet`, `Badge`, `EmptyState`, `Skeleton`, `StatCard`, and a CSS div-height `BarChart`.
- Do not add a chart library or permanent component-gallery route.

### API and authentication

- `frontend/src/lib/api.ts` is the only HTTP entry point and uses relative `/api` URLs.
- Attach the session token automatically.
- On `401`, clear `sessionStorage` and route to `/login`.
- Persist `{token,user}` in `sessionStorage`.
- Customer and owner route guards use the stored user role.

### Kakao map

- Load the JavaScript SDK with `autoload=false`.
- Initialize only inside `kakao.maps.load()`.
- Center on `35.5384,129.3114` when browser geolocation is absent or denied.
- Request venue data with the selected center coordinates so the API returns `distance_km`.
- Show one marker per venue and a custom overlay containing `1,000원에 N곡`.
- Marker selection opens a bottom sheet with name, distance, rate, and currently available rooms.
- A blank key, SDK error, or load timeout renders the same venues as navigable cards.
- Do not call Kakao Local search.

### Reservation flow

- Show room rows and hourly columns for the selected date.
- Booked cells are disabled and grey; the selected one-to-three-hour contiguous range is yellow.
- Party size cannot exceed room capacity.
- Confirmation sends only the frozen reservation request fields.
- Success refreshes availability and personal reservations immediately.
- `slot_unavailable` shows `이미 예약된 시간입니다`.
- Cancellation requires confirmation and refreshes affected data.

### Battle flow

- Poll `/api/battles/me` every three seconds in the lobby.
- Select one owned, active reservation before requesting candidates.
- Challenge creation displays an outgoing pending state.
- Incoming pending battles render an accept card.
- Navigate both participants to `/battle/:id` after acceptance.
- Poll `/api/battles/{id}` every three seconds on the scoreboard.
- Label entry `노래방 기기 점수를 입력하세요`.
- Clear every interval on unmount and when the battle finishes.
- Show winner, loser, or tie state from the server response.

### Owner dashboard

- KPI cards: today's reservations, occupancy rate, seven-day average score, seven-day total plays.
- Top ten song ranking with number, title, artist, play count, and average score.
- Estimated revenue bars use all 24 response rows and make the seeded evening peak visible.
- Today's timeline groups bookings by room.
- Label revenue as estimated coin revenue, not actual settled revenue.

## 11. Parallel Execution

```mermaid
graph TD
  W0[Wave 0: contracts and infrastructure] --> A[Agent A: database and seed]
  W0 --> B[Agent B: backend against frozen schema]
  W0 --> C[Agent C: frontend core and map]
  A --> I[Backend database integration]
  B --> I
  I --> D[Agent D: feature screens]
  C --> D
  D --> Z[Wave 3: clean rebuild and rehearsal]
```

Agents A, B, and C start after Wave 0. B writes against this schema while A writes DDL and seed data; B's database integration checks wait for A.

### File ownership

| Owner | Owns | Must not modify |
| --- | --- | --- |
| Lead | Root files, `docs/**`, `cloudflared/**`, `backend/Dockerfile`, `frontend/Dockerfile` | Feature code after Wave 0 |
| Agent A | `db/**` | Backend and frontend |
| Agent B | `backend/**` except `backend/Dockerfile` | `db/**`, frontend |
| Agent C | `frontend/**` except `frontend/Dockerfile` and Agent D page directories | Backend, Agent D pages |
| Agent D | `frontend/src/pages/KaraokeDetail/**`, `frontend/src/pages/MyReservations/**`, `frontend/src/pages/Battle/**`, `frontend/src/pages/Owner/**` | Shared components, stores, API client |

Lead creates the initial frontend infrastructure in Wave 0; ownership of frontend configuration transfers to Agent C when Wave 0 ends. Agent D requests shared changes and Agent C applies them.

### Wave 0: Lead

1. Scaffold `db/`, `backend/app/`, `frontend/src/`, `cloudflared/`, and `docs/`.
2. Add `.env.example`, `.gitignore`, Dockerfiles, and Compose services.
3. Add the backend application shell and database-aware `/api/health`.
4. Add the Vite shell, proxy, conditional `allowedHosts`, and disabled HMR.
5. Verify local proxy health before parallel feature work starts.

### Wave 1A: Agent A

1. Implement all seven tables, checks, foreign keys, indexes, and the exclusion constraint.
2. Verify and record ten Kakao Map venue snapshot sources.
3. Seed venues, four users, and four-to-six rooms per venue.
4. Seed 60 songs, historical reservations, and seven days of skewed play logs.
5. Seed today's dynamic reservations, including the two-customer active battle fixture.
6. Verify table counts, foreign keys, current-date data, evening peak, and song concentration.

### Wave 1B: Agent B

1. Implement psycopg pooling, configuration, parameterized raw SQL, and request-scoped cursors.
2. Implement in-memory UUID authentication and role dependencies.
3. Implement venue list, distance, detail, and availability endpoints.
4. Implement reservation creation, list, cancellation, and `23P01` translation.
5. Implement battle candidates, inbox, creation, acceptance, scoring transaction, and polling target.
6. Implement all owner metrics in one dashboard response.
7. Add focused API tests for authentication, overlap/cancel/rebook, battle completion, and owner authorization.

### Wave 1C: Agent C

1. Implement routing, mobile shell, tokens, shared components, and route guards.
2. Implement API client, `sessionStorage` auth store, login, and demo account buttons.
3. Implement Kakao SDK loading, map lifecycle, markers, overlays, and selected-venue bottom sheet.
4. Add the ten generic local venue thumbnails referenced by the seed data.
5. Implement SDK failure handling and the fallback venue list.
6. Verify all routes render and the frontend build or typecheck succeeds.

### Wave 2: Agent D

1. Implement venue detail, rate display, date selection, and availability grid.
2. Implement one-to-three-hour selection, confirmation, conflict toast, and immediate refresh.
3. Implement personal reservation grouping and cancellation.
4. Implement battle lobby, three-second inbox polling, candidate challenge, and acceptance.
5. Implement battle scoreboard, score submission, polling cleanup, and result banner.
6. Implement owner KPI cards, top songs, estimated revenue bars, and timeline.

### Wave 3: Lead

1. Run a clean volume rebuild and all automated checks.
2. Exercise login, map fallback, booking, overlap, cancellation, battle, and owner dashboard paths.
3. Write the concise README run instructions, demo disclaimer, accounts, and presentation order.
4. Rehearse two-tab battle using separately logged-in tabs.
5. Treat tunnel and external Kakao-domain verification as blocked until external prerequisites exist.

## 12. Verification

### Automated

```bash
docker compose config
docker compose down -v
docker compose up --build -d
curl http://localhost:5173/api/health
docker compose exec backend pytest -q
docker compose exec frontend npm run build
```

The focused backend suite must prove:

- Valid and invalid login behavior.
- Protected endpoint `401` and owner role `403`.
- Overlap rejection for identical and different start hours.
- Cancellation followed by successful rebooking.
- Battle participant authorization and winner or tie resolution.
- Score submission creates exactly one play log.
- Owner metrics are scoped to the owner's venue.

### Database checks

- Seven tables exist after fresh initialization.
- Ten venues, four users, 40-60 rooms, and 60 songs exist.
- Every venue has both a valid room set and `songs_per_1000 IN (2,3)`.
- Today's reservations exist in Asia/Seoul.
- Two customer reservations are active now in different rooms of the owner's venue.
- The owner's seven-day activity peaks during 20:00-23:00.
- The owner's top five songs account for approximately 30% of plays.

### Manual

1. Log in as `customer1` and book a multi-hour range.
2. Confirm every covered availability cell becomes booked.
3. Attempt an overlapping booking and confirm the Korean conflict message.
4. Cancel before start and confirm the range becomes available.
5. Open two independently authenticated tabs for `customer1` and `customer2`.
6. Create and accept a challenge, submit both scores, and confirm the result appears within three seconds.
7. Log in as `owner1` and compare dashboard values with API output.
8. Blank `VITE_KAKAO_JS_KEY`, restart frontend, and complete discovery-to-booking through the fallback list.

### External, deferred

These checks are not part of local completion until the project receives an owned domain and tunnel credentials:

- Named Cloudflare tunnel reaches `frontend:5173`.
- `TUNNEL_HOST` is accepted by Vite.
- The HTTPS domain is registered in the Kakao developer console.
- Kakao map loads from an external device through that domain.

## 13. Risks

| Risk | Mitigation |
| --- | --- |
| Real venue identity paired with simulated operational data | Persistent demo disclaimer; source manifest; never claim real booking transmission |
| Venue snapshot becomes stale | Record source URL and verification date; no runtime freshness claim |
| No owned tunnel domain or token | Default to local Compose; keep tunnel behind optional profile |
| Kakao host allowlist mismatch | Configure exact `TUNNEL_HOST`; avoid quick tunnels and `allowedHosts: true` |
| In-memory tokens disappear on restart | One backend worker; log in again after restart; do not restart during demo |
| Seeded current-session data becomes stale after the day or hour changes | Clean volume rebuild immediately before rehearsal and presentation |
| Two tabs share an account | Use `sessionStorage`; log into each tab independently |
| Concurrent overlapping bookings pass an API precheck | Database exclusion constraint is authoritative |
| Polling interval leaks | Clear intervals on unmount and terminal battle state |
| External thumbnail failure | Use local generic assets only |

## 14. AI Assistant Contract Extension

This section documents the Gemini-powered conversational assistant as an approved API extension. The assistant enables customers to discover venues, check availability, and manage reservations through natural language.

### Architecture

```mermaid
graph LR
  B[Browser] -->|POST /api/assistant/*| BE[backend<br/>FastAPI]
  BE -->|google-genai SDK| G[Gemini API<br/>gemini-3.5-flash-lite]
  BE --> DB[(PostgreSQL)]
```

The Gemini API key lives exclusively in the backend process environment (`GEMINI_API_KEY`). It is never exposed to the browser. No `VITE_GEMINI*` variable exists.

### Frozen Decisions

<decision id="assistant-confirmation">
Read-only assistant tools (venue search, availability lookup) execute immediately within the model's tool-call loop. State-changing actions (create reservation, cancel reservation) are only ever PROPOSED by the model and require an explicit second user confirmation through endpoint 17.
</decision>

<decision id="assistant-user-identity">
`user_id` is always derived from the bearer token, never from model output. Any model-supplied `user_id` or ownership fields are silently ignored.
</decision>

<decision id="assistant-key-isolation">
The Gemini API key lives only in the backend process environment and is never exposed to the browser bundle. No `VITE_`-prefixed Gemini variable is permitted.
</decision>

<decision id="assistant-safety">
Tool-call loops are capped at a maximum iteration count. Model output is treated as untrusted input: tool names are whitelisted, arguments are type-coerced and validated against the same rules as the public API, and arbitrary keys are rejected.
</decision>

### 16. `POST /api/assistant/chat`

Customer-only endpoint. Requires `Authorization: Bearer <token>` with `role=customer`.

**Request:**

```json
{
  "message": "string",
  "history": [
    {"role": "user", "content": "string"},
    {"role": "assistant", "content": "string"}
  ]
}
```

`message` is the current user input. `history` is an ordered list of prior conversation turns (may be empty).

**Response `200 OK`:**

```json
{
  "reply": "string",
  "tool_calls": [
    {"name": "search_karaokes", "args": {}, "summary": "string"}
  ],
  "venues": [],
  "reservations": [],
  "pending_action": {
    "action": "create_reservation",
    "args": {},
    "summary": "string"
  }
}
```

Field semantics:

- `reply`: The assistant's natural-language response to the user.
- `tool_calls`: A list of tools the model invoked during this turn (informational for the frontend). Each entry has the tool `name`, the `args` passed, and a human-readable `summary`.
- `venues`: Venue objects matching the endpoint 3 list item shape. Populated when the assistant searched for venues.
- `reservations`: Reservation objects (same shape as endpoint 7). Populated when the assistant looked up the user's reservations.
- `pending_action`: `null` unless the model proposed a state-changing action. When non-null, contains `action` (one of `"create_reservation"` or `"cancel_reservation"`), `args` (the arguments the action would use), and `summary` (a human-readable description for the confirmation UI).

**Response `401`:** Missing or invalid bearer token.

**Response `403`:** `{"detail":"customer_required"}` — only customers may use the assistant.

**Response `503`:** `{"detail":"assistant_unavailable"}` — returned when `GEMINI_API_KEY` is unset/empty or the upstream Gemini call fails. The demo degrades gracefully; the frontend should show a fallback message.

### 17. `POST /api/assistant/confirm`

Customer-only endpoint. Executes a previously proposed `pending_action` after explicit user confirmation.

**Request:**

```json
{
  "action": "create_reservation",
  "args": {
    "room_id": 1,
    "res_date": "2026-08-21",
    "start_hour": 20,
    "end_hour": 22,
    "party_size": 2
  }
}
```

`action` must be one of `"create_reservation"` or `"cancel_reservation"`. `args` contains the same fields as the corresponding direct endpoint (endpoint 6 for creation, endpoint 8 for cancellation).

For `cancel_reservation`, `args` contains `{"reservation_id": <int>}`.

**Response `200 OK`:**

```json
{
  "reply": "string",
  "reservation": {
    "id": 1,
    "res_date": "2026-08-21",
    "start_hour": 20,
    "end_hour": 22,
    "party_size": 2,
    "status": "booked",
    "room": {"id": 1, "name": "1번방", "room_type": "small", "capacity": 2},
    "karaoke": {"id": 1, "name": "Venue name", "address": "Venue address"}
  }
}
```

`reply` is a confirmation message. `reservation` is the created or cancelled Reservation object, or `null` if the action failed validation.

**Error responses** reuse the exact validation logic and error codes of the underlying endpoints:

- `409` with `{"detail":"slot_unavailable"}` — overlap on creation (same as endpoint 6).
- `409` with `{"detail":"reservation_already_started"}` — cancellation of a started/past reservation (same as endpoint 8).
- `409` with `{"detail":"reservation_already_cancelled"}` — double cancellation (same as endpoint 8).
- `403` with `{"detail":"reservation_forbidden"}` — cancelling another user's reservation (same as endpoint 8).
- `401` — missing or invalid bearer token.
- `403` with `{"detail":"customer_required"}` — non-customer role.
- `503` with `{"detail":"assistant_unavailable"}` — upstream failure during reply generation.
