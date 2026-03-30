"""
Open Food Facts API client.

Looks up packaged food products by barcode and returns a normalised
nutrition dict. Uses httpx AsyncClient with a 5-second timeout.
"""

from __future__ import annotations

import httpx

_BASE_URL = "https://world.openfoodfacts.org/api/v0/product"
_TIMEOUT = 5.0  # seconds


async def lookup_barcode(barcode: str) -> dict | None:
    """
    Fetch product data from Open Food Facts by barcode.

    Returns a normalised dict on success, or None if the product is not found
    or the request fails.

    Return shape:
    {
        "name": str,
        "brand": str | None,
        "serving_size_g": float | None,
        "per_100g": {
            "calories": float,
            "protein_g": float,
            "carbs_g": float,
            "fat_g": float,
            "fiber_g": float,
            "sodium_mg": float,
        },
        "image_url": str | None,
    }
    """
    url = f"{_BASE_URL}/{barcode}.json"
    try:
        async with httpx.AsyncClient(timeout=_TIMEOUT) as client:
            resp = await client.get(url)
            resp.raise_for_status()
            data = resp.json()
    except Exception:
        return None

    # OFF returns status=0 when product is not found
    if data.get("status") != 1:
        return None

    product = data.get("product", {})
    nutriments = product.get("nutriments", {})

    def _float(key: str, fallback: float = 0.0) -> float:
        try:
            return float(nutriments.get(key, fallback) or fallback)
        except (TypeError, ValueError):
            return fallback

    # serving_size can be a string like "30g" or a number
    raw_serving = product.get("serving_size") or product.get("serving_size_g")
    serving_size_g: float | None = None
    if raw_serving is not None:
        try:
            # Strip non-numeric characters (e.g. "30 g" -> 30)
            import re
            match = re.search(r"[\d.]+", str(raw_serving))
            if match:
                serving_size_g = float(match.group())
        except (TypeError, ValueError):
            serving_size_g = None

    return {
        "name": product.get("product_name") or product.get("product_name_en") or "Unknown",
        "brand": product.get("brands") or None,
        "serving_size_g": serving_size_g,
        "per_100g": {
            "calories": _float("energy-kcal_100g"),
            "protein_g": _float("proteins_100g"),
            "carbs_g": _float("carbohydrates_100g"),
            "fat_g": _float("fat_100g"),
            "fiber_g": _float("fiber_100g"),
            "sodium_mg": _float("sodium_100g") * 1000,  # OFF stores in grams
        },
        "image_url": product.get("image_front_url") or product.get("image_url") or None,
    }
