import uuid
from typing import Optional

from fastapi import Depends, Header, HTTPException

# In-memory token store: token_str -> user dict
_tokens: dict[str, dict] = {}


def create_token(user: dict) -> str:
    """Create a new token for the given user dict and store it."""
    token = str(uuid.uuid4())
    _tokens[token] = user
    return token


def get_current_user(authorization: Optional[str] = Header(None)) -> dict:
    """Extract and validate bearer token. Returns user dict or raises 401."""
    if not authorization:
        raise HTTPException(status_code=401, detail="invalid_credentials")
    parts = authorization.split(" ", 1)
    if len(parts) != 2 or parts[0].lower() != "bearer":
        raise HTTPException(status_code=401, detail="invalid_credentials")
    token = parts[1]
    user = _tokens.get(token)
    if user is None:
        raise HTTPException(status_code=401, detail="invalid_credentials")
    return user


def require_customer(user: dict = Depends(get_current_user)) -> dict:
    """Ensure authenticated user has customer role."""
    if user["role"] != "customer":
        raise HTTPException(status_code=403, detail="owner_required")
    return user


def require_owner(user: dict = Depends(get_current_user)) -> dict:
    """Ensure authenticated user has owner role."""
    if user["role"] != "owner":
        raise HTTPException(status_code=403, detail="owner_required")
    return user
