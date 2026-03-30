"""Gamification router: streaks, XP, levels, achievements."""

from datetime import date, datetime, timedelta, timezone
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from ..database.supabase_client import get_supabase, get_current_user

router = APIRouter(prefix="/gamification", tags=["gamification"])

# ── XP values ─────────────────────────────────────────────────────────────────

XP_VALUES = {
    "log_meal": 10,
    "log_water": 2,
    "hit_calorie_target": 25,
    "hit_protein_target": 15,
    "log_exercise": 15,
    "body_scan": 50,
    "ai_scan": 5,
    "recipe_created": 20,
}

# Level thresholds: level N requires levels[N-1] total XP
LEVELS = [0, 50, 150, 300, 500, 800, 1200, 1800, 2500, 3500, 5000, 7000, 10000]


def _level_from_xp(total_xp: int) -> tuple[int, int, int]:
    """Returns (level, xp_in_level, xp_for_next_level)."""
    level = 1
    for i, threshold in enumerate(LEVELS):
        if total_xp >= threshold:
            level = i + 1
        else:
            break
    current_threshold = LEVELS[min(level - 1, len(LEVELS) - 1)]
    next_threshold = LEVELS[min(level, len(LEVELS) - 1)]
    return level, total_xp - current_threshold, next_threshold - current_threshold


# ── Models ────────────────────────────────────────────────────────────────────

class GamificationStats(BaseModel):
    current_streak: int = 0
    longest_streak: int = 0
    total_xp: int = 0
    level: int = 1
    xp_in_level: int = 0
    xp_for_next_level: int = 50
    unlocked_achievements: list[dict] = []
    all_achievements: list[dict] = []


class XPEvent(BaseModel):
    action: str
    context: Optional[dict] = None


class AchievementUnlock(BaseModel):
    achievement_id: str
    name: str
    description: str
    icon: str
    xp_reward: int


# ── Endpoints ─────────────────────────────────────────────────────────────────

@router.get("/stats", response_model=GamificationStats)
async def get_stats(
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Get full gamification stats for the current user."""
    user_id = user.id

    # Streak
    streak_resp = supabase.table("streaks").select("*").eq("user_id", user_id).maybe_single().execute()
    streak = streak_resp.data or {"current_streak": 0, "longest_streak": 0}

    # Total XP
    xp_resp = supabase.rpc("sum_xp", {"uid": user_id}).execute()
    total_xp = xp_resp.data or 0
    if isinstance(total_xp, list) and total_xp:
        total_xp = total_xp[0].get("total", 0) or 0

    level, xp_in, xp_for = _level_from_xp(int(total_xp))

    # Achievements
    all_resp = supabase.table("achievements").select("*").order("category").execute()
    unlocked_resp = (
        supabase.table("user_achievements")
        .select("achievement_id, unlocked_at")
        .eq("user_id", user_id)
        .execute()
    )
    unlocked_ids = {a["achievement_id"] for a in (unlocked_resp.data or [])}

    all_achievements = []
    unlocked_achievements = []
    for a in (all_resp.data or []):
        entry = {**a, "unlocked": a["id"] in unlocked_ids}
        all_achievements.append(entry)
        if entry["unlocked"]:
            unlocked_achievements.append(entry)

    return GamificationStats(
        current_streak=streak.get("current_streak", 0),
        longest_streak=streak.get("longest_streak", 0),
        total_xp=int(total_xp),
        level=level,
        xp_in_level=xp_in,
        xp_for_next_level=xp_for,
        unlocked_achievements=unlocked_achievements,
        all_achievements=all_achievements,
    )


@router.post("/xp")
async def award_xp(
    event: XPEvent,
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Award XP for an action and update streak if applicable."""
    user_id = user.id
    xp = XP_VALUES.get(event.action, 0)
    if xp == 0:
        raise HTTPException(400, f"Unknown action: {event.action}")

    # Insert XP log
    supabase.table("xp_logs").insert({
        "user_id": user_id,
        "action": event.action,
        "xp_amount": xp,
    }).execute()

    # Update streak if meal-related
    if event.action in ("log_meal", "log_water"):
        _update_streak(supabase, user_id)

    return {"xp_awarded": xp, "action": event.action}


@router.post("/check-achievements", response_model=list[AchievementUnlock])
async def check_achievements(
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Check and unlock any new achievements for the user."""
    user_id = user.id
    newly_unlocked: list[AchievementUnlock] = []

    # Get current stats
    all_resp = supabase.table("achievements").select("*").execute()
    unlocked_resp = (
        supabase.table("user_achievements")
        .select("achievement_id")
        .eq("user_id", user_id)
        .execute()
    )
    already_unlocked = {a["achievement_id"] for a in (unlocked_resp.data or [])}

    # Count various metrics
    meal_count = _count_rows(supabase, "meal_logs", user_id)
    streak = _get_streak(supabase, user_id)
    scan_count = _count_rows(supabase, "meal_logs", user_id, extra_filter=("source", "ai_scan"))
    exercise_count = _count_rows(supabase, "exercise_logs", user_id)

    metrics = {
        "meals_logged": meal_count,
        "streak_days": streak,
        "scans_done": scan_count,
        "exercise_logged": exercise_count,
    }

    for a in (all_resp.data or []):
        if a["id"] in already_unlocked:
            continue
        condition = a["condition_type"]
        required = a["condition_value"]
        current = metrics.get(condition, 0)

        if current >= required:
            # Unlock!
            supabase.table("user_achievements").insert({
                "user_id": user_id,
                "achievement_id": a["id"],
            }).execute()
            # Award bonus XP
            supabase.table("xp_logs").insert({
                "user_id": user_id,
                "action": f"achievement_{a['id']}",
                "xp_amount": a["xp_reward"],
            }).execute()

            newly_unlocked.append(AchievementUnlock(
                achievement_id=a["id"],
                name=a["name"],
                description=a["description"],
                icon=a["icon"],
                xp_reward=a["xp_reward"],
            ))

    return newly_unlocked


# ── Helpers ───────────────────────────────────────────────────────────────────

def _update_streak(supabase, user_id: str):
    """Update the user's streak based on today's date."""
    today = date.today()
    resp = supabase.table("streaks").select("*").eq("user_id", user_id).maybe_single().execute()

    if not resp.data:
        supabase.table("streaks").insert({
            "user_id": user_id,
            "current_streak": 1,
            "longest_streak": 1,
            "last_logged_date": today.isoformat(),
        }).execute()
        return

    last_date_str = resp.data.get("last_logged_date")
    current = resp.data.get("current_streak", 0)
    longest = resp.data.get("longest_streak", 0)

    if last_date_str:
        last_date = date.fromisoformat(last_date_str)
        diff = (today - last_date).days

        if diff == 0:
            return  # Already logged today
        elif diff == 1:
            current += 1
        else:
            current = 1  # Streak broken
    else:
        current = 1

    longest = max(longest, current)

    supabase.table("streaks").update({
        "current_streak": current,
        "longest_streak": longest,
        "last_logged_date": today.isoformat(),
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }).eq("user_id", user_id).execute()


def _get_streak(supabase, user_id: str) -> int:
    resp = supabase.table("streaks").select("current_streak").eq("user_id", user_id).maybe_single().execute()
    return (resp.data or {}).get("current_streak", 0)


def _count_rows(supabase, table: str, user_id: str, extra_filter=None) -> int:
    query = supabase.table(table).select("id", count="exact").eq("user_id", user_id)
    if extra_filter:
        query = query.eq(extra_filter[0], extra_filter[1])
    resp = query.execute()
    return resp.count or 0
