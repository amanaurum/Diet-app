"""Social router: friends, leaderboard, challenges."""

from datetime import date
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from ..database.supabase_client import get_supabase, get_current_user

router = APIRouter(prefix="/social", tags=["social"])


# ── Models ────────────────────────────────────────────────────────────────────

class FriendRequest(BaseModel):
    user_id: str  # target user to befriend


class ChallengeCreate(BaseModel):
    title: str
    type: str  # calories, steps, streak, protein, water
    target: int
    start_date: date
    end_date: date
    invite_user_ids: list[str] = []


class LeaderboardEntry(BaseModel):
    user_id: str
    display_name: str
    value: int
    rank: int


# ── Friends ───────────────────────────────────────────────────────────────────

@router.get("/friends")
async def get_friends(
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Get accepted friends list."""
    user_id = user.id
    resp = supabase.table("friendships").select(
        "*, user_a_profile:users!friendships_user_a_fkey(id, first_name, last_name),"
        "user_b_profile:users!friendships_user_b_fkey(id, first_name, last_name)"
    ).or_(f"user_a.eq.{user_id},user_b.eq.{user_id}").eq("status", "accepted").execute()

    friends = []
    for f in (resp.data or []):
        if f.get("user_a") == user_id:
            profile = f.get("user_b_profile", {})
        else:
            profile = f.get("user_a_profile", {})
        friends.append({
            "id": profile.get("id"),
            "name": f"{profile.get('first_name', '')} {profile.get('last_name', '')}".strip(),
            "since": f.get("created_at"),
        })
    return friends


@router.post("/friends/request")
async def send_friend_request(
    req: FriendRequest,
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Send a friend request."""
    if req.user_id == user.id:
        raise HTTPException(400, "Cannot friend yourself")

    # Check if already exists
    existing = supabase.table("friendships").select("id, status").or_(
        f"and(user_a.eq.{user.id},user_b.eq.{req.user_id}),"
        f"and(user_a.eq.{req.user_id},user_b.eq.{user.id})"
    ).maybe_single().execute()

    if existing.data:
        raise HTTPException(400, f"Friendship already exists (status: {existing.data['status']})")

    supabase.table("friendships").insert({
        "user_a": user.id,
        "user_b": req.user_id,
        "status": "pending",
    }).execute()

    return {"status": "pending", "message": "Friend request sent"}


@router.post("/friends/accept/{friendship_id}")
async def accept_friend(
    friendship_id: str,
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Accept a pending friend request."""
    supabase.table("friendships").update({"status": "accepted"}).eq(
        "id", friendship_id
    ).eq("user_b", user.id).eq("status", "pending").execute()
    return {"status": "accepted"}


# ── Leaderboard ───────────────────────────────────────────────────────────────

@router.get("/leaderboard/{metric}")
async def get_leaderboard(
    metric: str,
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Get weekly leaderboard for a metric (calories, steps, water)."""
    if metric not in ("calories", "steps", "water"):
        raise HTTPException(400, f"Invalid metric: {metric}")

    # Get user's friends
    friends_resp = supabase.table("friendships").select("user_a, user_b").or_(
        f"user_a.eq.{user.id},user_b.eq.{user.id}"
    ).eq("status", "accepted").execute()

    friend_ids = {user.id}
    for f in (friends_resp.data or []):
        friend_ids.add(f["user_a"])
        friend_ids.add(f["user_b"])

    # This would ideally be a DB function; simplified here
    return {
        "metric": metric,
        "period": "weekly",
        "entries": [],  # Populated by RPC in production
        "user_ids": list(friend_ids),
    }


# ── Challenges ────────────────────────────────────────────────────────────────

@router.post("/challenges")
async def create_challenge(
    challenge: ChallengeCreate,
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Create a new challenge and invite friends."""
    resp = supabase.table("challenges").insert({
        "creator_id": user.id,
        "title": challenge.title,
        "type": challenge.type,
        "target": challenge.target,
        "start_date": challenge.start_date.isoformat(),
        "end_date": challenge.end_date.isoformat(),
    }).execute()

    challenge_id = resp.data[0]["id"]

    # Add creator as participant
    participants = [{"challenge_id": challenge_id, "user_id": user.id}]
    for uid in challenge.invite_user_ids:
        participants.append({"challenge_id": challenge_id, "user_id": uid})

    supabase.table("challenge_participants").insert(participants).execute()

    return {"id": challenge_id, "status": "active", "participants": len(participants)}


@router.get("/challenges")
async def get_challenges(
    user=Depends(get_current_user),
    supabase=Depends(get_supabase),
):
    """Get active challenges the user is participating in."""
    resp = supabase.table("challenge_participants").select(
        "*, challenge:challenges(*)"
    ).eq("user_id", user.id).execute()

    return resp.data or []
