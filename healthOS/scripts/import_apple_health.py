"""
Apple Health data importer.

Supports two export formats:
  1. Native Apple Health XML export (iPhone → Health → Export All Health Data → export.xml / export.zip)
  2. Health Auto Export app JSON (HealthAutoExport-*.json)

The format is auto-detected. Pass a .zip, .xml, or .json file.

Usage:
    python3 scripts/import_apple_health.py export.zip        # native Apple Health zip
    python3 scripts/import_apple_health.py export.xml        # native Apple Health XML
    python3 scripts/import_apple_health.py HealthAutoExport-2023.json

HealthKit record types imported:
    HKQuantityTypeIdentifierStepCount             → steps          (count)
    HKQuantityTypeIdentifierRestingHeartRate      → resting_hr     (bpm)
    HKQuantityTypeIdentifierHeartRate             → heart_rate_avg (bpm, daily avg)
    HKQuantityTypeIdentifierHeartRateVariabilitySDNN → hrv         (ms, daily avg)
    HKQuantityTypeIdentifierBodyMass              → weight         (kg)
    HKCategoryTypeIdentifierSleepAnalysis         → sleep_hrs      (hrs, nightly total)
    HKQuantityTypeIdentifierActiveEnergyBurned    → active_energy  (kcal, daily total)
    HKQuantityTypeIdentifierBasalEnergyBurned     → basal_energy   (kcal, daily total)
    HKQuantityTypeIdentifierVO2Max                → vo2_max        (mL/kg/min)
    HKQuantityTypeIdentifierOxygenSaturation      → spo2           (%, daily avg)
    HKQuantityTypeIdentifierRespiratoryRate       → respiratory_rate (breaths/min)
    HKQuantityTypeIdentifierBodyFatPercentage     → body_fat       (%)
    HKQuantityTypeIdentifierFlightsClimbed        → flights_climbed (count)
    HKQuantityTypeIdentifierDistanceWalkingRunning→ walking_distance (km)
    HKQuantityTypeIdentifierDistanceCycling       → cycling_distance (km)
    Workouts                                      → health.workouts
"""

import base64
import json
import logging
import sys
import xml.etree.ElementTree as ET
import zipfile
from collections import defaultdict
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

# ── HealthKit type → (db_metric_type, db_unit, aggregation) ──────────────────
# aggregation: 'sum' | 'avg' | 'last'
HK_TYPE_MAP = {
    "HKQuantityTypeIdentifierStepCount":             ("steps",             "count",      "sum"),
    "HKQuantityTypeIdentifierRestingHeartRate":      ("resting_hr",        "bpm",        "avg"),
    "HKQuantityTypeIdentifierHeartRate":             ("heart_rate_avg",    "bpm",        "avg"),
    "HKQuantityTypeIdentifierHeartRateVariabilitySDNN": ("hrv_rmssd",      "ms",         "avg"),
    "HKQuantityTypeIdentifierBodyMass":              ("weight",            "kg",         "last"),
    "HKQuantityTypeIdentifierActiveEnergyBurned":    ("active_energy",     "kcal",       "sum"),
    "HKQuantityTypeIdentifierBasalEnergyBurned":     ("basal_energy",      "kcal",       "sum"),
    "HKQuantityTypeIdentifierVO2Max":                ("vo2_max",           "mL/kg/min",  "last"),
    "HKQuantityTypeIdentifierOxygenSaturation":      ("spo2",              "%",          "avg"),
    "HKQuantityTypeIdentifierRespiratoryRate":       ("respiratory_rate",  "breaths/min","avg"),
    "HKQuantityTypeIdentifierBodyFatPercentage":     ("body_fat",          "%",          "last"),
    "HKQuantityTypeIdentifierFlightsClimbed":        ("flights_climbed",   "count",      "sum"),
    "HKQuantityTypeIdentifierDistanceWalkingRunning":("walking_distance",  "km",         "sum"),
    "HKQuantityTypeIdentifierDistanceCycling":       ("cycling_distance",  "km",         "sum"),
}

# Sleep value integers in the XML
_SLEEP_ASLEEP = {0, 3, 4, 5}   # Asleep, Core, REM, Deep
_SLEEP_INBED  = {1}             # InBed

