"""
/fasting — Intermittent fasting & religious fast tracking.

POST /fasting/start
POST /fasting/end
GET  /fasting/active
GET  /fasting/history
GET  /fasting/upcoming
"""

from __future__ import annotations

from datetime import date, datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from supabase import Client

from database.supabase_client import get_current_user, get_supabase

router = APIRouter()

VALID_FASTING_TYPES = {
    "intermittent_16_8",
    "intermittent_18_6",
    "omad",
    "navratri",
    "ekadashi",
    "ramadan",
    "custom",
}

# ── 2026 Indian Religious Fast Calendar ───────────────────────────────────────
# Navratri (Chaitra): April 2–11, 2026
# Navratri (Sharad): Oct 2–11, 2026
# Ramadan 2026: approx Feb 18 – Mar 20, 2026
# Ekadashi: every ~15 days (listed key dates)

_UPCOMING_FASTS_2026: list[dict] = [
    {
        "name": "Ramadan Start",
        "date": "2026-02-18",
        "type": "ramadan",
        "fasting_foods": [
            "Dates (khajoor)",
            "Fruit salad",
            "Coconut water",
            "Sabudana khichdi",
            "Dry fruits",
        ],
    },
    {
        "name": "Ramadan End (Eid al-Fitr)",
        "date": "2026-03-20",
        "type": "ramadan",
        "fasting_foods": [
            "Dates",
            "Sheer khurma",
            "Biryani",
            "Seviyan",
            "Fruit chaat",
        ],
    },
    {
        "name": "Chaitra Navratri Day 1",
        "date": "2026-04-02",
        "type": "navratri",
        "fasting_foods": [
            "Sabudana khichdi",
            "Kuttu ka atta roti",
            "Singhare ki poori",
            "Sama rice (Barnyard millet)",
            "Sendha namak dishes",
            "Fruits",
            "Milk",
            "Dry fruits",
            "Aloo ki sabzi",
        ],
    },
    {
        "name": "Chaitra Navratri Last Day",
        "date": "2026-04-11",
        "type": "navratri",
        "fasting_foods": [
            "Puri",
            "Halwa",
            "Chana",
            "Kanya puja prasad",
        ],
    },
    {
        "name": "Papamochani Ekadashi",
        "date": "2026-03-27",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
            "Sendha namak",
        ],
    },
    {
        "name": "Kamada Ekadashi",
        "date": "2026-04-11",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
        ],
    },
    {
        "name": "Varuthini Ekadashi",
        "date": "2026-04-26",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
        ],
    },
    {
        "name": "Mohini Ekadashi",
        "date": "2026-05-11",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Apara Ekadashi",
        "date": "2026-05-26",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Nirjala Ekadashi",
        "date": "2026-06-10",
        "type": "ekadashi",
        "fasting_foods": [
            "Water only (nirjala = waterless for strict observers)",
            "Fruits (for less strict observers)",
        ],
    },
    {
        "name": "Yogini Ekadashi",
        "date": "2026-06-24",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Devshayani Ekadashi",
        "date": "2026-07-10",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
        ],
    },
    {
        "name": "Kamika Ekadashi",
        "date": "2026-07-25",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Shravana Putrada Ekadashi",
        "date": "2026-08-08",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Aja Ekadashi",
        "date": "2026-08-24",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Parsva Ekadashi",
        "date": "2026-09-07",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Indira Ekadashi",
        "date": "2026-09-23",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Sharad Navratri Day 1",
        "date": "2026-10-02",
        "type": "navratri",
        "fasting_foods": [
            "Sabudana khichdi",
            "Kuttu ka atta roti",
            "Singhare ki poori",
            "Sama rice",
            "Sendha namak dishes",
            "Fruits",
            "Milk",
            "Dry fruits",
            "Aloo ki sabzi",
        ],
    },
    {
        "name": "Sharad Navratri Last Day (Vijayadashami)",
        "date": "2026-10-11",
        "type": "navratri",
        "fasting_foods": [
            "Puri",
            "Halwa",
            "Chana",
        ],
    },
    {
        "name": "Papankusha Ekadashi",
        "date": "2026-10-07",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
        ],
    },
    {
        "name": "Rama Ekadashi",
        "date": "2026-10-22",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Devutthana Ekadashi",
        "date": "2026-11-06",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
            "Makhana",
        ],
    },
    {
        "name": "Utpanna Ekadashi",
        "date": "2026-11-21",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Mokshada Ekadashi",
        "date": "2026-12-06",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
    {
        "name": "Saphala Ekadashi",
        "date": "2026-12-21",
        "type": "ekadashi",
        "fasting_foods": [
            "Fruits",
            "Sabudana",
            "Milk",
            "Nuts",
        ],
    },
]


