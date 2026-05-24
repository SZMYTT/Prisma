"""
Apple Health Auto Export JSON importer.

Reads a HealthAutoExport-*.json file (from the Health Auto Export app on iOS)
and imports daily metric aggregates into health.metrics.

Usage:
    python3 scripts/import_apple_health.py <path-to-json-or-base64-wrapper>

The file can be:
  - The raw JSON directly (HealthAutoExport-*.json)
  - The base64-wrapped tool-results file ({\"content\": \"<base64>\"})

Metrics imported:
  step_count             → steps          (count)
  resting_heart_rate     → resting_hr     (bpm)
  heart_rate             → heart_rate_avg (bpm)
  heart_rate_variability → hrv            (ms)
  weight_body_mass       → weight         (kg)
  sleep_analysis         → sleep_hrs      (hrs)
  active_energy          → active_energy  (kJ or kcal)
  basal_energy_burned    → basal_energy   (kJ or kcal)
  vo2_max                → vo2_max        (mL/kg/min)
  blood_oxygen_saturation→ spo2           (%)
  respiratory_rate       → respiratory_rate (breaths/min)
  body_fat_percentage    → body_fat       (%)
  flights_climbed        → flights_climbed(count)
  walking_running_distance → walking_distance (km)

Workouts imported into health.workouts (date, type, duration, distance, HR).
"""

import asyncio
import base64
import json
import logging
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from dotenv import load_dotenv
load_dotenv(Path(__file__).parent.parent / ".env")
from db import get_conn

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(message)s",
    handlers=[
        logging.StreamHandler(sys.stdout),
        logging.FileHandler(Path(__file__).parent.parent / "import_apple.log"),
    ],
)
log = logging.getLogger("import_apple")

# ── Metric mapping ────────────────────────────────────────────
# apple_name → (db_metric_type, db_unit, value_field)
# value_field: 'qty' | 'Avg' | 'qty_or_avg'
METRIC_MAP = {
    "step_count":               ("steps",             "count",          "qty"),
    "resting_heart_rate":       ("resting_hr",        "bpm",            "qty"),
    "heart_rate":               ("heart_rate_avg",    "bpm",            "qty_or_avg"),
    "heart_rate_variability":   ("hrv",               "ms",             "qty"),
    "weight_body_mass":         ("weight",            "kg",             "qty"),
    "sleep_analysis":           ("sleep_hrs",         "hrs",            "qty"),
    "active_energy":            ("active_energy",     None,             "qty"),  # unit from file
    "basal_energy_burned":      ("basal_energy",      None,             "qty"),
    "vo2_max":                  ("vo2_max",           "mL/kg/min",      "qty"),
    "blood_oxygen_saturation":  ("spo2",              "%",              "qty"),
    "respiratory_rate":         ("respiratory_rate",  "breaths/min",    "qty"),
    "body_fat_percentage":      ("body_fat",          "%",              "qty"),
    "flights_climbed":          ("flights_climbed",   "count",          "qty"),
    "walking_running_distance": ("walking_distance",  "km",             "qty"),
    "cycling_distance":         ("cycling_distance",  "km",             "qty"),
}

WORKOUT_NAMES = {
    "Outdoor Cycling", "Outdoor Run", "Outdoor Walk",
    "Indoor Cycling", "Indoor Run", "Indoor Walk",
    "Functional Strength Training", "Run",
}


def _parse_date(date_str: str) -> datetime:
    """Parse '2022-07-20 00:00:00 +0100' into a timezone-aware datetime."""
    try:
        return datetime.strptime(date_str, "%Y-%m-%d %H:%M:%S %z")
    except ValueError:
        try:
            return datetime.strptime(date_str[:10], "%Y-%m-%d").replace(tzinfo=timezone.utc)
        except Exception:
            return None


