"""
/nudges — Smart, fun nutrition nudge content endpoint.
Flutter app calls this to get notification content before scheduling local notifications.
"""
from __future__ import annotations

from uuid import UUID

from fastapi import APIRouter, Depends
from pydantic import BaseModel

from database.supabase_client import get_current_user, get_supabase
from services.nudge_service import (
    generate_personalized_nudge,
    get_upcoming_festival,
)

router = APIRouter()


class NudgeRequest(BaseModel):
    nudge_type: str   # water | morning | evening | protein | festival | meal | streak | exercise
    calories_today: int = 0
    calories_goal: int = 1800
    protein_today: float = 0
    protein_goal: float = 60
    water_glasses: int = 0
    water_goal: int = 8
    streak_days: int = 0


class NudgeResponse(BaseModel):
    title: str
    body: str
    cta: str
    festival_upcoming: dict | None = None


@router.post("", response_model=NudgeResponse)
async def get_nudge(
    req: NudgeRequest,
    user_id: UUID = Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Generate a personalized, fun nudge notification for the user."""

    # Get user profile for name + personalization
    profile = None
    try:
        res = supabase.from_("users").select("first_name").eq("id", str(user_id)).single().execute()
        profile = res.data
    except Exception:
        pass

    festival = get_upcoming_festival(within_days=7)

    user_context = {
        "name": profile.get("first_name", "friend") if profile else "friend",
        "calories_today": req.calories_today,
        "calories_goal": req.calories_goal,
        "protein_today": req.protein_today,
        "protein_goal": req.protein_goal,
        "water_glasses": req.water_glasses,
        "water_goal": req.water_goal,
        "streak_days": req.streak_days,
        "festival_name": festival["name"] if festival else "",
        "festival_in_days": festival["days_away"] if festival else 0,
    }

    nudge = await generate_personalized_nudge(req.nudge_type, user_context)

    return NudgeResponse(
        title=nudge["title"],
        body=nudge["body"],
        cta=nudge.get("cta", "Open app"),
        festival_upcoming=festival,
    )


@router.get("/festival")
async def get_festival_nudge(user_id: UUID = Depends(get_current_user)):
    """Get the next upcoming festival and a pre-made tip."""
    festival = get_upcoming_festival(within_days=14)
    if not festival:
        return {"festival": None}
    nudge = await generate_personalized_nudge("festival", {
        "festival_name": festival["name"],
        "festival_in_days": festival["days_away"],
    })
    return {"festival": festival, "nudge": nudge}
