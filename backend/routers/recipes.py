"""
/recipes — User recipe management with automatic nutrition calculation.

POST   /recipes
GET    /recipes
GET    /recipes/{recipe_id}
DELETE /recipes/{recipe_id}
POST   /recipes/{recipe_id}/log
"""

from __future__ import annotations

from datetime import datetime, timezone
from typing import Any
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field
from supabase import Client

from database.supabase_client import get_current_user, get_supabase

router = APIRouter()

VALID_MEAL_TYPES = {
    "early_morning", "breakfast", "mid_morning",
    "lunch", "high_tea", "dinner", "post_dinner",
}


# ── Request / Response models ─────────────────────────────────────────────────

class RecipeIngredient(BaseModel):
    food_item_id: str
    quantity: float = Field(gt=0)
    unit: str = "g"


class RecipeCreate(BaseModel):
    name: str
    servings: int = Field(default=1, ge=1, le=100)
    ingredients: list[RecipeIngredient]


class RecipeLogRequest(BaseModel):
    meal_type: str
    servings: float = Field(default=1.0, gt=0)


# ── Helpers ───────────────────────────────────────────────────────────────────

def _calculate_ingredient_nutrition(
    food: dict[str, Any],
    quantity_g: float,
) -> dict[str, float]:
    """
    Calculate macro nutrients for a given quantity of a food item.
    All food_items store values per 100g.
    """
    factor = quantity_g / 100.0
    return {
        "calories": round((food.get("calories_per_100g") or 0) * factor, 2),
        "protein_g": round((food.get("protein_per_100g") or 0) * factor, 2),
        "carbs_g": round((food.get("carbs_per_100g") or 0) * factor, 2),
        "fat_g": round((food.get("fat_per_100g") or 0) * factor, 2),
        "fiber_g": round((food.get("fiber_per_100g") or 0) * factor, 2),
    }


def _unit_to_grams(unit: str, quantity: float, food: dict[str, Any]) -> float:
    """
    Convert ingredient quantity to grams.
    Handles: g, kg, ml, serving (uses standard_serving_size_g from food item).
    """
    unit_lower = unit.lower().strip()
    if unit_lower in ("g", "gram", "grams"):
        return quantity
    if unit_lower in ("kg", "kilogram", "kilograms"):
        return quantity * 1000
    if unit_lower in ("ml", "milliliter", "milliliters", "millilitre"):
        return quantity  # Approximate: 1 ml ≈ 1 g for most liquid foods
    if unit_lower in ("serving", "servings"):
        serving_size = food.get("standard_serving_size_g") or 100.0
        return quantity * float(serving_size)
    # Default: treat as grams
    return quantity


# ── Routes ────────────────────────────────────────────────────────────────────

