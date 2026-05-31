"""
AI coaching layer for healthOS — 4 modes via Ollama (local Mac).

1. chat          — conversational Q&A about user's health data
2. weekly_summary — auto-generated weekly narrative (APScheduler Sunday 08:00)
3. patterns      — statistical correlation detection (sleep vs training, etc.)
4. recommendations — goal-based daily advice

Uses systemOS.llm.complete() which routes to Ollama at 100.76.139.41:11434.
"""

import asyncio
import json
import logging
from collections import defaultdict
from datetime import date, timedelta
from typing import Optional

logger = logging.getLogger(__name__)

# Ollama URL (Mac via Tailscale — same as rest of ecosystem)
_OLLAMA_URL = "http://100.76.139.41:11434"

_SYSTEM_PROMPT = """You are a personal health coach AI built into a private health tracking dashboard.
You have access to the user's health data: sleep, weight, resting heart rate, HRV, training volume,
step count, calories, and readiness score.

Be concise, data-driven, and encouraging. Avoid medical diagnoses. Reference the actual numbers
in the context when answering. If data is missing, say so rather than guessing.
Format responses in plain text — no markdown headers, minimal bullet points.
Keep responses under 200 words unless the user asks for detail."""


async def _call_ollama(messages: list[dict], system: str = _SYSTEM_PROMPT) -> str:
    """Direct Ollama call — avoids needing systemOS.llm env setup in healthOS."""
    import httpx
    payload = {
        "model":   "gemma3:12b",
        "messages": [{"role": "system", "content": system}] + messages,
        "stream":  False,
    }
    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            resp = await client.post(f"{_OLLAMA_URL}/api/chat", json=payload)
            resp.raise_for_status()
            return resp.json()["message"]["content"].strip()
    except Exception as exc:
        logger.error("[AI_COACH] Ollama call failed: %s", exc)
        return "I'm having trouble connecting to the AI right now. Please try again."


def _build_health_context(conn, days: int = 30) -> str:
    """Export last N days of health data as a compact text summary for the LLM context."""
    since = date.today() - timedelta(days=days)

    sections = []

    # Readiness scores
    with conn.cursor() as cur:
        cur.execute("""
            SELECT date, score, sleep_factor, hr_factor, hrv_factor, strength_fatigue_factor
            FROM health.readiness_scores
            WHERE user_id = 1 AND date >= %s
            ORDER BY date DESC LIMIT 14
        """, (since,))
        rows = cur.fetchall()
    if rows:
        lines = [f"  {r[0]}: score={r[1]} (sleep={r[2]}, hr={r[3]}, hrv={r[4]}, strength={r[5]})"
                 for r in rows]
        sections.append("READINESS SCORES (last 14 days):\n" + "\n".join(lines))

    # Key metrics — daily aggregated
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DATE(created_at) AS d, metric_type, AVG(value)::numeric(8,2) AS avg_val, unit
            FROM health.metrics
            WHERE user_id = 1 AND created_at >= %s
            AND metric_type IN ('weight', 'resting_hr', 'hrv_rmssd', 'sleep_hrs',
                                'steps', 'calories_out', 'spo2', 'active_zone_mins')
            GROUP BY d, metric_type, unit
            ORDER BY d DESC, metric_type
        """, (since,))
        rows = cur.fetchall()
    if rows:
        by_date: dict = defaultdict(list)
        for r in rows:
            by_date[str(r[0])].append(f"{r[1]}={r[2]}{r[3]}")
        lines = [f"  {d}: " + ", ".join(vals) for d, vals in sorted(by_date.items(), reverse=True)[:20]]
        sections.append("DAILY METRICS:\n" + "\n".join(lines))

    # Sleep sessions
    with conn.cursor() as cur:
        cur.execute("""
            SELECT date, duration_mins, efficiency, deep_mins, rem_mins, sleep_score
            FROM health.sleep_sessions
            WHERE user_id = 1 AND date >= %s
            ORDER BY date DESC LIMIT 14
        """, (since,))
        rows = cur.fetchall()
    if rows:
        lines = [f"  {r[0]}: {round((r[1] or 0)/60, 1)}h, eff={r[2]}%, deep={r[3]}m, rem={r[4]}m, score={r[5]}"
                 for r in rows]
        sections.append("SLEEP SESSIONS:\n" + "\n".join(lines))

    # Training volume (last 14 days)
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DATE(wl.started_at) AS d, COUNT(DISTINCT wl.id) AS sessions,
                   SUM(ws.volume) AS total_kg
            FROM health.workout_logs wl
            JOIN health.workout_sets ws ON ws.log_id = wl.id
            WHERE wl.user_id = 1 AND wl.started_at >= %s
            GROUP BY d ORDER BY d DESC LIMIT 14
        """, (since,))
        rows = cur.fetchall()
    if rows:
        lines = [f"  {r[0]}: {r[1]} session(s), {round(float(r[2] or 0), 1)}kg volume" for r in rows]
        sections.append("TRAINING VOLUME:\n" + "\n".join(lines))

    # Active goals
    with conn.cursor() as cur:
        cur.execute("""
            SELECT title, category, target, deadline FROM health.goals
            WHERE user_id = 1 AND status = 'active'
        """)
        rows = cur.fetchall()
    if rows:
        lines = [f"  - {r[0]} ({r[1]}): target={r[2]}, deadline={r[3]}" for r in rows]
        sections.append("ACTIVE GOALS:\n" + "\n".join(lines))

    header = f"User health data as of {date.today()} (last {days} days):"
    return header + "\n\n" + "\n\n".join(sections) if sections else header + "\n\n(No data yet)"


