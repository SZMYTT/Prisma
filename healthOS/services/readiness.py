"""
Readiness Score engine — composite 0-100 daily score.

Combines:
  - Sleep quality (efficiency + duration + HRV trend)
  - Resting HR trend vs 30-day baseline
  - HRV trend (higher = more recovered)
  - Strength training fatigue (volume × frequency, RIR-weighted)

Higher = more recovered and ready to train hard.
Score < 50 → recommend recovery/deload.
Score 50-70 → moderate training.
Score 70+ → ready for peak effort.
"""

import logging
from datetime import date, timedelta
from typing import Optional

logger = logging.getLogger(__name__)

# Factor weights (must sum to 1.0)
_WEIGHTS = {
    "sleep":    0.35,
    "hr":       0.25,
    "hrv":      0.20,
    "strength": 0.20,
}


def calculate_readiness(conn, target_date: Optional[date] = None) -> dict:
    """
    Calculate readiness score for target_date (default: today).
    Writes result to health.readiness_scores and health.metrics.
    Returns the score dict.
    """
    if target_date is None:
        target_date = date.today()

    sleep_factor    = _score_sleep(conn, target_date)
    hr_factor       = _score_hr(conn, target_date)
    hrv_factor      = _score_hrv(conn, target_date)
    strength_factor = _score_strength_fatigue(conn, target_date)

    composite = (
        sleep_factor    * _WEIGHTS["sleep"]    +
        hr_factor       * _WEIGHTS["hr"]       +
        hrv_factor      * _WEIGHTS["hrv"]      +
        strength_factor * _WEIGHTS["strength"]
    )
    score = max(0, min(100, round(composite)))

    logger.info(
        "[READINESS] %s → %d  (sleep=%d hr=%d hrv=%d strength=%d)",
        target_date, score, sleep_factor, hr_factor, hrv_factor, strength_factor,
    )

    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO health.readiness_scores
                (user_id, date, score, sleep_factor, hr_factor, hrv_factor, strength_fatigue_factor)
            VALUES (1, %s, %s, %s, %s, %s, %s)
            ON CONFLICT (user_id, date) DO UPDATE SET
                score                   = EXCLUDED.score,
                sleep_factor            = EXCLUDED.sleep_factor,
                hr_factor               = EXCLUDED.hr_factor,
                hrv_factor              = EXCLUDED.hrv_factor,
                strength_fatigue_factor = EXCLUDED.strength_fatigue_factor
        """, (target_date, score, sleep_factor, hr_factor, hrv_factor, strength_factor))

        # Also mirror to health.metrics for dashboard charts
        cur.execute("""
            INSERT INTO health.metrics (user_id, metric_type, value, unit, note, source)
            SELECT 1, 'readiness', %s, 'score', 'computed', 'system'
            WHERE NOT EXISTS (
                SELECT 1 FROM health.metrics
                WHERE metric_type = 'readiness' AND DATE(created_at) = %s AND source = 'system'
            )
        """, (score, target_date))

    return {
        "date":             str(target_date),
        "score":            score,
        "sleep_factor":     sleep_factor,
        "hr_factor":        hr_factor,
        "hrv_factor":       hrv_factor,
        "strength_factor":  strength_factor,
    }


# ── Factor scorers ─────────────────────────────────────────────────────────────

def _score_sleep(conn, target_date: date) -> int:
    """
    Score based on sleep session data for the night before target_date.
    Uses sleep efficiency + duration. Returns 0-100.
    """
    check_date = target_date - timedelta(days=1)
    with conn.cursor() as cur:
        # Prefer sleep_sessions (has stages + efficiency)
        cur.execute("""
            SELECT efficiency, duration_mins, sleep_score
            FROM health.sleep_sessions
            WHERE user_id = 1 AND date = %s
            LIMIT 1
        """, (check_date,))
        row = cur.fetchone()

    if row:
        efficiency, duration_mins, sleep_score = row
        if sleep_score:
            return min(100, int(sleep_score))

        # Compute from efficiency + duration
        eff_score  = min(100, int((efficiency or 80) * 1.1))
        dur_hrs    = (duration_mins or 420) / 60
        dur_score  = _duration_to_score(dur_hrs)
        return round((eff_score * 0.5) + (dur_score * 0.5))

    # Fall back to metric
    with conn.cursor() as cur:
        cur.execute("""
            SELECT value FROM health.metrics
            WHERE metric_type = 'sleep_hrs' AND DATE(created_at) = %s
            ORDER BY created_at DESC LIMIT 1
        """, (check_date,))
        row = cur.fetchone()

    if not row:
        return 60  # neutral when no data
    return _duration_to_score(float(row[0]))


def _duration_to_score(hrs: float) -> int:
    """Map sleep hours to a 0-100 score. Optimal 7.5-9h."""
    if hrs >= 8.5:
        return 100
    elif hrs >= 7.5:
        return 95
    elif hrs >= 7.0:
        return 85
    elif hrs >= 6.5:
        return 70
    elif hrs >= 6.0:
        return 55
    elif hrs >= 5.0:
        return 35
    else:
        return 15


def _score_hr(conn, target_date: date) -> int:
    """
    Compare today's resting HR to 30-day rolling average.
    Higher-than-baseline HR = lower score.
    """
    with conn.cursor() as cur:
        # Today's HR
        cur.execute("""
            SELECT value FROM health.metrics
            WHERE metric_type = 'resting_hr' AND DATE(created_at) = %s
            ORDER BY created_at DESC LIMIT 1
        """, (target_date,))
        today_row = cur.fetchone()

        # 30-day average
        cur.execute("""
            SELECT AVG(value) FROM health.metrics
            WHERE metric_type = 'resting_hr'
            AND DATE(created_at) BETWEEN %s AND %s
        """, (target_date - timedelta(days=30), target_date - timedelta(days=1)))
        avg_row = cur.fetchone()

    if not today_row or not avg_row or not avg_row[0]:
        return 65  # neutral

    today_hr = float(today_row[0])
    avg_hr   = float(avg_row[0])
    delta    = today_hr - avg_hr

    # Each BPM above baseline costs ~5 points, each below gains ~5
    score = 80 - (delta * 5)
    return max(0, min(100, round(score)))


def _score_hrv(conn, target_date: date) -> int:
    """
    Compare today's HRV to 30-day rolling average.
    Higher HRV = better recovery.
    """
    with conn.cursor() as cur:
        cur.execute("""
            SELECT value FROM health.metrics
            WHERE metric_type = 'hrv_rmssd' AND DATE(created_at) = %s
            ORDER BY created_at DESC LIMIT 1
        """, (target_date,))
        today_row = cur.fetchone()

        cur.execute("""
            SELECT AVG(value) FROM health.metrics
            WHERE metric_type = 'hrv_rmssd'
            AND DATE(created_at) BETWEEN %s AND %s
        """, (target_date - timedelta(days=30), target_date - timedelta(days=1)))
        avg_row = cur.fetchone()

    if not today_row or not avg_row or not avg_row[0]:
        return 65  # neutral

    today_hrv = float(today_row[0])
    avg_hrv   = float(avg_row[0])

    if avg_hrv == 0:
        return 65

    ratio = today_hrv / avg_hrv
    # > 1.1 → excellent; 0.9-1.1 → good; < 0.8 → fatigued
    if ratio >= 1.15:
        return 100
    elif ratio >= 1.05:
        return 85
    elif ratio >= 0.95:
        return 70
    elif ratio >= 0.85:
        return 50
    elif ratio >= 0.75:
        return 30
    else:
        return 10


def _score_strength_fatigue(conn, target_date: date) -> int:
    """
    Estimate CNS fatigue from 7-day training volume and RIR (reps-in-reserve).
    Low RIR (training close to failure) × high volume = high fatigue.
    Returns a RECOVERY score (0=exhausted, 100=fresh).
    """
    week_ago = target_date - timedelta(days=7)

    with conn.cursor() as cur:
        cur.execute("""
            SELECT
                SUM(ws.volume)          AS total_volume,
                AVG(ws.rir)             AS avg_rir,
                COUNT(DISTINCT wl.id)   AS session_count
            FROM health.workout_sets ws
            JOIN health.workout_logs wl ON wl.id = ws.log_id
            WHERE wl.user_id = 1
            AND DATE(wl.started_at) BETWEEN %s AND %s
        """, (week_ago, target_date - timedelta(days=1)))
        row = cur.fetchone()

    if not row or not row[0]:
        return 80  # no training logged → well-rested (but not too high)

    total_volume  = float(row[0] or 0)
    avg_rir       = float(row[1]) if row[1] is not None else 3.0
    session_count = int(row[2] or 0)

    # Fatigue index: higher volume + lower RIR + more sessions = more fatigue
    # Normalise volume to a 0-100 scale (assume >20,000kg/week = extreme)
    vol_score = min(100, (total_volume / 20000) * 100)

    # RIR adjustment: RIR 0-1 = near failure (high fatigue), RIR 4+ = comfortable
    rir_multiplier = max(0.5, min(1.5, (4.0 - avg_rir) / 4.0 + 1.0))

    # Session frequency adjustment: >5 sessions/week is high
    freq_multiplier = min(1.5, session_count / 4.0)

    fatigue = vol_score * rir_multiplier * freq_multiplier
    recovery = max(0, min(100, round(100 - fatigue)))
    return recovery
