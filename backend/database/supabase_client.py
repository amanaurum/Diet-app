"""
Supabase client + FastAPI dependency injection.

Two clients are created:
  - `supabase_client`  — uses the anon key; respects Row Level Security.
    Used for user-scoped operations when we pass the user's JWT.
  - `supabase_admin`   — uses the service_role key; bypasses RLS.
    Used only for admin operations (food item writes, plan generation).

FastAPI dependencies:
  - `get_supabase()` → anon client (no auth context)
  - `get_current_user(token)` → validates Supabase JWT, returns user_id (UUID)
"""

from __future__ import annotations

import os
from uuid import UUID

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from supabase import Client, create_client

# ── Client singletons ─────────────────────────────────────────────────────────

_SUPABASE_URL: str = os.environ["SUPABASE_URL"]
_SUPABASE_ANON_KEY: str = os.environ["SUPABASE_ANON_KEY"]
_SUPABASE_SERVICE_KEY: str = os.environ["SUPABASE_SERVICE_ROLE_KEY"]

supabase_client: Client = create_client(_SUPABASE_URL, _SUPABASE_ANON_KEY)
supabase_admin: Client = create_client(_SUPABASE_URL, _SUPABASE_SERVICE_KEY)


# ── FastAPI dependencies ──────────────────────────────────────────────────────

_bearer = HTTPBearer()


def get_supabase() -> Client:
    """Inject the anon Supabase client."""
    return supabase_client


def get_admin_supabase() -> Client:
    """Inject the service-role Supabase client (bypasses RLS)."""
    return supabase_admin


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(_bearer),
    client: Client = Depends(get_supabase),
) -> UUID:
    """
    Validate the Bearer JWT issued by Supabase Auth.
    Returns the authenticated user's UUID.
    Raises 401 if the token is invalid or expired.
    """
    token = credentials.credentials
    try:
        response = client.auth.get_user(token)
        if response.user is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid or expired token",
            )
        return UUID(response.user.id)
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Could not validate credentials",
        ) from exc
