"""Meal planner — weekly meal plan, prep cook list, shopping list generation."""

import logging
from datetime import date, timedelta
from typing import Optional

logger = logging.getLogger(__name__)


def get_week_start(for_date: Optional[date] = None) -> date:
    """Return Monday of the week containing for_date (defaults to today)."""
    d = for_date or date.today()
    return d - timedelta(days=d.weekday())


def get_meal_plan(conn, week_start: Optional[date] = None) -> list[dict]:
    """Return the meal plan for a given week, with recipe macros."""
    if week_start is None:
        week_start = get_week_start()

    with conn.cursor() as cur:
        cur.execute("""
            SELECT
                mp.id,
                mp.day_of_week,
                mp.meal_type,
                mp.servings,
                mp.free_text,
                mp.notes,
                r.id        AS recipe_id,
                r.name      AS recipe_name,
                r.batch_cook,
                r.portions,
                COALESCE(SUM(ri.quantity_g / 100 * ing.kcal),       0) AS kcal,
                COALESCE(SUM(ri.quantity_g / 100 * ing.protein_g),  0) AS protein_g,
                COALESCE(SUM(ri.quantity_g / 100 * ing.carbs_g),    0) AS carbs_g,
                COALESCE(SUM(ri.quantity_g / 100 * ing.fat_g),      0) AS fat_g
            FROM health.meal_plan mp
            LEFT JOIN health.recipes r ON r.id = mp.recipe_id
            LEFT JOIN health.recipe_ingredients ri ON ri.recipe_id = r.id
            LEFT JOIN health.ingredients ing ON ing.id = ri.ingredient_id
            WHERE mp.user_id = 1 AND mp.week_start = %s
            GROUP BY mp.id, mp.day_of_week, mp.meal_type, mp.servings, mp.free_text, mp.notes,
                     r.id, r.name, r.batch_cook, r.portions
            ORDER BY mp.day_of_week, mp.meal_type
        """, (week_start,))
        rows = cur.fetchall()

    day_names = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

    return [
        {
            "id":          row[0],
            "day_of_week": row[1],
            "day_name":    day_names[row[1]],
            "date":        (week_start + timedelta(days=row[1])).isoformat(),
            "meal_type":   row[2],
            "servings":    float(row[3]),
            "free_text":   row[4],
            "notes":       row[5],
            "recipe_id":   row[6],
            "recipe_name": row[7] or row[4] or "—",
            "batch_cook":  row[8],
            "portions":    row[9],
            "macros": {
                "kcal":      round(float(row[10]) * float(row[3]), 1),
                "protein_g": round(float(row[11]) * float(row[3]), 1),
                "carbs_g":   round(float(row[12]) * float(row[3]), 1),
                "fat_g":     round(float(row[13]) * float(row[3]), 1),
            },
        }
        for row in rows
    ]


def upsert_meal(conn, week_start: date, day_of_week: int, meal_type: str,
                recipe_id: Optional[int] = None, free_text: Optional[str] = None,
                servings: float = 1.0, notes: Optional[str] = None) -> int:
    """Add or replace a meal slot. Returns the row id."""
    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO health.meal_plan
                (user_id, week_start, day_of_week, meal_type, recipe_id, free_text, servings, notes)
            VALUES (1, %s, %s, %s, %s, %s, %s, %s)
            ON CONFLICT (user_id, week_start, day_of_week, meal_type) DO UPDATE SET
                recipe_id = EXCLUDED.recipe_id,
                free_text = EXCLUDED.free_text,
                servings  = EXCLUDED.servings,
                notes     = EXCLUDED.notes
            RETURNING id
        """, (week_start, day_of_week, meal_type, recipe_id, free_text, servings, notes))
        return cur.fetchone()[0]


def delete_meal(conn, meal_plan_id: int) -> bool:
    with conn.cursor() as cur:
        cur.execute("DELETE FROM health.meal_plan WHERE id = %s AND user_id = 1", (meal_plan_id,))
        return cur.rowcount > 0


def get_prep_cook_list(conn, week_start: Optional[date] = None) -> list[dict]:
    """
    Return batch-cook recipes for the week.
    These are recipes marked batch_cook=True — cook once, eat multiple times.
    """
    if week_start is None:
        week_start = get_week_start()

    with conn.cursor() as cur:
        cur.execute("""
            SELECT DISTINCT
                r.id, r.name, r.portions, r.notes,
                COUNT(mp.id) AS uses_this_week,
                SUM(mp.servings) AS total_servings
            FROM health.meal_plan mp
            JOIN health.recipes r ON r.id = mp.recipe_id
            WHERE mp.user_id = 1 AND mp.week_start = %s AND r.batch_cook = TRUE
            GROUP BY r.id, r.name, r.portions, r.notes
            ORDER BY r.name
        """, (week_start,))
        rows = cur.fetchall()

    return [
        {
            "recipe_id":      row[0],
            "name":           row[1],
            "portions":       row[2],
            "notes":          row[3],
            "uses_this_week": row[4],
            "total_servings": float(row[5] or 0),
        }
        for row in rows
    ]


def get_shopping_list(conn, week_start: Optional[date] = None) -> list[dict]:
    """
    Aggregate all ingredients needed for the week's meal plan.
    Groups by ingredient, sums quantities adjusted for servings.
    Returns list sorted by ingredient category then name.
    """
    if week_start is None:
        week_start = get_week_start()

    with conn.cursor() as cur:
        cur.execute("""
            SELECT
                ing.id,
                ing.name,
                ing.brand,
                ing.barcode,
                SUM(ri.quantity_g * mp.servings / NULLIF(r.portions, 0)) AS total_g
            FROM health.meal_plan mp
            JOIN health.recipes r ON r.id = mp.recipe_id
            JOIN health.recipe_ingredients ri ON ri.recipe_id = r.id
            JOIN health.ingredients ing ON ing.id = ri.ingredient_id
            WHERE mp.user_id = 1 AND mp.week_start = %s
            GROUP BY ing.id, ing.name, ing.brand, ing.barcode
            ORDER BY ing.name
        """, (week_start,))
        rows = cur.fetchall()

    return [
        {
            "ingredient_id": row[0],
            "name":          row[1],
            "brand":         row[2],
            "barcode":       row[3],
            "quantity_g":    round(float(row[4]), 1),
        }
        for row in rows
    ]
