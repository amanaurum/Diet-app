"""
Pydantic v2 request/response models for the Thali API.
All models mirror the Supabase schema in database/schema.sql.
"""

from __future__ import annotations

from datetime import date, datetime
from typing import Any
from uuid import UUID

from pydantic import BaseModel, Field, field_validator


# ── Shared ────────────────────────────────────────────────────────────────────

class OkResponse(BaseModel):
    ok: bool = True


# ── User / Profile ────────────────────────────────────────────────────────────

class UserProfileCreate(BaseModel):
    full_name: str
    age: int = Field(ge=12, le=100)
    gender: str = Field(pattern=r"^(male|female|other)$")
    height_cm: float = Field(gt=0)
    current_weight_kg: float = Field(gt=0)
    target_weight_kg: float | None = None
    activity_level: str = "lightly_active"
    diet_preference: str = "vegetarian"
    region: str = "other"
    goal: str = "lose_weight"
    medical_conditions: list[str] = []
    allergies: list[str] = []
    wake_time: str = "06:30"
    sleep_time: str = "22:30"
    preferred_language: str = "en"


class UserProfileUpdate(BaseModel):
    full_name: str | None = None
    age: int | None = Field(default=None, ge=12, le=100)
    height_cm: float | None = None
    current_weight_kg: float | None = None
    target_weight_kg: float | None = None
    activity_level: str | None = None
    diet_preference: str | None = None
    region: str | None = None
    goal: str | None = None
    medical_conditions: list[str] | None = None
    allergies: list[str] | None = None
    wake_time: str | None = None
    sleep_time: str | None = None
    preferred_language: str | None = None


class UserProfileResponse(BaseModel):
    id: UUID
    phone: str | None
    email: str | None
    full_name: str
    age: int
    gender: str
    height_cm: float
    current_weight_kg: float
    target_weight_kg: float | None
    activity_level: str
    diet_preference: str
    region: str
    goal: str
    medical_conditions: list[str]
    allergies: list[str]
    wake_time: str
    sleep_time: str
    preferred_language: str
    bmr: float | None
    tdee: float | None
    created_at: datetime
    updated_at: datetime


# ── Meal Logs ─────────────────────────────────────────────────────────────────

VALID_MEAL_TYPES = {
    "early_morning", "breakfast", "mid_morning",
    "lunch", "high_tea", "dinner", "post_dinner",
}

VALID_COOKING_STYLES = {"home_cooked", "restaurant"}


class MealLogCreate(BaseModel):
    meal_type: str
    food_name: str
    food_item_id: UUID | None = None
    quantity: float = Field(default=1.0, gt=0)
    unit: str = "serving"
    cooking_style: str = "home_cooked"
    calories: float
    protein_g: float = 0.0
    carbs_g: float = 0.0
    fat_g: float = 0.0
    fiber_g: float = 0.0
    photo_url: str | None = None
    ai_scan_data: dict[str, Any] | None = None
    logged_at: datetime | None = None

    @field_validator("meal_type")
    @classmethod
    def validate_meal_type(cls, v: str) -> str:
        if v not in VALID_MEAL_TYPES:
            raise ValueError(f"meal_type must be one of {VALID_MEAL_TYPES}")
        return v

    @field_validator("cooking_style")
    @classmethod
    def validate_cooking_style(cls, v: str) -> str:
        if v not in VALID_COOKING_STYLES:
            raise ValueError(f"cooking_style must be one of {VALID_COOKING_STYLES}")
        return v


class MealLogResponse(BaseModel):
    id: UUID
    user_id: UUID
    meal_type: str
    food_name: str
    food_item_id: UUID | None
    quantity: float
    unit: str
    cooking_style: str
    calories: float
    protein_g: float
    carbs_g: float
    fat_g: float
    fiber_g: float
    photo_url: str | None
    logged_at: datetime
    created_at: datetime