# HKWorkoutActivityType → display name
HK_WORKOUT_MAP = {
    "HKWorkoutActivityTypeRunning":                "Run",
    "HKWorkoutActivityTypeWalking":                "Walk",
    "HKWorkoutActivityTypeCycling":                "Cycle",
    "HKWorkoutActivityTypeSwimming":               "Swim",
    "HKWorkoutActivityTypeFunctionalStrengthTraining": "Strength Training",
    "HKWorkoutActivityTypeTraditionalStrengthTraining": "Strength Training",
    "HKWorkoutActivityTypeHighIntensityIntervalTraining": "HIIT",
    "HKWorkoutActivityTypeYoga":                   "Yoga",
    "HKWorkoutActivityTypePilates":                "Pilates",
    "HKWorkoutActivityTypeHiking":                 "Hike",
    "HKWorkoutActivityTypeElliptical":             "Elliptical",
    "HKWorkoutActivityTypeRowing":                 "Row",
    "HKWorkoutActivityTypeCrossTraining":          "Cross Training",
    "HKWorkoutActivityTypeMixedCardio":            "Cardio",
    "HKWorkoutActivityTypeOther":                  "Other",
}

# Health Auto Export JSON metric name → (db_type, db_unit, value_field)
JSON_METRIC_MAP = {
    "step_count":               ("steps",             "count",      "qty"),
    "resting_heart_rate":       ("resting_hr",        "bpm",        "qty"),
    "heart_rate":               ("heart_rate_avg",    "bpm",        "qty_or_avg"),
    "heart_rate_variability":   ("hrv_rmssd",         "ms",         "qty"),
    "weight_body_mass":         ("weight",            "kg",         "qty"),
    "sleep_analysis":           ("sleep_hrs",         "hrs",        "qty"),
    "active_energy":            ("active_energy",     None,         "qty"),
    "basal_energy_burned":      ("basal_energy",      None,         "qty"),
    "vo2_max":                  ("vo2_max",           "mL/kg/min",  "qty"),
    "blood_oxygen_saturation":  ("spo2",              "%",          "qty"),
    "respiratory_rate":         ("respiratory_rate",  "breaths/min","qty"),
    "body_fat_percentage":      ("body_fat",          "%",          "qty"),
    "flights_climbed":          ("flights_climbed",   "count",      "qty"),
    "walking_running_distance": ("walking_distance",  "km",         "qty"),
    "cycling_distance":         ("cycling_distance",  "km",         "qty"),
}


# ── Date parsing ──────────────────────────────────────────────────────────────

def _parse_dt(s: str) -> datetime | None:
    for fmt in ("%Y-%m-%d %H:%M:%S %z", "%Y-%m-%dT%H:%M:%S%z", "%Y-%m-%d"):
        try:
            dt = datetime.strptime(s[:len(fmt) + 6], fmt)
            if dt.tzinfo is None:
                dt = dt.replace(tzinfo=timezone.utc)
            return dt
        except ValueError:
            continue
    return None


# ── DB helpers ────────────────────────────────────────────────────────────────

def _load_existing_metrics(conn) -> set[tuple]:
    with conn.cursor() as cur:
        cur.execute("""
            SELECT metric_type, DATE(created_at)::text
            FROM health.metrics WHERE source = 'apple_health'
        """)
        return {(r[0], r[1]) for r in cur.fetchall()}


def _load_existing_workouts(conn) -> set[tuple]:
    with conn.cursor() as cur:
        cur.execute("""
            SELECT date::text, workout_type FROM health.workouts
            WHERE source = 'apple_health'
        """)
        return {(r[0], r[1]) for r in cur.fetchall()}


def _bulk_insert_metrics(conn, rows: list, existing: set) -> tuple[int, int]:
    """Insert (metric_type, value, unit, created_at) rows, skipping already-present."""
    inserted = skipped = 0
    with conn.cursor() as cur:
        for metric_type, value, unit, created_at in rows:
            date_key = created_at.strftime("%Y-%m-%d")
            if (metric_type, date_key) in existing:
                skipped += 1
                continue
            cur.execute("""
                INSERT INTO health.metrics
                    (user_id, metric_type, value, unit, created_at, note, source)
                VALUES (1, %s, %s, %s, %s, 'apple_health_import', 'apple_health')
            """, (metric_type, round(float(value), 4), unit, created_at))
            existing.add((metric_type, date_key))
            inserted += 1
    conn.commit()
    return inserted, skipped


# ═════════════════════════════════════════════════════════════════════════════
#  Format 1: Native Apple Health XML
# ═════════════════════════════════════════════════════════════════════════════