def _get_value(entry: dict, field: str) -> float | None:
    if field == "qty_or_avg":
        v = entry.get("qty") or entry.get("Avg")
    else:
        v = entry.get(field)
    if v is None:
        return None
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def _load_existing(conn) -> set[tuple]:
    """Load (metric_type, date_str) already in DB to skip duplicates."""
    with conn.cursor() as cur:
        cur.execute("""
            SELECT metric_type, DATE(created_at)::text
            FROM health.metrics
            WHERE note = 'apple_health_import'
        """)
        return {(r[0], r[1]) for r in cur.fetchall()}


def _load_existing_workouts(conn) -> set[tuple]:
    with conn.cursor() as cur:
        cur.execute("""
            SELECT date::text, workout_type FROM health.workouts
            WHERE source = 'apple_health'
        """)
        return {(r[0], r[1]) for r in cur.fetchall()}


def _import_sleep(cur, entries: list, existing: set) -> tuple[int, int]:
    """
    Aggregate per-session sleep entries into nightly totals.
    Sessions are grouped by sleepEnd date (the morning you wake up).
    Prefer asleep+core+rem+deep; fall back to inBed if staging unavailable.
    """
    from collections import defaultdict
    nights: dict = defaultdict(lambda: {"asleep": 0.0, "inBed": 0.0, "dt": None})

    for entry in entries:
        end_str = entry.get("sleepEnd") or entry.get("date", "")
        dt = _parse_date(end_str)
        if not dt:
            continue
        night_key = dt.strftime("%Y-%m-%d")
        nights[night_key]["asleep"] += (
            entry.get("asleep", 0) or 0
            + entry.get("core", 0) or 0
            + entry.get("rem", 0) or 0
            + entry.get("deep", 0) or 0
        )
        nights[night_key]["inBed"] += entry.get("inBed", 0) or 0
        if nights[night_key]["dt"] is None:
            nights[night_key]["dt"] = dt

    inserted = skipped = 0
    for night_key, vals in nights.items():
        if ("sleep_hrs", night_key) in existing:
            skipped += 1
            continue
        # Use tracked sleep if available, otherwise in-bed
        hours = vals["asleep"] if vals["asleep"] > 0 else vals["inBed"]
        if hours <= 0:
            continue
        cur.execute("""
            INSERT INTO health.metrics
                (user_id, metric_type, value, unit, created_at, note)
            VALUES (1, 'sleep_hrs', %s, 'hrs', %s, 'apple_health_import')
        """, (round(hours, 3), vals["dt"]))
        existing.add(("sleep_hrs", night_key))
        inserted += 1

    return inserted, skipped


def import_metrics(conn, metrics: list, existing: set) -> tuple[int, int]:
    inserted = skipped = 0
    with conn.cursor() as cur:
        for metric in metrics:
            name = metric.get("name", "")
            file_unit = metric.get("units", "")

            # Sleep handled separately — needs per-night aggregation
            if name == "sleep_analysis":
                ins, skip = _import_sleep(cur, metric.get("data", []), existing)
                inserted += ins
                skipped += skip
                continue

            if name not in METRIC_MAP:
                continue
            db_type, db_unit, val_field = METRIC_MAP[name]
            unit = db_unit or file_unit or "?"

            for entry in metric.get("data", []):
                date_str = entry.get("date", "")
                dt = _parse_date(date_str)
                if not dt:
                    continue
                date_key = dt.strftime("%Y-%m-%d")

                if (db_type, date_key) in existing:
                    skipped += 1
                    continue

                value = _get_value(entry, val_field)
                if value is None:
                    continue

                cur.execute("""
                    INSERT INTO health.metrics
                        (user_id, metric_type, value, unit, created_at, note)
                    VALUES (1, %s, %s, %s, %s, 'apple_health_import')
                """, (db_type, round(value, 4), unit, dt))
                existing.add((db_type, date_key))
                inserted += 1

    conn.commit()
    return inserted, skipped


