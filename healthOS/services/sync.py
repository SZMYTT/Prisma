"""Daily Fitbit vitals sync — writes to health.metrics, health.sleep_sessions, health.workouts."""

import logging
from datetime import date

logger = logging.getLogger(__name__)

# Simple scalar metrics written to health.metrics
_SCALAR_METRICS = {
    "resting_hr":      ("resting_hr",     "bpm"),
    "steps":           ("steps",          "steps"),
    "sleep_hrs":       ("sleep_hrs",      "hrs"),
    "spo2":            ("spo2",           "%"),
    "hrv_rmssd":       ("hrv_rmssd",      "ms"),
    "active_zone_mins":("active_zone_mins","mins"),
    "calories_out":    ("calories_out",   "kcal"),
    "active_mins":     ("active_mins",    "mins"),
}


async def sync_vitals_today() -> dict:
    """
    Fetch today's Fitbit data and write to DB.
    Called by APScheduler at 04:00 daily and manually via API.
    Returns { synced: [...], skipped: [...], error: str|None }
    """
    from db import get_conn
    from services.fitbit import get_vitals, is_configured

    if not is_configured():
        logger.info("[SYNC] Fitbit not configured — skipping")
        return {"synced": [], "skipped": [], "error": "Fitbit not configured"}

    today = date.today().isoformat()
    result = {"synced": [], "skipped": [], "error": None}

    try:
        with get_conn() as conn:
            vitals = await get_vitals(conn, date=today)
    except Exception as exc:
        logger.error("[SYNC] get_vitals failed: %s", exc, exc_info=True)
        return {"synced": [], "skipped": [], "error": str(exc)}

    if vitals is None:
        return {"synced": [], "skipped": [], "error": "Not connected to Fitbit"}

    with get_conn() as conn:
        _write_scalar_metrics(conn, vitals, today, result)
        _write_sleep_session(conn, vitals, today, result)
        _write_activities(conn, vitals, today, result)

    return result


def _write_scalar_metrics(conn, vitals: dict, today: str, result: dict) -> None:
    with conn.cursor() as cur:
        for metric_type, (vkey, unit) in _SCALAR_METRICS.items():
            value = vitals.get(vkey)
            if value is None:
                result["skipped"].append(metric_type)
                continue
            cur.execute("""
                INSERT INTO health.metrics (metric_type, value, unit, note, source)
                SELECT %s, %s, %s, 'fitbit-auto', 'fitbit'
                WHERE NOT EXISTS (
                    SELECT 1 FROM health.metrics
                    WHERE metric_type = %s
                    AND DATE(created_at) = %s::date
                    AND source = 'fitbit'
                )
            """, (metric_type, float(value), unit, metric_type, today))
            result["synced"].append(metric_type)
            logger.info("[SYNC] %s = %.2f %s", metric_type, float(value), unit)


def _write_sleep_session(conn, vitals: dict, today: str, result: dict) -> None:
    sleep_hrs = vitals.get("sleep_hrs")
    if not sleep_hrs:
        return

    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO health.sleep_sessions
                (user_id, date, start_time, end_time, duration_mins, efficiency,
                 deep_mins, light_mins, rem_mins, awake_mins, sleep_score, source)
            VALUES (1, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, 'fitbit')
            ON CONFLICT (user_id, date, source) DO UPDATE SET
                start_time   = EXCLUDED.start_time,
                end_time     = EXCLUDED.end_time,
                duration_mins= EXCLUDED.duration_mins,
                efficiency   = EXCLUDED.efficiency,
                deep_mins    = EXCLUDED.deep_mins,
                light_mins   = EXCLUDED.light_mins,
                rem_mins     = EXCLUDED.rem_mins,
                awake_mins   = EXCLUDED.awake_mins,
                sleep_score  = EXCLUDED.sleep_score
        """, (
            today,
            vitals.get("sleep_start_time"),
            vitals.get("sleep_end_time"),
            vitals.get("sleep_duration_mins"),
            vitals.get("sleep_efficiency"),
            vitals.get("sleep_deep_mins"),
            vitals.get("sleep_light_mins"),
            vitals.get("sleep_rem_mins"),
            vitals.get("sleep_awake_mins"),
            vitals.get("sleep_score"),
        ))
    result["synced"].append("sleep_session")
    logger.info("[SYNC] sleep session written for %s", today)


def _write_activities(conn, vitals: dict, today: str, result: dict) -> None:
    activities = vitals.get("activities", [])
    if not activities:
        return

    with conn.cursor() as cur:
        for act in activities:
            workout_type = act.get("name", "Activity")
            dur = act.get("duration")
            duration_mins = round(dur / 60000) if dur else None  # Fitbit gives ms
            distance = act.get("distance")
            calories = act.get("calories")
            hr_avg = act.get("averageHeartRate")
            log_id = act.get("logId")

            cur.execute("""
                INSERT INTO health.workouts
                    (user_id, date, workout_type, duration_mins, distance_km,
                     calories, heart_rate_avg, notes, source)
                SELECT 1, %s, %s, %s, %s, %s, %s, %s, 'fitbit'
                WHERE NOT EXISTS (
                    SELECT 1 FROM health.workouts
                    WHERE date = %s AND source = 'fitbit'
                    AND notes = %s
                )
            """, (
                today, workout_type, duration_mins, distance, calories, hr_avg,
                f"fitbit-log-{log_id}",
                today, f"fitbit-log-{log_id}",
            ))
    result["synced"].append(f"activities({len(activities)})")
    logger.info("[SYNC] %d activity/activities written for %s", len(activities), today)