def import_xml(xml_path: Path, conn) -> dict:
    log.info("Parsing Apple Health XML (streaming)...")
    existing_m = _load_existing_metrics(conn)
    existing_w = _load_existing_workouts(conn)

    # Buckets: {metric_type: {date_str: [values]}}
    daily: dict = defaultdict(lambda: defaultdict(list))
    # Sleep: {date_str: {asleep_hrs, inbed_hrs}}
    sleep: dict = defaultdict(lambda: {"asleep": 0.0, "inbed": 0.0, "dt": None})
    # Workouts to insert
    workouts: list = []

    record_count = 0
    for _event, elem in ET.iterparse(str(xml_path), events=("end",)):
        tag = elem.tag

        if tag == "Record":
            hk_type = elem.get("type", "")
            val_str  = elem.get("value", "")
            start_str = elem.get("startDate", "")
            end_str   = elem.get("endDate", start_str)

            if hk_type == "HKCategoryTypeIdentifierSleepAnalysis":
                dt_start = _parse_dt(start_str)
                dt_end   = _parse_dt(end_str)
                if dt_start and dt_end:
                    hrs = (dt_end - dt_start).total_seconds() / 3600
                    try:
                        val_int = int(val_str)
                    except ValueError:
                        val_int = -1
                    # Group by the morning (end date)
                    night_key = dt_end.strftime("%Y-%m-%d")
                    if sleep[night_key]["dt"] is None:
                        sleep[night_key]["dt"] = dt_end
                    if val_int in _SLEEP_ASLEEP:
                        sleep[night_key]["asleep"] += hrs
                    elif val_int in _SLEEP_INBED:
                        sleep[night_key]["inbed"] += hrs

            elif hk_type in HK_TYPE_MAP:
                dt = _parse_dt(start_str)
                if dt and val_str:
                    try:
                        daily[hk_type][dt.strftime("%Y-%m-%d")].append(
                            (float(val_str), dt)
                        )
                    except ValueError:
                        pass

            record_count += 1
            if record_count % 50_000 == 0:
                log.info("  Parsed %s records...", f"{record_count:,}")
            elem.clear()

        elif tag == "Workout":
            activity_type = elem.get("activityType", "")
            display_name = HK_WORKOUT_MAP.get(activity_type, activity_type.replace("HKWorkoutActivityType", ""))
            start_str = elem.get("startDate", "")
            dt = _parse_dt(start_str)
            if dt:
                dur_val  = elem.get("duration")
                dur_unit = elem.get("durationUnit", "min")
                dur_mins = float(dur_val) if dur_val else None
                if dur_unit == "s":
                    dur_mins = dur_mins / 60 if dur_mins else None

                # Total distance from WorkoutStatistics if available
                dist_km = None
                hr_avg  = None
                for stat in elem.findall("WorkoutStatistics"):
                    stype = stat.get("type", "")
                    if "Distance" in stype:
                        q = stat.get("sum") or stat.get("average")
                        u = stat.get("unit", "km")
                        if q:
                            d = float(q)
                            dist_km = d / 1000 if u in ("m", "M") else d
                    elif "HeartRate" in stype:
                        q = stat.get("average")
                        if q:
                            hr_avg = int(float(q))

                workouts.append({
                    "type": display_name,
                    "date": dt.date(),
                    "dt":   dt,
                    "duration_mins": int(dur_mins) if dur_mins else None,
                    "distance_km":   round(dist_km, 3) if dist_km else None,
                    "hr_avg":        hr_avg,
                })
            elem.clear()

    log.info("Parsed %s records total", f"{record_count:,}")

    # ── Aggregate daily values and insert metrics ────────────────────────────
    rows = []
    for hk_type, date_vals in daily.items():
        db_type, db_unit, agg = HK_TYPE_MAP[hk_type]
        for date_str, vals_with_dt in date_vals.items():
            nums = [v for v, _ in vals_with_dt]
            representative_dt = vals_with_dt[0][1]
            if agg == "sum":
                v = sum(nums)
            elif agg == "avg":
                v = sum(nums) / len(nums)
            else:  # last
                v = nums[-1]
            rows.append((db_type, v, db_unit, representative_dt))

    # ── Sleep ────────────────────────────────────────────────────────────────
    for night_key, vals in sleep.items():
        hrs = vals["asleep"] if vals["asleep"] > 0 else vals["inbed"]
        if hrs > 0 and vals["dt"]:
            rows.append(("sleep_hrs", hrs, "hrs", vals["dt"]))

    m_ins, m_skip = _bulk_insert_metrics(conn, rows, existing_m)

    # ── Workouts ─────────────────────────────────────────────────────────────
    w_ins = w_skip = 0
    with conn.cursor() as cur:
        for w in workouts:
            key = (str(w["date"]), w["type"])
            if key in existing_w:
                w_skip += 1
                continue
            cur.execute("""
                INSERT INTO health.workouts
                    (user_id, date, workout_type, duration_mins, distance_km,
                     heart_rate_avg, source, created_at)
                VALUES (1, %s, %s, %s, %s, %s, 'apple_health', %s)
            """, (w["date"], w["type"], w["duration_mins"],
                  w["distance_km"], w["hr_avg"], w["dt"]))
            existing_w.add(key)
            w_ins += 1
    conn.commit()

    return {
        "records_parsed": record_count,
        "metrics_inserted": m_ins,
        "metrics_skipped": m_skip,
        "workouts_inserted": w_ins,
        "workouts_skipped": w_skip,
    }


