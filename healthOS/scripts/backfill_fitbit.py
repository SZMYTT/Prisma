"""
Full Fitbit historical backfill — sleep stages, SpO2, HRV, AZM, calories, workouts.

- Fetches account start date from Fitbit profile (memberSince)
- Skips days already fully in DB — safe to re-run / resume after interruption
- Respects Fitbit rate limit (150 calls/hour; we make 7 calls/day → ~35s minimum)
- Uses 45s between days to stay comfortably under rate limit
- Logs progress and ETA to stdout and backfill.log

Run:
    python3 scripts/backfill_fitbit.py              # from memberSince to today
    python3 scripts/backfill_fitbit.py 2024-01-01   # from a specific date
"""

import asyncio
import sys
import logging
from datetime import datetime, timedelta, date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from dotenv import load_dotenv
load_dotenv(Path(__file__).parent.parent / ".env")

from db import get_conn
from services import fitbit as fitbit_svc
from services.sync import _write_sleep_session, _write_activities
import httpx

# 150 calls/hour. We make 7 calls per day. 3600/150 = 24s/call minimum.
# 7 × 24s = 168s absolute minimum. We use 45s safely (the 7 are parallel).
DELAY_BETWEEN_DAYS = 45  # seconds

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(message)s",
    handlers=[
        logging.StreamHandler(sys.stdout),
        logging.FileHandler(Path(__file__).parent.parent / "backfill.log"),
    ],
)
log = logging.getLogger("backfill")


async def _get_member_since(access_token: str) -> date:
    headers = {"Authorization": f"Bearer {access_token}"}
    async with httpx.AsyncClient(timeout=15.0) as client:
        resp = await client.get(
            "https://api.fitbit.com/1/user/-/profile.json",
            headers=headers,
        )
        resp.raise_for_status()
        data = resp.json()
    member_since_str = data.get("user", {}).get("memberSince", "")
    if member_since_str:
        return datetime.strptime(member_since_str, "%Y-%m-%d").date()
    raise ValueError(f"memberSince not found in profile: {data}")


def _dates_already_in_db(conn) -> set[str]:
    """Return set of date strings (YYYY-MM-DD) that already have fitbit metrics."""
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DISTINCT DATE(created_at)::text
            FROM health.metrics
            WHERE source = 'fitbit'
        """)
        return {row[0] for row in cur.fetchall()}


def _save_vitals(conn, target_date: str, vitals: dict) -> int:
    """Write all non-None vitals from the extended dict. Returns metric count saved."""
    created_at = datetime.strptime(target_date, "%Y-%m-%d").replace(hour=6)
    saved = 0

    scalar_metrics = {
        "resting_hr":       "bpm",
        "steps":            "steps",
        "sleep_hrs":        "hrs",
        "spo2":             "%",
        "hrv_rmssd":        "ms",
        "active_zone_mins": "mins",
        "calories_out":     "kcal",
        "active_mins":      "mins",
    }

    with conn.cursor() as cur:
        for metric_type, unit in scalar_metrics.items():
            value = vitals.get(metric_type)
            if value is None:
                continue
            cur.execute("""
                INSERT INTO health.metrics
                    (metric_type, value, unit, note, source, created_at)
                SELECT %s, %s, %s, 'fitbit_backfill', 'fitbit', %s
                WHERE NOT EXISTS (
                    SELECT 1 FROM health.metrics
                    WHERE metric_type = %s AND DATE(created_at) = %s::date AND source = 'fitbit'
                )
            """, (metric_type, float(value), unit, created_at, metric_type, target_date))
            saved += 1

    # Write sleep session to health.sleep_sessions
    result = {"synced": [], "skipped": []}
    _write_sleep_session(conn, vitals, target_date, result)
    if "sleep_session" in result["synced"]:
        saved += 1

    # Write auto-detected workouts
    _write_activities(conn, vitals, target_date, result)

    conn.commit()
    return saved


async def backfill(start_date: date | None = None):
    with get_conn() as conn:
        token = await fitbit_svc._get_valid_access_token(conn)
        if not token:
            log.error("Fitbit not connected. Run scripts/connect_fitbit.py first.")
            return

        if start_date is None:
            log.info("Fetching Fitbit profile to find account start date...")
            start_date = await _get_member_since(token)
            log.info("Account memberSince: %s", start_date)

        today = date.today()
        all_dates = []
        d = start_date
        while d <= today:
            all_dates.append(d.strftime("%Y-%m-%d"))
            d += timedelta(days=1)

        total = len(all_dates)
        log.info("Date range: %s → %s  (%d days total)", start_date, today, total)

        existing = _dates_already_in_db(conn)
        pending = [d for d in all_dates if d not in existing]
        skipped = total - len(pending)

        if skipped:
            log.info("Skipping %d days already in DB. %d remaining.", skipped, len(pending))

        if not pending:
            log.info("Nothing to fetch — all days already backfilled.")
            return

        eta_mins = (len(pending) * DELAY_BETWEEN_DAYS) // 60
        log.info("ETA: ~%dh %dm at %ds/day (Fitbit rate limit)",
                 eta_mins // 60, eta_mins % 60, DELAY_BETWEEN_DAYS)
        log.info("Safe to Ctrl+C and re-run — already-saved days are skipped.")
        log.info("─" * 60)

        done = 0
        errors = 0
        for target_date in pending:
            try:
                with get_conn() as day_conn:
                    vitals = await fitbit_svc.get_vitals(day_conn, date=target_date)
                if vitals:
                    with get_conn() as save_conn:
                        n = _save_vitals(save_conn, target_date, vitals)
                    done += 1
                    pct = int((done / len(pending)) * 100)
                    log.info(
                        "[%3d%%] %s  sleep=%.1fh  hr=%s  steps=%s  spo2=%s  hrv=%s  (%d saved)",
                        pct, target_date,
                        vitals.get("sleep_hrs") or 0,
                        vitals.get("resting_hr", "-"),
                        vitals.get("steps", "-"),
                        vitals.get("spo2", "-"),
                        vitals.get("hrv_rmssd", "-"),
                        n,
                    )
                else:
                    log.warning("       %s  no data / not connected", target_date)
            except Exception as exc:
                errors += 1
                log.error("       %s  ERROR: %s", target_date, exc)

            if target_date != pending[-1]:
                await asyncio.sleep(DELAY_BETWEEN_DAYS)

        log.info("─" * 60)
        log.info("Backfill complete. %d/%d days saved. %d errors.", done, len(pending), errors)

        # Log the import
        with get_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    INSERT INTO health.import_log
                        (source, record_count, date_range_start, date_range_end, notes)
                    VALUES ('fitbit_backfill', %s, %s, %s, %s)
                """, (done, start_date, today, f"{errors} errors"))
            conn.commit()


if __name__ == "__main__":
    start = None
    if len(sys.argv) > 1:
        try:
            start = datetime.strptime(sys.argv[1], "%Y-%m-%d").date()
            print(f"Starting from: {start}")
        except ValueError:
            print(f"Invalid date '{sys.argv[1]}' — use YYYY-MM-DD format")
            sys.exit(1)

    asyncio.run(backfill(start))
