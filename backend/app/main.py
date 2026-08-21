from contextlib import asynccontextmanager

import psycopg
from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from app.auth import create_token
from app.config import DATABASE_URL
from app.database import get_conn, open_pool, close_pool
from app.routers import karaokes, reservations, battles, owner, assistant


@asynccontextmanager
async def lifespan(app: FastAPI):
    open_pool()
    yield
    close_pool()


app = FastAPI(lifespan=lifespan)

# Register routers
app.include_router(karaokes.router)
app.include_router(reservations.router)
app.include_router(battles.router)
app.include_router(owner.router)
app.include_router(assistant.router)


@app.get("/api/health")
def health():
    try:
        with psycopg.connect(DATABASE_URL) as conn:
            conn.execute("SELECT 1")
        return {"status": "ok", "database": True}
    except Exception:
        return JSONResponse(status_code=503, content={"status": "error", "database": False})


class LoginRequest(BaseModel):
    username: str
    password: str


@app.post("/api/auth/login")
def login(body: LoginRequest):
    try:
        with psycopg.connect(DATABASE_URL) as conn:
            row = conn.execute(
                "SELECT id, username, password, nickname, role, karaoke_id FROM users WHERE username = %s",
                (body.username,),
            ).fetchone()
    except Exception:
        raise HTTPException(status_code=401, detail="invalid_credentials")

    if not row:
        raise HTTPException(status_code=401, detail="invalid_credentials")

    user_id, username, password, nickname, role, karaoke_id = row

    if password != body.password:
        raise HTTPException(status_code=401, detail="invalid_credentials")

    user = {
        "id": user_id,
        "username": username,
        "nickname": nickname,
        "role": role,
        "karaoke_id": karaoke_id,
    }

    token = create_token(user)
    return {"token": token, "user": user}