# ── Mode 1: Chat ──────────────────────────────────────────────────────────────

async def chat(conn, user_message: str) -> str:
    """Answer a natural-language question about the user's health data."""
    context = _build_health_context(conn, days=30)
    messages = [
        {"role": "user", "content": f"Health context:\n{context}\n\nQuestion: {user_message}"},
    ]
    return await _call_ollama(messages)


# ── Mode 2: Weekly Summary ────────────────────────────────────────────────────

async def generate_weekly_summary(conn) -> str:
    """
    Generate a weekly health narrative. Called by APScheduler Sunday 08:00.
    Stores result in health.ai_insights.
    """
    context = _build_health_context(conn, days=7)
    week_start = date.today() - timedelta(days=6)

    prompt = f"""Based on this health data from the past 7 days:

{context}

Write a concise weekly health summary covering:
1. Sleep quality and trends
2. Training performance and volume
3. Recovery metrics (readiness, HRV, resting HR)
4. One key positive and one area to focus on next week

Keep it under 150 words, conversational tone, no headers."""

    text = await _call_ollama([{"role": "user", "content": prompt}])

    # Persist to DB
    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO health.ai_insights (user_id, type, content, week_start)
            VALUES (1, 'weekly_summary', %s, %s)
        """, (text, week_start))

    logger.info("[AI_COACH] Weekly summary generated for week of %s", week_start)
    return text


# ── Mode 3: Pattern Detection ─────────────────────────────────────────────────

def detect_patterns(conn, days: int = 30) -> list[dict]:
    """
    Statistical correlation analysis on the last N days.
    Returns a list of detected patterns with description and strength.
    """
    since = date.today() - timedelta(days=days)
    patterns = []

    # Fetch daily data for correlation
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DATE(created_at) AS d, metric_type, AVG(value) AS v
            FROM health.metrics
            WHERE user_id = 1 AND created_at >= %s
            AND metric_type IN ('sleep_hrs', 'resting_hr', 'hrv_rmssd', 'steps', 'calories_out')
            GROUP BY d, metric_type
        """, (since,))
        rows = cur.fetchall()

    # Build time series dict
    series: dict = defaultdict(dict)
    for d, mtype, v in rows:
        series[str(d)][mtype] = float(v)

    dates = sorted(series.keys())
    if len(dates) < 7:
        return []

    # Training days
    with conn.cursor() as cur:
        cur.execute("""
            SELECT DATE(started_at)::text AS d
            FROM health.workout_logs
            WHERE user_id = 1 AND started_at >= %s
        """, (since,))
        training_dates = {r[0] for r in cur.fetchall()}

    def _corr(x_key: str, y_key: str, lag: int = 1) -> Optional[float]:
        """Pearson correlation between x today and y lag days later."""
        pairs = []
        for i, d in enumerate(dates[:-lag]):
            x = series[d].get(x_key)
            y_date = dates[i + lag] if i + lag < len(dates) else None
            y = series.get(y_date, {}).get(y_key) if y_date else None
            if x is not None and y is not None:
                pairs.append((x, y))
        if len(pairs) < 5:
            return None
        xs = [p[0] for p in pairs]
        ys = [p[1] for p in pairs]
        mean_x = sum(xs) / len(xs)
        mean_y = sum(ys) / len(ys)
        num    = sum((a - mean_x) * (b - mean_y) for a, b in zip(xs, ys))
        den_x  = sum((a - mean_x) ** 2 for a in xs) ** 0.5
        den_y  = sum((b - mean_y) ** 2 for b in ys) ** 0.5
        if den_x == 0 or den_y == 0:
            return None
        return round(num / (den_x * den_y), 2)

    checks = [
        ("sleep_hrs", "resting_hr",  1, "sleep quality", "next-day resting HR",  True),
        ("sleep_hrs", "hrv_rmssd",   1, "sleep quality", "next-day HRV",         False),
        ("steps",     "sleep_hrs",   1, "daily steps",   "next-night sleep",      False),
    ]

    for x_key, y_key, lag, x_label, y_label, inverse in checks:
        r = _corr(x_key, y_key, lag)
        if r is None:
            continue
        if abs(r) < 0.25:
            continue

        direction = "inversely" if (r < 0) != inverse else "positively"
        strength  = "strongly" if abs(r) > 0.5 else "moderately"
        patterns.append({
            "type":        "correlation",
            "description": f"Your {x_label} is {strength} {direction} correlated with your {y_label} (r={r})",
            "strength":    abs(r),
            "r":           r,
        })

    # Training-day next-day HR spike
    next_day_hr_deltas = []
    for i, d in enumerate(dates[:-1]):
        next_d = dates[i + 1]
        if d in training_dates:
            hr_today = series[d].get("resting_hr")
            hr_next  = series[next_d].get("resting_hr")
            if hr_today and hr_next:
                next_day_hr_deltas.append(hr_next - hr_today)
    if len(next_day_hr_deltas) >= 3:
        avg_delta = sum(next_day_hr_deltas) / len(next_day_hr_deltas)
        if avg_delta > 2:
            patterns.append({
                "type":        "training_response",
                "description": f"After training days, your resting HR is typically +{avg_delta:.1f} bpm higher the next morning — your body is working to recover.",
                "strength":    min(1.0, avg_delta / 10),
            })

    # Persist patterns to DB
    if patterns:
        with conn.cursor() as cur:
            for p in patterns:
                cur.execute("""
                    INSERT INTO health.ai_insights (user_id, type, content, metadata)
                    VALUES (1, 'pattern', %s, %s)
                """, (p["description"], json.dumps({"r": p.get("r"), "strength": p["strength"]})))

    return patterns


