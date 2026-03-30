"""
/barcode — Barcode-based product nutrition lookup.

GET /barcode/{barcode}

Strategy:
  1. Try Open Food Facts (OFF) database first.
  2. If OFF returns no result, fall back to Claude AI estimation by product name.
"""

from __future__ import annotations

import os
from typing import Any

import anthropic
from fastapi import APIRouter, Depends, HTTPException
from uuid import UUID

from database.supabase_client import get_current_user
from services.open_food_facts import lookup_barcode

router = APIRouter()

_client = anthropic.AsyncAnthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

# ── AI fallback tool for unknown barcodes ─────────────────────────────────────

_BARCODE_ESTIMATE_TOOL = {
    "name": "estimate_barcode_nutrition",
    "description": (
        "Estimate nutritional information for a packaged food product "
        "based on the barcode number and any known product information."
    ),
    "input_schema": {
        "type": "object",
        "properties": {
            "name": {
                "type": "string",
                "description": "Estimated product name based on barcode prefix/country code.",
            },
            "brand": {
                "type": ["string", "null"],
                "description": "Brand name if identifiable.",
            },
            "serving_size_g": {
                "type": ["number", "null"],
                "description": "Typical serving size in grams.",
            },
            "per_100g": {
                "type": "object",
                "properties": {
                    "calories": {"type": "number"},
                    "protein_g": {"type": "number"},
                    "carbs_g": {"type": "number"},
                    "fat_g": {"type": "number"},
                    "fiber_g": {"type": "number"},
                    "sodium_mg": {"type": "number"},
                },
                "required": ["calories", "protein_g", "carbs_g", "fat_g", "fiber_g", "sodium_mg"],
            },
            "image_url": {
                "type": ["string", "null"],
                "description": "Image URL if known.",
            },
            "confidence_note": {
                "type": "string",
                "description": "Brief explanation of how confident this estimate is.",
            },
        },
        "required": ["name", "per_100g", "confidence_note"],
    },
}

_AI_SYSTEM_PROMPT = """\
You are a nutrition database assistant specialising in Indian packaged food products.
When given a barcode number, you:
1. Decode the GS1 prefix to identify the country of origin.
2. Estimate the most likely product category (snack, beverage, dairy, etc.).
3. Provide typical nutritional values per 100g for that product category.
4. Be transparent that these are estimates — not official data.

Indian barcode prefixes:
- 890xxxx = India (BIS/GS1 India)
- Common Indian brands: Amul (890441), Haldirams, ITC, Britannia, Parle, Nestle India, etc.

Always note uncertainty clearly in confidence_note.
"""


async def _ai_estimate_product(barcode: str) -> dict[str, Any] | None:
    """Use Claude to estimate nutrition for an unknown barcode."""
    try:
        response = await _client.messages.create(
            model="claude-sonnet-4-6",
            max_tokens=512,
            system=_AI_SYSTEM_PROMPT,
            tools=[_BARCODE_ESTIMATE_TOOL],
            tool_choice={"type": "any"},
            messages=[
                {
                    "role": "user",
                    "content": (
                        f"The barcode '{barcode}' was not found in the Open Food Facts database. "
                        f"Please estimate the product and its nutritional information based on "
                        f"the barcode structure and typical Indian packaged food categories."
                    ),
                }
            ],
        )
        for block in response.content:
            if block.type == "tool_use" and block.name == "estimate_barcode_nutrition":
                return dict(block.input)
    except Exception:
        pass
    return None


# ── Route ─────────────────────────────────────────────────────────────────────

@router.get("/{barcode}")
async def lookup(
    barcode: str,
    user_id: UUID = Depends(get_current_user),
):
    """
    Look up a product by barcode.

    Returns:
        {
            found: bool,
            source: "off" | "ai",
            product: { name, brand, serving_size_g, per_100g: {...}, image_url } | null
        }
    """
    # Sanitise barcode — digits only
    clean_barcode = "".join(c for c in barcode if c.isdigit())
    if not clean_barcode:
        raise HTTPException(status_code=422, detail="Barcode must contain digits")

    # 1. Try Open Food Facts
    product = await lookup_barcode(clean_barcode)
    if product is not None:
        return {"found": True, "source": "off", "product": product}

    # 2. Fall back to Claude AI estimation
    ai_product = await _ai_estimate_product(clean_barcode)
    if ai_product is not None:
        return {"found": True, "source": "ai", "product": ai_product}

    # 3. Nothing found
    return {"found": False, "source": None, "product": None}
