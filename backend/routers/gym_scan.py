"""
/gym-scan — Gym machine identifier and workout logger

POST /gym-scan/identify           — Identify a gym machine and get personalised exercises
POST /gym-scan/log-workout        — Log a completed machine workout session
GET  /gym-scan/workouts           — List workout history (default: last 7 days)
GET  /gym-scan/workouts/today     — Today's workout log
"""

from __future__ import annotations

import base64
from datetime import date, datetime, timedelta, timezone
from typing import Any
from uuid import UUID

from fastapi import APIRouter, Depends, File, Form, HTTPException, Query, UploadFile, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services.gym_machine_analyzer import identify_machine

router = APIRouter()

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp", "image/heic"}
_MAX_IMAGE_BYTES = 10 * 1024 * 1024  # 10 MB


# ── Request / response models ─────────────────────────────────────────────────

class ExerciseLogItem(BaseModel):
    name: str = Field(..., description="Exercise name, e.g. 'Lat Pulldown'")
    sets: int = Field(..., ge=1, description="Number of sets completed")
    reps: int = Field(..., ge=1, description="Reps per set")
    weight_kg: float | None = Field(default=None, ge=0, description="Weight used in kg (0 for bodyweight)")


class WorkoutLogRequest(BaseModel):
    machine_name: str = Field(..., description="Name of the machine used")
    exercises: list[ExerciseLogItem] = Field(..., min_length=1)
    notes: str | None = Field(default=None, description="Optional session notes")
    logged_at: datetime | None = Field(default=None, description="Override timestamp (UTC ISO-8601)")


# ── Helpers ───────────────────────────────────────────────────────────────────

def _fetch_latest_body_scan_result(db: Client, user_id: str) -> dict:
    """
    Return the result dict from the user's most recent body scan, or empty dict
    if no scan exists. Used to personalise machine exercise recommendations.
    """
    resp = (
        db.table("body_scans")
        .select("result")
        .eq("user_id", user_id)
        .order("scanned_at", desc=True)
        .limit(1)
        .execute()
    )
    if resp.data:
        return resp.data[0].get("result") or {}
    return {}


def _build_user_context(profile: dict, body_scan: dict) -> dict:
    """
    Merge user profile and latest body scan into the user_context dict
    expected by identify_machine().
    """
    return {
        "body_type": body_scan.get("body_type", "unknown"),
        "problem_areas": body_scan.get("problem_areas", []),
        "goal": profile.get("goal", "general fitness"),
        "health_conditions": profile.get("medical_conditions", []),
        "weight_kg": profile.get("current_weight_kg"),
    }


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/identify", status_code=status.HTTP_200_OK)
async def identify_gym_machine(
    file: UploadFile = File(..., description="Photo of the gym machine"),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Upload a photo of a gym machine to receive:
    - Machine identification (name, type, brand)
    - Personalised exercise plan targeting your problem areas and goals
    - Muscle group breakdown, difficulty rating, calorie estimate
    - Safety warnings based on your health conditions
    - Post-workout nutrition tip in Indian food context

    User context is automatically populated from the stored profile and the
    most recent body scan result.
    """
    if file.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail=f"Unsupported image type: {file.content_type}",
        )

    image_bytes = await file.read()
    if len(image_bytes) > _MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image must be under 10 MB",
        )

    image_b64 = base64.standard_b64encode(image_bytes).decode()

    user_str = str(user_id)

    # Fetch profile and latest body scan
    profile_resp = (
        db.table("users")
        .select("goal, medical_conditions, current_weight_kg")
        .eq("id", user_str)
        .single()
        .execute()
    )
    profile = profile_resp.data or {}
    body_scan = _fetch_latest_body_scan_result(db, user_str)

    user_context = _build_user_context(profile, body_scan)

    result = await identify_machine(image_b64, user_context)

    return result


@router.post("/log-workout", status_code=status.HTTP_201_CREATED)
async def log_workout(
    body: WorkoutLogRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Log a completed workout session performed on a gym machine.

    Stores machine name, individual exercise details (name, sets, reps, weight),
    and an optional note. Timestamp defaults to now (UTC) if not provided.
    """
    logged_at = body.logged_at or datetime.now(timezone.utc)

    row: dict[str, Any] = {
        "user_id": str(user_id),
        "machine_name": body.machine_name,
        "exercises": [ex.model_dump(exclude_none=True) for ex in body.exercises],
        "notes": body.notes,
        "logged_at": logged_at.isoformat(),
    }

    result = db.table("gym_workouts").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save workout log")

    return result.data[0]


@router.get("/workouts")
async def list_workouts(
    from_date: date | None = Query(default=None, description="Start date (YYYY-MM-DD). Defaults to 7 days ago."),
    to_date: date | None = Query(default=None, description="End date (YYYY-MM-DD). Defaults to today."),
    limit: int = Query(default=50, ge=1, le=200),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Return workout history within a date range.

    Defaults to the last 7 days when no dates are provided.
    Results are ordered by logged_at descending (most recent first).
    """
    today = date.today()
    resolved_to = to_date or today
    resolved_from = from_date or (today - timedelta(days=7))

    if resolved_from > resolved_to:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="from_date must be on or before to_date",
        )

    # Build ISO-8601 datetime boundaries (inclusive day range)
    from_dt = datetime(resolved_from.year, resolved_from.month, resolved_from.day, 0, 0, 0, tzinfo=timezone.utc)
    to_dt = datetime(resolved_to.year, resolved_to.month, resolved_to.day, 23, 59, 59, tzinfo=timezone.utc)

    resp = (
        db.table("gym_workouts")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", from_dt.isoformat())
        .lte("logged_at", to_dt.isoformat())
        .order("logged_at", desc=True)
        .limit(limit)
        .execute()
    )

    return {
        "from_date": resolved_from.isoformat(),
        "to_date": resolved_to.isoformat(),
        "count": len(resp.data or []),
        "workouts": resp.data or [],
    }


@router.get("/workouts/today")
async def get_todays_workouts(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Return all workout logs for today (midnight to 23:59:59 UTC).

    Also returns a summary: total sets across all exercises and
    a deduplicated list of machines used.
    """
    today = date.today()
    day_start = datetime(today.year, today.month, today.day, 0, 0, 0, tzinfo=timezone.utc)
    day_end = datetime(today.year, today.month, today.day, 23, 59, 59, tzinfo=timezone.utc)

    resp = (
        db.table("gym_workouts")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("logged_at", day_start.isoformat())
        .lte("logged_at", day_end.isoformat())
        .order("logged_at", desc=True)
        .execute()
    )

    workouts = resp.data or []

    # Build a quick summary
    machines_used: list[str] = []
    total_sets = 0
    seen_machines: set[str] = set()

    for w in workouts:
        machine = w.get("machine_name", "")
        if machine and machine not in seen_machines:
            machines_used.append(machine)
            seen_machines.add(machine)
        for ex in (w.get("exercises") or []):
            total_sets += ex.get("sets", 0)

    return {
        "date": today.isoformat(),
        "workout_count": len(workouts),
        "machines_used": machines_used,
        "total_sets": total_sets,
        "workouts": workouts,
    }