# ═════════════════════════════════════════════════════════════════════════════
#  Format 2: Health Auto Export JSON
# ═════════════════════════════════════════════════════════════════════════════

def _parse_date_json(s: str) -> datetime | None:
    return _parse_dt(s)


def _get_json_value(entry: dict, field: str) -> float | None:
    v = entry.get("qty") if field == "qty_or_avg" else entry.get(field)
    if v is None and field == "qty_or_avg":
        v = entry.get("Avg")
    try:
        return float(v) if v is not None else None
    except (TypeError, ValueError):
        return None


def _import_sleep_json(cur, entries: list, existing: set) -> tuple[int, int]:
    nights: dict = defaultdict(lambda: {"asleep": 0.0, "inBed": 0.0, "dt": None})
    for entry in entries:
        end_str = entry.get("sleepEnd") or entry.get("date", "")
        dt = _parse_date_json(end_str)
        if not dt:
            continue
        night_key = dt.strftime("%Y-%m-%d")
        asleep_hrs = (entry.get("asleep", 0) or 0) + \
                     (entry.get("core", 0) or 0) + \
                     (entry.get("rem", 0) or 0) + \
                     (entry.get("deep", 0) or 0)
        nights[night_key]["asleep"] += asleep_hrs
        nights[night_key]["inBed"]  += (entry.get("inBed", 0) or 0)
        if nights[night_key]["dt"] is None:
            nights[night_key]["dt"] = dt

    inserted = skipped = 0
    for night_key, vals in nights.items():
        if ("sleep_hrs", night_key) in existing:
            skipped += 1
            continue
        hrs = vals["asleep"] if vals["asleep"] > 0 else vals["inBed"]
        if hrs <= 0 or not vals["dt"]:
            continue
        cur.execute("""
            INSERT INTO health.metrics
                (user_id, metric_type, value, unit, created_at, note, source)
            VALUES (1, 'sleep_hrs', %s, 'hrs', %s, 'apple_health_import', 'apple_health')
        """, (round(hrs, 3), vals["dt"]))
        existing.add(("sleep_hrs", night_key))
        inserted += 1
    return inserted, skipped


