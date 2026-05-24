"""
Full Fitbit historical backfill.

- Fetches account start date from Fitbit profile (memberSince)
- Skips days already in the DB — safe to re-run / resume after interruption
- Respects Fitbit rate limit (150 calls/hour, 3 per day → 75s between days)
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
import httpx

# ── Rate limit ────────────────────────────────────────────────
# 150 calls/hour max. We make 3 concurrent calls per day.
# 3600s / 150 = 24s/call minimum. 3 calls = 72s minimum per day.
# We use 75s to stay safely under the limit.
DELAY_BETWEEN_DAYS = 75  # seconds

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
    """Fetch the Fitbit account creation date from the profile endpoint."""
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
    """Return set of date strings (YYYY-MM-DD) that already have ANY metric."""
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DISTINCT DATE(created_at)::text
            FROM health.metrics
            WHERE note IN ('fitbit_backfill', 'fitbit-auto')
        """)
        return {row[0] for row in cur.fetchall()}


def _save_vitals(conn, target_date: str, vitals: dict) -> int:
    """Insert vitals that are not None. Returns count of metrics saved."""
    date_obj = datetime.strptime(target_date, "%Y-%m-%d")
    saved = 0
    with conn.cursor() as cur:
        for metric, unit in [
            ("sleep_hrs",  "hours"),
            ("resting_hr", "bpm"),
            ("steps",      "count"),
        ]:
            if vitals.get(metric) is not None:
                cur.execute("""
                    INSERT INTO health.metrics (metric_type, value, unit, created_at, note)
                    VALUES (%s, %s, %s, %s, 'fitbit_backfill')
                """, (metric, vitals[metric], unit, date_obj))
                saved += 1
    conn.commit()
    return saved


async def backfill(start_date: date | None = None):
    with get_conn() as conn:
        token = await fitbit_svc._get_valid_access_token(conn)
        if not token:
            log.error("Fitbit not connected. Run scripts/connect_fitbit.py first.")
            return

        # Determine start date
        if start_date is None:
            log.info("Fetching Fitbit profile to find account start date...")
            start_date = await _get_member_since(token)
            log.info(f"Account memberSince: {start_date}")

        today = date.today()
        all_dates = []
        d = start_date
        while d <= today:
            all_dates.append(d.strftime("%Y-%m-%d"))
            d += timedelta(days=1)

        total = len(all_dates)
        log.info(f"Date range: {start_date} → {today}  ({total} days total)")

        # Skip days already in the DB
        existing = _dates_already_in_db(conn)
        pending = [d for d in all_dates if d not in existing]
        skipped = total - len(pending)

        if skipped:
            log.info(f"Skipping {skipped} days already in DB. {len(pending)} remaining.")

        if not pending:
            log.info("Nothing to fetch — all days already backfilled.")
            return

        eta_mins = (len(pending) * DELAY_BETWEEN_DAYS) // 60
        eta_hrs  = eta_mins // 60
        eta_rem  = eta_mins % 60
        log.info(f"ETA: ~{eta_hrs}h {eta_rem}m at {DELAY_BETWEEN_DAYS}s/day (Fitbit rate limit)")
        log.info("Safe to Ctrl+C and re-run — already-saved days are skipped.")
        log.info("─" * 60)

        done = 0
        for target_date in pending:
            vitals = await fitbit_svc.get_vitals(conn, date=target_date)
            if vitals:
                n = _save_vitals(conn, target_date, vitals)
                done += 1
                pct = int((done / len(pending)) * 100)
                log.info(
                    f"[{pct:3d}%] {target_date}  "
                    f"sleep={vitals.get('sleep_hrs')}h  "
                    f"hr={vitals.get('resting_hr')}bpm  "
                    f"steps={vitals.get('steps')}  "
                    f"({n} metrics saved)"
                )
            else:
                log.warning(f"       {target_date}  no data / fetch failed")

            if target_date != pending[-1]:
                await asyncio.sleep(DELAY_BETWEEN_DAYS)

        log.info("─" * 60)
        log.info(f"Backfill complete. {done}/{len(pending)} days saved.")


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