# ── Mode 4: Recommendations ───────────────────────────────────────────────────

async def get_recommendations(conn) -> list[dict]:
    """
    Generate daily recommendations based on readiness score, goals, and recent trends.
    Combines rule-based triggers with LLM synthesis.
    """
    recommendations = []

    # Latest readiness
    with conn.cursor() as cur:
        cur.execute("""
            SELECT score, sleep_factor, hr_factor, hrv_factor, strength_fatigue_factor
            FROM health.readiness_scores
            WHERE user_id = 1 AND date = CURRENT_DATE
        """)
        row = cur.fetchone()

    if not row:
        return []

    score, sleep_f, hr_f, hrv_f, strength_f = row

    # Rule-based triggers
    if score < 50:
        recommendations.append({
            "priority": "high",
            "category": "recovery",
            "text": f"Readiness score is {score}/100. Today is a recovery day — prioritise sleep, light activity, and nutrition.",
        })

    if sleep_f is not None and sleep_f < 50:
        recommendations.append({
            "priority": "medium",
            "category": "sleep",
            "text": "Your sleep quality score is low. Aim for 8h tonight, limit screens an hour before bed.",
        })

    if hrv_f is not None and hrv_f < 40:
        recommendations.append({
            "priority": "medium",
            "category": "recovery",
            "text": "HRV trend is below your baseline — consider reducing training intensity today.",
        })

    if hr_f is not None and hr_f < 40:
        recommendations.append({
            "priority": "medium",
            "category": "health",
            "text": "Resting HR is elevated above your 30-day average. This may indicate accumulated fatigue or illness.",
        })

    # Sleep 3-night rolling check
    with conn.cursor() as cur:
        cur.execute("""
            SELECT AVG(value) FROM health.metrics
            WHERE metric_type = 'sleep_hrs'
            AND DATE(created_at) >= CURRENT_DATE - INTERVAL '3 days'
        """)
        avg_sleep_row = cur.fetchone()
    if avg_sleep_row and avg_sleep_row[0] and float(avg_sleep_row[0]) < 6.5:
        recommendations.append({
            "priority": "high",
            "category": "sleep",
            "text": f"You've averaged {float(avg_sleep_row[0]):.1f}h sleep over the last 3 nights. Consider an earlier bedtime tonight.",
        })

    # If no rule-based recs, generate LLM one
    if not recommendations:
        context = _build_health_context(conn, days=7)
        prompt = f"""Based on this week's health data:
{context}

Give ONE specific, actionable recommendation for today. Be concrete (specific times, quantities).
Under 40 words."""
        text = await _call_ollama([{"role": "user", "content": prompt}])
        recommendations.append({
            "priority": "low",
            "category": "general",
            "text":     text,
        })

    # Persist recommendations
    with conn.cursor() as cur:
        for rec in recommendations:
            cur.execute("""
                INSERT INTO health.ai_insights (user_id, type, content, metadata)
                VALUES (1, 'recommendation', %s, %s)
            """, (rec["text"], json.dumps({"priority": rec["priority"], "category": rec["category"]})))

    return recommendations