# ── Request / Response models ─────────────────────────────────────────────────

class FastingStartRequest(BaseModel):
    fasting_type: str
    start_time: datetime | None = None
    notes: str | None = None


class FastingEndRequest(BaseModel):
    notes: str | None = None


class FastingLogResponse(BaseModel):
    id: str
    user_id: str
    fasting_type: str
    start_time: datetime
    end_time: datetime | None
    duration_hours: float | None
    notes: str | None
    created_at: datetime


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/start", status_code=status.HTTP_201_CREATED)
async def start_fast(
    body: FastingStartRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Start a new fasting session. Raises 409 if an active fast already exists."""
    if body.fasting_type not in VALID_FASTING_TYPES:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"Invalid fasting_type. Must be one of: {sorted(VALID_FASTING_TYPES)}",
        )

    # Check for already-active fast
    active_check = (
        db.table("fasting_logs")
        .select("id")
        .eq("user_id", str(user_id))
        .is_("end_time", "null")
        .execute()
    )
    if active_check.data:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="You already have an active fasting session. End it before starting a new one.",
        )

    row = {
        "user_id": str(user_id),
        "fasting_type": body.fasting_type,
        "start_time": (body.start_time or datetime.now(timezone.utc)).isoformat(),
        "notes": body.notes,
    }
    result = db.table("fasting_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to start fasting session")
    return result.data[0]


@router.post("/end")
async def end_fast(
    body: FastingEndRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """End the currently active fasting session and calculate duration."""
    active_result = (
        db.table("fasting_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .is_("end_time", "null")
        .order("start_time", desc=True)
        .limit(1)
        .execute()
    )
    if not active_result.data:
        raise HTTPException(status_code=404, detail="No active fasting session found")

    active = active_result.data[0]
    end_time = datetime.now(timezone.utc)

    # Calculate duration
    start_time = datetime.fromisoformat(
        active["start_time"].replace("Z", "+00:00")
    )
    duration_hours = round((end_time - start_time).total_seconds() / 3600, 2)

    update_data: dict = {
        "end_time": end_time.isoformat(),
        "duration_hours": duration_hours,
    }
    if body.notes:
        # Append to existing notes if any
        existing_notes = active.get("notes") or ""
        update_data["notes"] = (
            f"{existing_notes}\n{body.notes}".strip() if existing_notes else body.notes
        )

    result = (
        db.table("fasting_logs")
        .update(update_data)
        .eq("id", active["id"])
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to end fasting session")
    return result.data[0]


@router.get("/active")
async def get_active_fast(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return the current active fast, or null if none."""
    result = (
        db.table("fasting_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .is_("end_time", "null")
        .order("start_time", desc=True)
        .limit(1)
        .execute()
    )
    if not result.data:
        return {"active": None}

    fast = result.data[0]
    # Calculate elapsed time
    start_time = datetime.fromisoformat(
        fast["start_time"].replace("Z", "+00:00")
    )
    elapsed_hours = round(
        (datetime.now(timezone.utc) - start_time).total_seconds() / 3600, 2
    )
    return {"active": fast, "elapsed_hours": elapsed_hours}


@router.get("/history")
async def fasting_history(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return all completed fasting sessions (most recent first)."""
    result = (
        db.table("fasting_logs")
        .select("*")
        .eq("user_id", str(user_id))
        .not_.is_("end_time", "null")
        .order("start_time", desc=True)
        .execute()
    )
    return result.data or []


@router.get("/upcoming")
async def upcoming_fasts(
    user_id: UUID = Depends(get_current_user),
):
    """Return upcoming religious and intermittent fasting dates for 2026."""
    today_str = date.today().isoformat()
    upcoming = [f for f in _UPCOMING_FASTS_2026 if f["date"] >= today_str]
    return upcoming
