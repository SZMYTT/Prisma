"""
Dynamic macro target engine.

Calculates today's effective macro targets by layering:
1. Base targets from health.user_targets
2. Training-day offset from health.macro_day_templates (if workout logged today)
3. Fitbit active calorie burn adjustment

Also aggregates today's consumed macros from health.meal_logs.
"""

import logging
from datetime import date
from typing import Optional

logger = logging.getLogger(__name__)

# Rough TDEE baseline used to compute Fitbit burn delta.
# Step B-3 (HealthKit sync) will POST the user's actual TDEE to user_targets,
# making this precise — for now use a sensible default.
_BASELINE_BURN = 2200


def get_todays_targets(conn) -> dict:
    """Return effective macro targets for today with consumed vs remaining breakdown."""
    targets = _get_base_targets(conn)
    offset = _get_training_offset(conn)
    consumed = _get_consumed_today(conn)
    fitbit_burn = _get_fitbit_active_calories(conn)

    effective = {
        "kcal":      (targets.get("kcal") or 0) + offset.get("kcal_offset", 0),
        "protein_g": (targets.get("protein_g") or 0) + offset.get("protein_offset_g", 0),
        "carbs_g":   (targets.get("carbs_g") or 0) + offset.get("carbs_offset_g", 0),
        "fat_g":     (targets.get("fat_g") or 0) + offset.get("fat_offset_g", 0),
        "water_ml":  targets.get("water_ml") or 2500,
    }

    # If Fitbit shows significantly higher burn than baseline, add 50% of surplus
    if fitbit_burn and targets.get("kcal"):
        burn_delta = fitbit_burn - _BASELINE_BURN
        if burn_delta > 100:
            effective["kcal"] += round(burn_delta * 0.5)

    remaining = {
        "kcal":      effective["kcal"]      - (consumed.get("kcal") or 0),
        "protein_g": effective["protein_g"] - (consumed.get("protein_g") or 0),
        "carbs_g":   effective["carbs_g"]   - (consumed.get("carbs_g") or 0),
        "fat_g":     effective["fat_g"]     - (consumed.get("fat_g") or 0),
    }

    return {
        "date":            str(date.today()),
        "base":            targets,
        "offset":          offset,
        "effective":       {k: round(v, 1) for k, v in effective.items()},
        "consumed":        consumed,
        "remaining":       {k: round(v, 1) for k, v in remaining.items()},
        "fitbit_burn":     fitbit_burn,
        "is_training_day": offset.get("template_name") is not None,
    }


def _get_base_targets(conn) -> dict:
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT kcal, protein_g, carbs_g, fat_g, water_ml
            FROM health.user_targets WHERE user_id = 1
            ORDER BY effective_from DESC LIMIT 1
            """
        )
        row = cur.fetchone()
    if not row:
        return {"kcal": 2500, "protein_g": 180.0, "carbs_g": 250.0, "fat_g": 70.0, "water_ml": 2500}
    return {
        "kcal":      row[0],
        "protein_g": float(row[1] or 0),
        "carbs_g":   float(row[2] or 0),
        "fat_g":     float(row[3] or 0),
        "water_ml":  row[4] or 2500,
    }


def _get_training_offset(conn) -> dict:
    """If a workout was logged today, return the matching macro day template offset."""
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT wt.name FROM health.workout_logs wl
            JOIN health.workout_templates wt ON wt.id = wl.template_id
            WHERE wl.user_id = 1 AND DATE(wl.started_at) = CURRENT_DATE
            LIMIT 1
            """
        )
        row = cur.fetchone()

    if not row:
        # Check for template-less workouts (logged by name only)
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT name FROM health.workout_logs
                WHERE user_id = 1 AND DATE(started_at) = CURRENT_DATE
                LIMIT 1
                """
            )
            row = cur.fetchone()

    if not row:
        return {}

    workout_name = (row[0] or "").lower()

    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT name, kcal_offset, protein_offset_g, carbs_offset_g, fat_offset_g
            FROM health.macro_day_templates WHERE user_id = 1
            """
        )
        templates = cur.fetchall()

    if not templates:
        return {}

    # Match template by keyword overlap with workout name
    best = None
    for t in templates:
        template_keywords = t[0].lower().split()
        if any(kw in workout_name for kw in template_keywords):
            best = t
            break
    if not best:
        best = templates[0]  # fallback: first template if any workout today

    return {
        "template_name":    best[0],
        "kcal_offset":      best[1],
        "protein_offset_g": float(best[2]),
        "carbs_offset_g":   float(best[3]),
        "fat_offset_g":     float(best[4]),
    }


def _get_consumed_today(conn) -> dict:
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT
                COALESCE(SUM(kcal), 0),
                COALESCE(SUM(protein_g), 0),
                COALESCE(SUM(carbs_g), 0),
                COALESCE(SUM(fat_g), 0)
            FROM health.meal_logs
            WHERE user_id = 1 AND DATE(consumed_at) = CURRENT_DATE
            """
        )
        row = cur.fetchone()
    return {
        "kcal":      int(row[0] or 0),
        "protein_g": round(float(row[1] or 0), 1),
        "carbs_g":   round(float(row[2] or 0), 1),
        "fat_g":     round(float(row[3] or 0), 1),
    }


def _get_fitbit_active_calories(conn) -> Optional[int]:
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT value FROM health.metrics
            WHERE metric_type = 'calories_out' AND DATE(created_at) = CURRENT_DATE
            ORDER BY created_at DESC LIMIT 1
            """
        )
        row = cur.fetchone()
    return int(row[0]) if row else None
