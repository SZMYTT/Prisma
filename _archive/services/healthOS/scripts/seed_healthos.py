"""
Seed Script for HealthOS
Injects common exercises, ingredients, and recipes into the database.
"""

import asyncio
import os
import sys
from pathlib import Path

from dotenv import load_dotenv
load_dotenv(Path(__file__).parent.parent / ".env")

# Setup paths to import healthOS modules
sys.path.insert(0, str(Path(__file__).parent.parent))
from db import get_conn

def seed_exercises(conn):
    print("Seeding exercises...")
    exercises = [
        ("Barbell Squat", "Legs", "Barbell", "Ass to grass"),
        ("Bench Press", "Chest", "Barbell", "Touch the chest"),
        ("Deadlift", "Back", "Barbell", "Keep back straight"),
        ("Pull-up", "Back", "Bodyweight", "Full range of motion"),
        ("Overhead Press", "Shoulders", "Barbell", "Strict press"),
        ("Dumbbell Curl", "Biceps", "Dumbbell", "Control the eccentric"),
        ("Running (Treadmill)", "Cardio", "Machine", "Zone 2 cardio"),
        ("Cycling", "Cardio", "Machine", "Interval training")
    ]
    
    with conn.cursor() as cur:
        for ex in exercises:
            cur.execute("""
                INSERT INTO health.exercises (name, muscle_group, equipment, notes)
                VALUES (%s, %s, %s, %s)
                ON CONFLICT DO NOTHING
            """, ex)
    print("  Exercises seeded.")

def seed_ingredients(conn):
    print("Seeding ingredients...")
    ingredients = [
        # name, brand, serving_g, kcal, pro, carb, fat, fiber
        ("Chicken Breast (Raw)", "Generic", 100, 165, 31, 0, 3.6, 0),
        ("White Rice (Uncooked)", "Generic", 100, 365, 7, 80, 0.7, 1.3),
        ("Broccoli", "Generic", 100, 34, 2.8, 6.6, 0.4, 2.6),
        ("Large Egg", "Generic", 50, 72, 6, 0.4, 4.8, 0),
        ("Rolled Oats", "Quaker", 100, 379, 13, 68, 6.5, 10),
        ("Whey Protein Isolate", "Optimum Nutrition", 30, 120, 24, 3, 1, 0),
        ("Olive Oil", "Generic", 15, 119, 0, 0, 13.5, 0),
        ("Avocado", "Generic", 100, 160, 2, 8.5, 14.7, 6.7)
    ]
    
    with conn.cursor() as cur:
        for ing in ingredients:
            cur.execute("""
                INSERT INTO health.ingredients 
                (name, brand, serving_size_g, kcal, protein_g, carbs_g, fat_g, fibre_g, source)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, 'manual')
                ON CONFLICT DO NOTHING
            """, ing)
    print("  Ingredients seeded.")

def seed_recipes(conn):
    print("Seeding recipes...")
    # First, get ingredient IDs
    ing_map = {}
    with conn.cursor() as cur:
        cur.execute("SELECT id, name FROM health.ingredients")
        for row in cur.fetchall():
            ing_map[row[1]] = row[0]

    recipes = [
        {
            "name": "Classic Chicken & Rice",
            "notes": "Standard bodybuilding meal.",
            "ingredients": [
                ("Chicken Breast (Raw)", 200),
                ("White Rice (Uncooked)", 100),
                ("Broccoli", 150),
                ("Olive Oil", 15)
            ]
        },
        {
            "name": "Protein Oatmeal",
            "notes": "Breakfast of champions.",
            "ingredients": [
                ("Rolled Oats", 80),
                ("Whey Protein Isolate", 30)
            ]
        },
        {
            "name": "Avocado & Eggs",
            "notes": "Healthy fats and protein.",
            "ingredients": [
                ("Large Egg", 150), # 3 eggs
                ("Avocado", 100)
            ]
        }
    ]

    with conn.cursor() as cur:
        for r in recipes:
            # Insert recipe
            cur.execute("""
                INSERT INTO health.recipes (user_id, name, notes)
                VALUES (1, %s, %s) RETURNING id
            """, (r["name"], r["notes"]))
            recipe_id = cur.fetchone()[0]

            # Insert recipe ingredients
            for ing_name, qty in r["ingredients"]:
                if ing_name in ing_map:
                    cur.execute("""
                        INSERT INTO health.recipe_ingredients (recipe_id, ingredient_id, quantity_g)
                        VALUES (%s, %s, %s)
                    """, (recipe_id, ing_map[ing_name], qty))

    print("  Recipes seeded.")

def seed_workout_templates(conn):
    print("Seeding workout templates...")
    # Get exercise IDs
    ex_map = {}
    with conn.cursor() as cur:
        cur.execute("SELECT id, name FROM health.exercises")
        for row in cur.fetchall():
            ex_map[row[1]] = row[0]

    templates = [
        {
            "name": "Push Day",
            "notes": "Chest, Shoulders, Triceps",
            "exercises": [
                ("Bench Press", 4, "8-10"),
                ("Overhead Press", 3, "10-12")
            ]
        },
        {
            "name": "Pull Day",
            "notes": "Back, Biceps",
            "exercises": [
                ("Deadlift", 3, "5-8"),
                ("Pull-up", 4, "Failure"),
                ("Dumbbell Curl", 3, "12-15")
            ]
        },
        {
            "name": "Leg Day",
            "notes": "Quads, Hamstrings, Calves",
            "exercises": [
                ("Barbell Squat", 4, "8-10")
            ]
        }
    ]

    with conn.cursor() as cur:
        for t in templates:
            cur.execute("""
                INSERT INTO health.workout_templates (user_id, name, notes)
                VALUES (1, %s, %s) RETURNING id
            """, (t["name"], t["notes"]))
            template_id = cur.fetchone()[0]

            for i, (ex_name, sets, reps) in enumerate(t["exercises"]):
                if ex_name in ex_map:
                    cur.execute("""
                        INSERT INTO health.template_exercises 
                        (template_id, exercise_id, order_index, target_sets, target_reps)
                        VALUES (%s, %s, %s, %s, %s)
                    """, (template_id, ex_map[ex_name], i, sets, reps))

    print("  Workout templates seeded.")

if __name__ == "__main__":
    with get_conn() as conn:
        seed_exercises(conn)
        seed_ingredients(conn)
        seed_recipes(conn)
        seed_workout_templates(conn)
        conn.commit()
    print("All seed data successfully injected into HealthOS!")