class DailySummaryResponse(BaseModel):
    date: date
    total_calories: float
    total_protein_g: float
    total_carbs_g: float
    total_fat_g: float
    total_fiber_g: float
    total_water_ml: int
    meal_logs: list[MealLogResponse]


# ── Water Logs ────────────────────────────────────────────────────────────────

class WaterLogCreate(BaseModel):
    amount_ml: int = Field(gt=0)
    logged_at: datetime | None = None


class WaterLogResponse(BaseModel):
    id: UUID
    user_id: UUID
    amount_ml: int
    logged_at: datetime


# ── Weight Logs ───────────────────────────────────────────────────────────────

class WeightLogCreate(BaseModel):
    weight_kg: float = Field(gt=0)
    note: str | None = None
    logged_at: datetime | None = None


class WeightLogResponse(BaseModel):
    id: UUID
    user_id: UUID
    weight_kg: float
    note: str | None
    logged_at: datetime


# ── Food Items ────────────────────────────────────────────────────────────────

class FoodItemResponse(BaseModel):
    id: UUID
    name: str
    name_hindi: str | None
    category: str
    subcategory: str | None
    region: str
    is_vegetarian: bool
    is_vegan: bool
    calories_per_100g: float
    protein_per_100g: float
    carbs_per_100g: float
    fat_per_100g: float
    fiber_per_100g: float | None
    standard_serving_size_g: float
    standard_serving_unit: str
    standard_serving_description: str
    calories_home_cooked: float | None
    calories_restaurant: float | None
    glycemic_index: int | None


# ── AI Scan ───────────────────────────────────────────────────────────────────

class ScanRequest(BaseModel):
    """For JSON-based scan (base64 image or URL). Multipart uses /scan/upload."""
    image_base64: str | None = None
    image_url: str | None = None
    meal_type: str = "lunch"


class ScanResultResponse(BaseModel):
    food_name: str
    calories: int
    protein_g: float
    carbs_g: float
    fat_g: float
    fiber_g: float
    serving_description: str
    confidence: float          # 0–1
    alternatives: list[str]    # other possible foods
    notes: str | None          # health tips


# ── Meal Plans ────────────────────────────────────────────────────────────────

class MealPlanRequest(BaseModel):
    plan_date: date
    is_veg_day: bool = True
    is_eating_out: bool = False
    is_fasting: bool = False
    fasting_type: str | None = None


class MealPlanResponse(BaseModel):
    id: UUID
    user_id: UUID
    plan_date: date
    is_veg_day: bool
    is_eating_out: bool
    is_fasting: bool
    fasting_type: str | None
    plan_data: dict[str, Any]
    generated_at: datetime


# ── Body Measurements ────────────────────────────────────────────────────────

class BodyMeasurementCreate(BaseModel):
    weight_kg: float | None = Field(default=None, gt=0)
    height_cm: float | None = Field(default=None, gt=0)
    waist_cm: float | None = Field(default=None, gt=0)
    hip_cm: float | None = Field(default=None, gt=0)
    chest_cm: float | None = Field(default=None, gt=0)
    arm_cm: float | None = Field(default=None, gt=0)
    body_fat_pct: float | None = Field(default=None, ge=0, le=80)
    measured_at: datetime | None = None


class BodyMeasurementResponse(BaseModel):
    id: UUID
    user_id: UUID
    weight_kg: float | None
    height_cm: float | None
    waist_cm: float | None
    hip_cm: float | None
    chest_cm: float | None
    arm_cm: float | None
    body_fat_pct: float | None
    whtr: float | None = None  # computed waist-to-height ratio
    measured_at: datetime


# ── Lab Reports ──────────────────────────────────────────────────────────────

class LabReportResponse(BaseModel):
    id: UUID
    user_id: UUID
    filename: str | None
    report_date: date
    markers: dict[str, Any]
    deficiencies: list[str]
    recommendations: list[str]
    uploaded_at: datetime
