"""
Indian exercise MET (Metabolic Equivalent of Task) database.

MET values are based on the Compendium of Physical Activities (Ainsworth et al.)
with adjustments for common Indian activities.

Calorie formula:
  calories = MET × weight_kg × (duration_min / 60)
"""

from __future__ import annotations

# ── Exercise database ─────────────────────────────────────────────────────────
# Structure: exercise_name -> { met, category, emoji, description }

EXERCISE_DB: dict[str, dict] = {
    "Walking": {
        "met": 3.5,
        "category": "Cardio",
        "emoji": "🚶",
        "description": "Casual walking at a comfortable pace (~4 km/h)",
    },
    "Brisk Walking": {
        "met": 4.5,
        "category": "Cardio",
        "emoji": "🚶‍♂️",
        "description": "Fast-paced walking (~6 km/h), slightly breathless",
    },
    "Running": {
        "met": 8.0,
        "category": "Cardio",
        "emoji": "🏃",
        "description": "Jogging or running (~8-10 km/h)",
    },
    "Cycling": {
        "met": 6.0,
        "category": "Cardio",
        "emoji": "🚴",
        "description": "Moderate cycling (~16-19 km/h)",
    },
    "Swimming": {
        "met": 6.0,
        "category": "Cardio",
        "emoji": "🏊",
        "description": "Moderate freestyle swimming",
    },
    "Yoga": {
        "met": 2.5,
        "category": "Mind-Body",
        "emoji": "🧘",
        "description": "Hatha yoga, asanas at a relaxed pace",
    },
    "Surya Namaskar": {
        "met": 3.3,
        "category": "Mind-Body",
        "emoji": "🌅",
        "description": "Sun salutation — MET is per round; typical practice is 12 rounds",
    },
    "Meditation": {
        "met": 1.3,
        "category": "Mind-Body",
        "emoji": "🧠",
        "description": "Seated mindfulness or pranayama meditation",
    },
    "Zumba": {
        "met": 5.5,
        "category": "Dance & Fitness",
        "emoji": "💃",
        "description": "High-energy Latin dance-fitness class",
    },
    "Dance": {
        "met": 4.8,
        "category": "Dance & Fitness",
        "emoji": "🕺",
        "description": "General dancing — Bollywood, folk, freestyle",
    },
    "Cricket": {
        "met": 4.8,
        "category": "Sports",
        "emoji": "🏏",
        "description": "Playing cricket — batting, bowling, fielding",
    },
    "Kabaddi": {
        "met": 7.0,
        "category": "Sports",
        "emoji": "🤼",
        "description": "Traditional Indian contact sport — high intensity",
    },
    "Badminton": {
        "met": 5.5,
        "category": "Sports",
        "emoji": "🏸",
        "description": "Recreational badminton singles or doubles",
    },
    "Weight Training": {
        "met": 5.0,
        "category": "Strength",
        "emoji": "🏋️",
        "description": "Gym-based resistance training with free weights or machines",
    },
    "HIIT": {
        "met": 8.0,
        "category": "Strength",
        "emoji": "⚡",
        "description": "High-Intensity Interval Training — circuits, burpees, etc.",
    },
    "Stair Climbing": {
        "met": 4.0,
        "category": "Cardio",
        "emoji": "🪜",
        "description": "Climbing stairs at a moderate pace",
    },
    "Household Chores": {
        "met": 3.0,
        "category": "Daily Activity",
        "emoji": "🏠",
        "description": "General housework — sweeping, mopping, cleaning",
    },
    "Gardening": {
        "met": 3.5,
        "category": "Daily Activity",
        "emoji": "🌱",
        "description": "Light gardening — watering, weeding, potting",
    },
    "Stretching": {
        "met": 2.3,
        "category": "Flexibility",
        "emoji": "🤸",
        "description": "General stretching and flexibility exercises",
    },
    "Pilates": {
        "met": 3.0,
        "category": "Flexibility",
        "emoji": "🧘‍♀️",
        "description": "Mat or reformer Pilates for core strength and flexibility",
    },
}


# ── Utility functions ─────────────────────────────────────────────────────────

def calculate_calories(
    exercise_name: str,
    duration_min: int,
    weight_kg: float,
) -> int:
    """
    Estimate calories burned using the MET formula.

    Formula: calories = MET × weight_kg × (duration_min / 60)

    Returns 0 if the exercise is not found in the database.
    """
    entry = EXERCISE_DB.get(exercise_name)
    if entry is None:
        return 0
    met = entry["met"]
    calories = met * weight_kg * (duration_min / 60.0)
    return round(calories)


def get_all_exercises() -> list[dict]:
    """
    Return all exercises as a list of dicts sorted by category, then name.

    Each dict includes: name, met, category, emoji, description.
    """
    exercises = [
        {
            "name": name,
            "met": data["met"],
            "category": data["category"],
            "emoji": data["emoji"],
            "description": data["description"],
        }
        for name, data in EXERCISE_DB.items()
    ]
    return sorted(exercises, key=lambda x: (x["category"], x["name"]))
