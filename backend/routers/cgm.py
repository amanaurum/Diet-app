"""
/cgm — Continuous Glucose Monitor data ingestion, retrieval, and analysis.

POST   /cgm/readings           — log a manual glucose reading
GET    /cgm/readings           — list readings for a date range (default last 7 days)
GET    /cgm/readings/today     — today's readings
GET    /cgm/analysis           — meal-glucose correlation analysis (last 24 h)
POST   /cgm/sync/dexcom        — [stub] trigger Dexcom Share sync
POST   /cgm/sync/libre         — [stub] trigger Abbott LibreLink sync
"""

from __future__ import annotations

from datetime import date, datetime, time, timedelta, timezone
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase
from services import cgm_service

router = APIRouter()


# ── Pydantic schemas ───────────────────────────────────────────────────────────

class GlucoseReadingCreate(BaseModel):
    glucose_mg_dl: float = Field(..., gt=0, lt=1000, description="Glucose value in mg/dL.")
    measured_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc),
        description="UTC timestamp of the reading. Defaults to now.",
    )
    source: str = Field(
        default="manual",
        description="Data source: 'manual', 'dexcom', 'libre', etc.",
    )


class GlucoseReadingResponse(BaseModel):
    id: str
    user_id: str
    glucose_mg_dl: float
    measured_at: datetime
    source: str
    created_at: datetime


class GlucoseSpikeResponse(BaseModel):
    time: str
    glucose_value: float
    likely_trigger_food: str


class GlucoseAnalysisResponse(BaseModel):
    glucose_avg: float
    time_in_range_pct: float
    spikes: list[GlucoseSpikeResponse]
    recommendations: list[str]
    risk_level: Literal["low", "moderate", "high"]


class SyncNotImplementedResponse(BaseModel):
    message: str
    status_code: int = 501


# ── Helpers ────────────────────────────────────────────────────────────────────

def _start_of_today_utc() -> datetime:
    """Return midnight UTC for today."""
    return datetime.combine(date.today(), time.min, tzinfo=timezone.utc)


# ── Endpoints ──────────────────────────────────────────────────────────────────

@router.post(
    "/readings",
    status_code=status.HTTP_201_CREATED,
    response_model=GlucoseReadingResponse,
    summary="Log a glucose reading",
)
async def log_reading(
    body: GlucoseReadingCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Log a single glucose reading for the authenticated user.

    The `source` field distinguishes manually entered values from device syncs
    ('manual', 'dexcom', 'libre'). Defaults to 'manual'.
    """
    data = {
        "user_id": str(user_id),
        "glucose_mg_dl": body.glucose_mg_dl,
        "measured_at": body.measured_at.isoformat(),
        "source": body.source,
    }

    result = db.table("cgm_readings").insert(data).execute()
    if not result.data:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to save glucose reading.",
        )

    return result.data[0]


@router.get(
    "/readings",
    response_model=list[GlucoseReadingResponse],
    summary="Get glucose readings for a date range",
)
async def get_readings(
    days: int = Query(default=7, ge=1, le=90, description="Number of days to look back."),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Return glucose readings for the last `days` days, oldest first.
    Defaults to the last 7 days (max 90).
    """
    since = (datetime.now(timezone.utc) - timedelta(days=days)).isoformat()

    result = (
        db.table("cgm_readings")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("measured_at", since)
        .order("measured_at", desc=False)
        .execute()
    )

    return result.data or []


@router.get(
    "/readings/today",
    response_model=list[GlucoseReadingResponse],
    summary="Get today's glucose readings",
)
async def get_readings_today(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Return all glucose readings logged since midnight UTC today, oldest first.
    Useful for a real-time daily graph on the home screen.
    """
    since = _start_of_today_utc().isoformat()

    result = (
        db.table("cgm_readings")
        .select("*")
        .eq("user_id", str(user_id))
        .gte("measured_at", since)
        .order("measured_at", desc=False)
        .execute()
    )

    return result.data or []


@router.get(
    "/analysis",
    response_model=GlucoseAnalysisResponse,
    summary="Meal-glucose correlation analysis (last 24 h)",
)
async def get_analysis(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """
    Run Claude claude-sonnet-4-6 analysis over the last 24 h of glucose readings and meal logs.

    Returns:
    - **glucose_avg**: Mean glucose in mg/dL.
    - **time_in_range_pct**: Percentage of readings within 70–180 mg/dL.
    - **spikes**: Each glucose peak above 160 mg/dL with a likely food trigger.
    - **recommendations**: Actionable dietary advice tailored to the user's patterns.
    - **risk_level**: `low` / `moderate` / `high` based on time-in-range.

    Requires at least one CGM reading in the last 24 hours. Returns HTTP 422 if
    no readings are found.
    """
    try:
        analysis = await cgm_service.analyze_glucose_meal_correlation(user_id, db)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=str(exc),
        ) from exc

    return analysis


@router.post(
    "/sync/dexcom",
    status_code=status.HTTP_501_NOT_IMPLEMENTED,
    response_model=SyncNotImplementedResponse,
    summary="[Stub] Sync readings from Dexcom Share",
)
async def sync_dexcom(
    user_id: UUID = Depends(get_current_user),  # noqa: ARG001 — auth still required
):
    """
    Trigger a pull of recent readings from the Dexcom Share API.

    **Not yet implemented.** This endpoint will accept Dexcom Share credentials
    (stored securely as user secrets), call the Dexcom Share API, and upsert
    readings into `cgm_readings` with `source = 'dexcom'`.

    See `services/cgm_service.py :: fetch_dexcom_readings` for the integration stub.
    """
    return SyncNotImplementedResponse(
        message=(
            "Dexcom Share sync is not yet available. "
            "Please log readings manually via POST /cgm/readings. "
            "Dexcom integration is planned for a future release."
        )
    )


@router.post(
    "/sync/libre",
    status_code=status.HTTP_501_NOT_IMPLEMENTED,
    response_model=SyncNotImplementedResponse,
    summary="[Stub] Sync readings from Abbott FreeStyle LibreLink",
)
async def sync_libre(
    user_id: UUID = Depends(get_current_user),  # noqa: ARG001 — auth still required
):
    """
    Trigger a pull of recent readings from the Abbott LibreLink Up cloud API.

    **Not yet implemented.** This endpoint will accept LibreLink credentials
    (stored securely as user secrets), call the LibreLink API, and upsert
    readings into `cgm_readings` with `source = 'libre'`.

    See `services/cgm_service.py :: fetch_libre_readings` for the integration stub.
    """
    return SyncNotImplementedResponse(
        message=(
            "Abbott LibreLink sync is not yet available. "
            "Please log readings manually via POST /cgm/readings. "
            "LibreLink integration is planned for a future release."
        )
    )
