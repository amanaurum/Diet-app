"""
/community — Community recipes: share, browse, rate, and save public recipes.

POST   /community/recipes                          — share a personal recipe publicly
GET    /community/recipes                          — browse community recipes (paginated, filterable)
GET    /community/recipes/{recipe_id}              — get a shared recipe with its ratings
POST   /community/recipes/{recipe_id}/rate         — rate a shared recipe (1–5 stars)
GET    /community/recipes/{recipe_id}/ratings      — list ratings for a shared recipe
POST   /community/recipes/{recipe_id}/save         — save / bookmark a shared recipe
GET    /community/saved                            — list current user's saved recipes
"""

from __future__ import annotations

from datetime import datetime, timezone
from typing import Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase

router = APIRouter()


# ── Request models ────────────────────────────────────────────────────────────

class ShareRecipeRequest(BaseModel):
    recipe_id: str
    description: Optional[str] = None
    tags: list[str] = Field(default_factory=list)


class RateRecipeRequest(BaseModel):
    stars: int = Field(ge=1, le=5)
    comment: Optional[str] = None


# ── Helpers ───────────────────────────────────────────────────────────────────

def _avg_rating(ratings: list[dict]) -> Optional[float]:
    if not ratings:
        return None
    return round(sum(r["stars"] for r in ratings) / len(ratings), 2)


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("/recipes", status_code=status.HTTP_201_CREATED)
async def share_recipe(
    body: ShareRecipeRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Share an existing personal recipe with the community."""
    # Verify the recipe belongs to this user
    recipe_result = (
        db.table("recipes")
        .select("id,name,per_serving_nutrition")
        .eq("id", body.recipe_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not recipe_result.data:
        raise HTTPException(status_code=404, detail="Recipe not found or does not belong to you")

    # Prevent duplicate shares
    existing = (
        db.table("community_recipes")
        .select("id")
        .eq("recipe_id", body.recipe_id)
        .eq("user_id", str(user_id))
        .execute()
    )
    if existing.data:
        raise HTTPException(status_code=409, detail="Recipe already shared to the community")

    row = {
        "user_id": str(user_id),
        "recipe_id": body.recipe_id,
        "description": body.description,
        "tags": body.tags,
        "shared_at": datetime.now(timezone.utc).isoformat(),
    }
    result = db.table("community_recipes").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to share recipe")
    return result.data[0]


@router.get("/recipes")
async def browse_community_recipes(
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    tag: Optional[str] = Query(default=None, description="Filter by a single tag"),
    search: Optional[str] = Query(default=None, description="Search by recipe name or description"),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Browse all community-shared recipes with optional tag filter and search."""
    offset = (page - 1) * page_size

    query = (
        db.table("community_recipes")
        .select(
            "id,description,tags,shared_at,"
            "recipes(id,name,servings,per_serving_nutrition),"
            "users(id,name)"
        )
        .order("shared_at", desc=True)
        .range(offset, offset + page_size - 1)
    )

    if tag:
        # Supabase array containment — cs = "contains"
        query = query.contains("tags", [tag])

    if search:
        query = query.ilike("description", f"%{search}%")

    result = query.execute()
    return {
        "page": page,
        "page_size": page_size,
        "results": result.data or [],
    }


@router.get("/recipes/{recipe_id}")
async def get_community_recipe(
    recipe_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Get a single shared community recipe including its aggregated rating."""
    result = (
        db.table("community_recipes")
        .select(
            "id,description,tags,shared_at,"
            "recipes(id,name,servings,ingredients,per_serving_nutrition,total_nutrition),"
            "users(id,name)"
        )
        .eq("id", recipe_id)
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Community recipe not found")

    # Fetch ratings summary
    ratings_result = (
        db.table("recipe_ratings")
        .select("stars")
        .eq("community_recipe_id", recipe_id)
        .execute()
    )
    ratings = ratings_result.data or []

    return {
        **result.data,
        "rating_count": len(ratings),
        "avg_rating": _avg_rating(ratings),
    }


@router.post("/recipes/{recipe_id}/rate", status_code=status.HTTP_201_CREATED)
async def rate_community_recipe(
    recipe_id: str,
    body: RateRecipeRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Rate a community recipe 1–5 stars. One rating per user; subsequent calls update it."""
    # Verify the community recipe exists
    cr_result = (
        db.table("community_recipes")
        .select("id,user_id")
        .eq("id", recipe_id)
        .single()
        .execute()
    )
    if not cr_result.data:
        raise HTTPException(status_code=404, detail="Community recipe not found")

    # Prevent self-rating
    if cr_result.data["user_id"] == str(user_id):
        raise HTTPException(status_code=403, detail="You cannot rate your own shared recipe")

    # Upsert so a user can revise their rating
    existing = (
        db.table("recipe_ratings")
        .select("id")
        .eq("community_recipe_id", recipe_id)
        .eq("user_id", str(user_id))
        .execute()
    )

    row = {
        "community_recipe_id": recipe_id,
        "user_id": str(user_id),
        "stars": body.stars,
        "comment": body.comment,
        "rated_at": datetime.now(timezone.utc).isoformat(),
    }

    if existing.data:
        result = (
            db.table("recipe_ratings")
            .update({"stars": body.stars, "comment": body.comment, "rated_at": row["rated_at"]})
            .eq("id", existing.data[0]["id"])
            .execute()
        )
    else:
        result = db.table("recipe_ratings").insert(row).execute()

    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save rating")
    return result.data[0]


@router.get("/recipes/{recipe_id}/ratings")
async def get_recipe_ratings(
    recipe_id: str,
    limit: int = Query(default=20, ge=1, le=100),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """List all ratings for a community recipe, newest first."""
    cr_result = (
        db.table("community_recipes")
        .select("id")
        .eq("id", recipe_id)
        .single()
        .execute()
    )
    if not cr_result.data:
        raise HTTPException(status_code=404, detail="Community recipe not found")

    result = (
        db.table("recipe_ratings")
        .select("id,stars,comment,rated_at,users(id,name)")
        .eq("community_recipe_id", recipe_id)
        .order("rated_at", desc=True)
        .limit(limit)
        .execute()
    )

    ratings = result.data or []
    return {
        "community_recipe_id": recipe_id,
        "rating_count": len(ratings),
        "avg_rating": _avg_rating(ratings),
        "ratings": ratings,
    }


@router.post("/recipes/{recipe_id}/save", status_code=status.HTTP_201_CREATED)
async def save_community_recipe(
    recipe_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Bookmark a community recipe. Returns the existing bookmark if already saved."""
    # Verify community recipe exists
    cr_result = (
        db.table("community_recipes")
        .select("id")
        .eq("id", recipe_id)
        .single()
        .execute()
    )
    if not cr_result.data:
        raise HTTPException(status_code=404, detail="Community recipe not found")

    # Idempotent — return existing bookmark if present
    existing = (
        db.table("saved_recipes")
        .select("id,saved_at")
        .eq("community_recipe_id", recipe_id)
        .eq("user_id", str(user_id))
        .execute()
    )
    if existing.data:
        return {**existing.data[0], "already_saved": True}

    row = {
        "user_id": str(user_id),
        "community_recipe_id": recipe_id,
        "saved_at": datetime.now(timezone.utc).isoformat(),
    }
    result = db.table("saved_recipes").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save recipe")
    return {**result.data[0], "already_saved": False}


@router.get("/saved")
async def get_saved_recipes(
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return the current user's bookmarked community recipes, newest saves first."""
    offset = (page - 1) * page_size

    result = (
        db.table("saved_recipes")
        .select(
            "id,saved_at,"
            "community_recipes(id,description,tags,shared_at,"
            "recipes(id,name,per_serving_nutrition),"
            "users(id,name))"
        )
        .eq("user_id", str(user_id))
        .order("saved_at", desc=True)
        .range(offset, offset + page_size - 1)
        .execute()
    )

    return {
        "page": page,
        "page_size": page_size,
        "results": result.data or [],
    }