def import_workouts(conn, workouts: list, existing: set) -> tuple[int, int]:
    inserted = skipped = 0
    with conn.cursor() as cur:
        for w in workouts:
            wtype = w.get("name", "")
            if wtype not in WORKOUT_NAMES:
                continue

            start_str = w.get("start", "")
            dt = _parse_date(start_str)
            if not dt:
                continue
            date_key = dt.strftime("%Y-%m-%d")

            if (date_key, wtype) in existing:
                skipped += 1
                continue

            duration = w.get("duration")  # minutes (float)
            dist_raw = w.get("distance")  # {'qty': 1.79, 'units': 'km'} or float
            distance = dist_raw.get("qty") if isinstance(dist_raw, dict) else dist_raw

            # Heart rate: take avg from heartRateData if present
            hr_data = w.get("heartRateData", [])
            avg_hr = None
            if hr_data:
                hrs = [h.get("Avg") or h.get("qty") for h in hr_data if h.get("Avg") or h.get("qty")]
                if hrs:
                    avg_hr = round(sum(hrs) / len(hrs))

            cur.execute("""
                INSERT INTO health.workouts
                    (user_id, date, workout_type, duration_mins, distance_km,
                     heart_rate_avg, source, created_at)
                VALUES (1, %s, %s, %s, %s, %s, 'apple_health', %s)
            """, (
                dt.date(),
                wtype,
                int(duration) if duration else None,
                round(float(distance), 3) if distance else None,
                avg_hr,
                dt,
            ))
            existing.add((date_key, wtype))
            inserted += 1

    conn.commit()
    return inserted, skipped


def load_json(path: str) -> dict:
    """Load either a raw JSON or base64-wrapped tool-results file."""
    with open(path) as f:
        raw = f.read()
    # Try direct JSON first
    try:
        data = json.loads(raw)
        # Check if it's the base64 wrapper
        if "content" in data and isinstance(data["content"], str):
            log.info("Detected base64-wrapped file — decoding...")
            decoded = base64.b64decode(data["content"]).decode("utf-8", errors="replace")
            return json.loads(decoded)
        return data
    except json.JSONDecodeError:
        raise ValueError(f"Cannot parse file as JSON: {path}")


def main(path: str):
    log.info(f"Loading: {path}")
    data = load_json(path)

    top = data.get("data", data)
    metrics = top.get("metrics", [])
    workouts = top.get("workouts", [])

    log.info(f"Found {len(metrics)} metric types, {len(workouts)} workout entries")

    # Count total data points
    total_pts = sum(len(m.get("data", [])) for m in metrics)
    log.info(f"Total metric data points: {total_pts:,}")

    with get_conn() as conn:
        existing_metrics = _load_existing(conn)
        existing_workouts = _load_existing_workouts(conn)

        log.info(f"Already in DB: {len(existing_metrics)} metric-days, {len(existing_workouts)} workouts")
        log.info("Importing metrics...")

        m_ins = m_skip = 0
        for metric in metrics:
            ins, skip = import_metrics(conn, [metric], existing_metrics)
            m_ins += ins
            m_skip += skip
            if metric.get("name") in METRIC_MAP:
                log.info(f"  {metric['name']:35s} +{ins} inserted, {skip} skipped")

        log.info(f"Metrics done: {m_ins:,} inserted, {m_skip:,} skipped")

        log.info("Importing workouts...")
        w_ins, w_skip = import_workouts(conn, workouts, existing_workouts)
        log.info(f"Workouts done: {w_ins} inserted, {w_skip} skipped")

    log.info("Import complete.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        # Default: use the already-downloaded tool-results file
        default = Path("/home/szmyt/.claude/projects/-home-szmyt-server-services/265d67df-00c2-45a1-9815-7363d2bacfe8/tool-results/toolu_01GLhb55FG42WwDXfvNSjS38.txt")
        if default.exists():
            print(f"No path given — using downloaded file: {default}")
            main(str(default))
        else:
            print("Usage: python3 scripts/import_apple_health.py <path-to-json>")
            sys.exit(1)
    else:
        main(sys.argv[1])