def import_json_metrics(conn, metrics: list, workouts_raw: list, existing_m: set, existing_w: set) -> dict:
    m_ins = m_skip = 0
    with conn.cursor() as cur:
        for metric in metrics:
            name = metric.get("name", "")
            file_unit = metric.get("units", "")

            if name == "sleep_analysis":
                ins, skip = _import_sleep_json(cur, metric.get("data", []), existing_m)
                m_ins += ins
                m_skip += skip
                log.info("  %-35s +%d inserted, %d skipped", name, ins, skip)
                continue

            if name not in JSON_METRIC_MAP:
                continue

            db_type, db_unit, val_field = JSON_METRIC_MAP[name]
            unit = db_unit or file_unit or "?"
            ins = skip = 0

            for entry in metric.get("data", []):
                date_str = entry.get("date", "")
                dt = _parse_date_json(date_str)
                if not dt:
                    continue
                date_key = dt.strftime("%Y-%m-%d")
                if (db_type, date_key) in existing_m:
                    skip += 1
                    continue
                value = _get_json_value(entry, val_field)
                if value is None:
                    continue
                cur.execute("""
                    INSERT INTO health.metrics
                        (user_id, metric_type, value, unit, created_at, note, source)
                    VALUES (1, %s, %s, %s, %s, 'apple_health_import', 'apple_health')
                """, (db_type, round(value, 4), unit, dt))
                existing_m.add((db_type, date_key))
                ins += 1

            m_ins += ins
            m_skip += skip
            log.info("  %-35s +%d inserted, %d skipped", name, ins, skip)

    conn.commit()

    # Workouts
    w_ins = w_skip = 0
    with conn.cursor() as cur:
        for w in workouts_raw:
            wtype = w.get("name", "")
            start_str = w.get("start", "")
            dt = _parse_date_json(start_str)
            if not dt:
                continue
            date_key = dt.strftime("%Y-%m-%d")
            if (date_key, wtype) in existing_w:
                w_skip += 1
                continue
            duration = w.get("duration")
            dist_raw = w.get("distance")
            distance = dist_raw.get("qty") if isinstance(dist_raw, dict) else dist_raw
            hr_data = w.get("heartRateData", [])
            avg_hr = None
            if hr_data:
                hrs = [h.get("Avg") or h.get("qty") for h in hr_data if h.get("Avg") or h.get("qty")]
                if hrs:
                    avg_hr = round(sum(float(h) for h in hrs) / len(hrs))
            cur.execute("""
                INSERT INTO health.workouts
                    (user_id, date, workout_type, duration_mins, distance_km,
                     heart_rate_avg, source, created_at)
                VALUES (1, %s, %s, %s, %s, %s, 'apple_health', %s)
            """, (dt.date(), wtype, int(duration) if duration else None,
                  round(float(distance), 3) if distance else None, avg_hr, dt))
            existing_w.add((date_key, wtype))
            w_ins += 1
    conn.commit()

    return {
        "metrics_inserted": m_ins,
        "metrics_skipped": m_skip,
        "workouts_inserted": w_ins,
        "workouts_skipped": w_skip,
    }


# ═════════════════════════════════════════════════════════════════════════════
#  Entry point
# ═════════════════════════════════════════════════════════════════════════════

def main(path_str: str):
    path = Path(path_str)
    log.info("Loading: %s", path)

    with get_conn() as conn:
        # ── Detect format ────────────────────────────────────────────────────
        if path.suffix == ".zip":
            log.info("Detected ZIP — extracting Apple Health export.xml")
            with zipfile.ZipFile(path) as zf:
                xml_names = [n for n in zf.namelist() if n.endswith("export.xml")]
                if not xml_names:
                    log.error("No export.xml found in ZIP")
                    sys.exit(1)
                xml_path = Path("/tmp/apple_health_export.xml")
                with zf.open(xml_names[0]) as src, open(xml_path, "wb") as dst:
                    dst.write(src.read())
            stats = import_xml(xml_path, conn)

        elif path.suffix == ".xml":
            stats = import_xml(path, conn)

        elif path.suffix == ".json" or path.suffix == ".txt":
            with open(path) as f:
                raw = f.read()
            data = json.loads(raw)
            # Unwrap base64-encoded tool-results wrapper if present
            if "content" in data and isinstance(data.get("content"), str):
                log.info("Unwrapping base64-encoded file")
                data = json.loads(base64.b64decode(data["content"]).decode("utf-8", errors="replace"))
            top = data.get("data", data)
            metrics_list = top.get("metrics", [])
            workouts_raw = top.get("workouts", [])
            log.info("Found %d metric types, %d workout entries",
                     len(metrics_list), len(workouts_raw))

            existing_m = _load_existing_metrics(conn)
            existing_w = _load_existing_workouts(conn)
            stats = import_json_metrics(conn, metrics_list, workouts_raw, existing_m, existing_w)

        else:
            log.error("Unknown file format: %s (expected .zip, .xml, or .json)", path.suffix)
            sys.exit(1)

        # ── Log the import ───────────────────────────────────────────────────
        with conn.cursor() as cur:
            cur.execute("""
                INSERT INTO health.import_log
                    (source, record_count, notes)
                VALUES ('apple_health', %s, %s)
            """, (
                stats.get("metrics_inserted", 0) + stats.get("workouts_inserted", 0),
                str(stats),
            ))
        conn.commit()

    log.info("Import complete: %s", stats)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 scripts/import_apple_health.py <export.zip|export.xml|HealthAutoExport.json>")
        sys.exit(1)
    main(sys.argv[1])