@router.post("", status_code=status.HTTP_201_CREATED)
async def create_recipe(
    body: RecipeCreate,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Create a new recipe with auto-calculated nutrition totals."""
    if not body.ingredients:
        raise HTTPException(status_code=422, detail="Recipe must have at least one ingredient")

    # Fetch all food items in one query
    food_ids = list({ing.food_item_id for ing in body.ingredients})
    foods_result = (
        db.table("food_items")
        .select(
            "id,name,calories_per_100g,protein_per_100g,carbs_per_100g,"
            "fat_per_100g,fiber_per_100g,standard_serving_size_g"
        )
        .in_("id", food_ids)
        .execute()
    )
    foods_by_id: dict[str, dict] = {str(f["id"]): f for f in (foods_result.data or [])}

    # Validate all ingredients exist
    missing = [fid for fid in food_ids if fid not in foods_by_id]
    if missing:
        raise HTTPException(
            status_code=404,
            detail=f"Food items not found: {missing}",
        )

    # Calculate total nutrition
    total = {"calories": 0.0, "protein_g": 0.0, "carbs_g": 0.0, "fat_g": 0.0, "fiber_g": 0.0}
    enriched_ingredients: list[dict] = []

    for ing in body.ingredients:
        food = foods_by_id[ing.food_item_id]
        quantity_g = _unit_to_grams(ing.unit, ing.quantity, food)
        nutrition = _calculate_ingredient_nutrition(food, quantity_g)

        for key in total:
            total[key] += nutrition[key]

        enriched_ingredients.append(
            {
                "food_item_id": ing.food_item_id,
                "food_name": food["name"],
                "quantity": ing.quantity,
                "quantity_g": round(quantity_g, 2),
                "unit": ing.unit,
                **nutrition,
            }
        )

    per_serving = {
        key: round(val / body.servings, 2) for key, val in total.items()
    }

    row = {
        "user_id": str(user_id),
        "name": body.name,
        "servings": body.servings,
        "ingredients": enriched_ingredients,
        "total_nutrition": {k: round(v, 2) for k, v in total.items()},
        "per_serving_nutrition": per_serving,
        "created_at": datetime.now(timezone.utc).isoformat(),
    }

    result = db.table("recipes").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to save recipe")
    return result.data[0]


@router.get("")
async def list_recipes(
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return all recipes for the current user."""
    result = (
        db.table("recipes")
        .select("id,name,servings,per_serving_nutrition,created_at")
        .eq("user_id", str(user_id))
        .order("created_at", desc=True)
        .execute()
    )
    return result.data or []


@router.get("/{recipe_id}")
async def get_recipe(
    recipe_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Return full details of a single recipe."""
    result = (
        db.table("recipes")
        .select("*")
        .eq("id", recipe_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Recipe not found")
    return result.data


@router.delete("/{recipe_id}")
async def delete_recipe(
    recipe_id: str,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Delete a recipe."""
    result = (
        db.table("recipes")
        .delete()
        .eq("id", recipe_id)
        .eq("user_id", str(user_id))
        .execute()
    )
    if not result.data:
        raise HTTPException(status_code=404, detail="Recipe not found")
    return {"ok": True}


@router.post("/{recipe_id}/log", status_code=status.HTTP_201_CREATED)
async def log_recipe_as_meal(
    recipe_id: str,
    body: RecipeLogRequest,
    user_id: UUID = Depends(get_current_user),
    db: Client = Depends(get_supabase),
):
    """Log a recipe as a meal entry by scaling the per-serving nutrition."""
    if body.meal_type not in VALID_MEAL_TYPES:
        raise HTTPException(
            status_code=422,
            detail=f"meal_type must be one of {VALID_MEAL_TYPES}",
        )

    # Fetch recipe
    recipe_result = (
        db.table("recipes")
        .select("*")
        .eq("id", recipe_id)
        .eq("user_id", str(user_id))
        .single()
        .execute()
    )
    if not recipe_result.data:
        raise HTTPException(status_code=404, detail="Recipe not found")

    recipe = recipe_result.data
    per_serving: dict[str, float] = recipe.get("per_serving_nutrition", {})

    # Scale by number of servings requested
    scaled = {key: round(val * body.servings, 2) for key, val in per_serving.items()}

    row = {
        "user_id": str(user_id),
        "meal_type": body.meal_type,
        "food_name": recipe["name"],
        "food_item_id": None,
        "quantity": body.servings,
        "unit": "serving",
        "cooking_style": "home_cooked",
        "calories": scaled.get("calories", 0),
        "protein_g": scaled.get("protein_g", 0),
        "carbs_g": scaled.get("carbs_g", 0),
        "fat_g": scaled.get("fat_g", 0),
        "fiber_g": scaled.get("fiber_g", 0),
        "ai_scan_data": {"source": "recipe", "recipe_id": recipe_id},
        "logged_at": datetime.now(timezone.utc).isoformat(),
    }

    result = db.table("meal_logs").insert(row).execute()
    if not result.data:
        raise HTTPException(status_code=500, detail="Failed to log recipe as meal")
    return result.data[0]
