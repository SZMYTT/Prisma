"""
Batch Cook Inventory service — manages cooked/frozen meal stock.

Functions accept `conn` (psycopg2 connection) as first argument.
Return plain dicts/lists — no FastAPI/Pydantic imports.
Caller handles commit/rollback.
"""

import logging
from datetime import date, timedelta
from typing import Optional

logger = logging.getLogger(__name__)

_FRIDGE_WARNING_DAYS = 2


def add_batch(
    conn,
    recipe_id: Optional[int],
    portions: int,
    storage_type: str = "freezer",
    custom_name: Optional[str] = None,
    notes: Optional[str] = None,
) -> int:
    """Log a freshly cooked batch. Returns the inventory row id."""
    expiration_at = None
    if storage_type == "fridge":
        expiration_at = date.today() + timedelta(days=4)

    with conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO health.meal_prep_inventory
                (user_id, recipe_id, custom_name, total_portions, portions_left,
                 storage_type, expiration_at, notes)
            VALUES (1, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id
            """,
            (recipe_id, custom_name, portions, portions, storage_type, expiration_at, notes),
        )
        return cur.fetchone()[0]


def consume_portion(conn, inventory_id: int, servings: float = 1.0) -> dict:
    """
    Decrement portions_left by `servings`. Returns updated row dict.
    Raises ValueError if item not found or insufficient portions remain.
    """
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT portions_left, recipe_id, custom_name
            FROM health.meal_prep_inventory
            WHERE id = %s AND user_id = 1
            """,
            (inventory_id,),
        )
        row = cur.fetchone()

    if not row:
        raise ValueError(f"Inventory item {inventory_id} not found")
    if float(row[0]) < servings:
        raise ValueError(f"Only {row[0]} portions left, cannot consume {servings}")

    with conn.cursor() as cur:
        cur.execute(
            """
            UPDATE health.meal_prep_inventory
            SET portions_left = portions_left - %s
            WHERE id = %s
            RETURNING portions_left
            """,
            (servings, inventory_id),
        )
        new_left = cur.fetchone()[0]

    return {"inventory_id": inventory_id, "portions_left": float(new_left)}


def get_available(conn) -> list:
    """Return all inventory items with portions remaining, with recipe macros per serving."""
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT
                inv.id,
                inv.recipe_id,
                inv.custom_name,
                COALESCE(r.name, inv.custom_name, 'Unnamed') AS name,
                inv.total_portions,
                inv.portions_left,
                inv.storage_type,
                inv.prepared_at,
                inv.expiration_at,
                inv.notes,
                COALESCE(
                    SUM(ri.quantity_g / 100.0 * ing.kcal) / NULLIF(r.portions, 0),
                    0
                ) AS kcal_per_serving,
                COALESCE(
                    SUM(ri.quantity_g / 100.0 * ing.protein_g) / NULLIF(r.portions, 0),
                    0
                ) AS protein_per_serving,
                COALESCE(
                    SUM(ri.quantity_g / 100.0 * ing.carbs_g) / NULLIF(r.portions, 0),
                    0
                ) AS carbs_per_serving,
                COALESCE(
                    SUM(ri.quantity_g / 100.0 * ing.fat_g) / NULLIF(r.portions, 0),
                    0
                ) AS fat_per_serving
            FROM health.meal_prep_inventory inv
            LEFT JOIN health.recipes r ON r.id = inv.recipe_id
            LEFT JOIN health.recipe_ingredients ri ON ri.recipe_id = r.id
            LEFT JOIN health.ingredients ing ON ing.id = ri.ingredient_id
            WHERE inv.user_id = 1 AND inv.portions_left > 0
            GROUP BY inv.id, r.name, r.portions
            ORDER BY inv.storage_type, inv.expiration_at NULLS LAST, inv.prepared_at
            """
        )
        rows = cur.fetchall()

    today = date.today()
    return [
        {
            "id": row[0],
            "recipe_id": row[1],
            "custom_name": row[2],
            "name": row[3],
            "total_portions": row[4],
            "portions_left": float(row[5]),
            "storage_type": row[6],
            "prepared_at": str(row[7]),
            "expiration_at": str(row[8]) if row[8] else None,
            "expiring_soon": bool(row[8] and (row[8] - today).days <= _FRIDGE_WARNING_DAYS),
            "notes": row[9],
            "macros_per_serving": {
                "kcal": round(float(row[10]), 1),
                "protein_g": round(float(row[11]), 1),
                "carbs_g": round(float(row[12]), 1),
                "fat_g": round(float(row[13]), 1),
            },
        }
        for row in rows
    ]


def get_expiring_soon(conn, days: int = 2) -> list:
    """Return fridge items expiring within `days` days."""
    cutoff = date.today() + timedelta(days=days)
    with conn.cursor() as cur:
        cur.execute(
            """
            SELECT inv.id, COALESCE(r.name, inv.custom_name) AS name,
                   inv.portions_left, inv.expiration_at
            FROM health.meal_prep_inventory inv
            LEFT JOIN health.recipes r ON r.id = inv.recipe_id
            WHERE inv.user_id = 1
              AND inv.portions_left > 0
              AND inv.expiration_at IS NOT NULL
              AND inv.expiration_at <= %s
            ORDER BY inv.expiration_at
            """,
            (cutoff,),
        )
        rows = cur.fetchall()

    return [
        {
            "id": r[0],
            "name": r[1],
            "portions_left": float(r[2]),
            "expiration_at": str(r[3]),
        }
        for r in rows
    ]
