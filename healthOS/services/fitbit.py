"""Fitbit OAuth2 + Vitals API service — extended for sleep stages, SpO2, HRV, AZM, workouts."""

import asyncio
import logging
import os
from datetime import datetime, timezone, timedelta
from urllib.parse import urlencode

import httpx

logger = logging.getLogger(__name__)

_AUTH_URL     = "https://www.fitbit.com/oauth2/authorize"
_TOKEN_URL    = "https://api.fitbit.com/oauth2/token"
_API_BASE     = "https://api.fitbit.com/1/user/-"
_API_BASE_12  = "https://api.fitbit.com/1.2/user/-"
_REDIRECT_URI = os.getenv("FITBIT_REDIRECT_URI", "http://localhost:4002/api/fitbit/callback")
_SCOPES       = "sleep heartrate activity profile oxygen_saturation"


def client_id() -> str:
    return os.getenv("FITBIT_CLIENT_ID", "")


def client_secret() -> str:
    return os.getenv("FITBIT_CLIENT_SECRET", "")


def is_configured() -> bool:
    return bool(client_id() and client_secret())


def auth_url(state: str = "fitbit") -> str:
    params = {
        "response_type": "code",
        "client_id":     client_id(),
        "redirect_uri":  _REDIRECT_URI,
        "scope":         _SCOPES,
        "state":         state,
        "expires_in":    "604800",
    }
    return f"{_AUTH_URL}?{urlencode(params)}"


async def exchange_code(code: str) -> dict:
    """Trade auth code for access + refresh tokens."""
    async with httpx.AsyncClient() as client:
        resp = await client.post(
            _TOKEN_URL,
            data={
                "grant_type":   "authorization_code",
                "code":         code,
                "redirect_uri": _REDIRECT_URI,
            },
            auth=(client_id(), client_secret()),
        )
    resp.raise_for_status()
    return resp.json()


async def refresh_tokens(refresh_token: str) -> dict:
    async with httpx.AsyncClient() as client:
        resp = await client.post(
            _TOKEN_URL,
            data={"grant_type": "refresh_token", "refresh_token": refresh_token},
            auth=(client_id(), client_secret()),
        )
    resp.raise_for_status()
    return resp.json()


def _expires_at(token_data: dict) -> datetime:
    return datetime.now(timezone.utc) + timedelta(seconds=int(token_data.get("expires_in", 28800)))


# ── DB helpers ────────────────────────────────────────────────────────────────

def _save_tokens(conn, token_data: dict) -> None:
    with conn.cursor() as cur:
        cur.execute("""
            INSERT INTO health.oauth_tokens
                (user_id, provider, access_token, refresh_token, expires_at, scope, updated_at)
            VALUES (1, 'fitbit', %s, %s, %s, %s, NOW())
            ON CONFLICT (user_id, provider) DO UPDATE SET
                access_token  = EXCLUDED.access_token,
                refresh_token = EXCLUDED.refresh_token,
                expires_at    = EXCLUDED.expires_at,
                scope         = EXCLUDED.scope,
                updated_at    = NOW()
        """, (
            token_data["access_token"],
            token_data["refresh_token"],
            _expires_at(token_data),
            token_data.get("scope"),
        ))


def _load_tokens(conn) -> dict | None:
    with conn.cursor() as cur:
        cur.execute("""
            SELECT access_token, refresh_token, expires_at, scope
            FROM health.oauth_tokens
            WHERE user_id = 1 AND provider = 'fitbit'
        """)
        row = cur.fetchone()
    if not row:
        return None
    return {"access_token": row[0], "refresh_token": row[1],
            "expires_at": row[2], "scope": row[3]}


def _delete_tokens(conn) -> None:
    with conn.cursor() as cur:
        cur.execute("DELETE FROM health.oauth_tokens WHERE user_id = 1 AND provider = 'fitbit'")


# ── Token management ──────────────────────────────────────────────────────────

async def _get_valid_access_token(conn) -> str | None:
    """Return a valid access token, auto-refreshing if expired."""
    tokens = _load_tokens(conn)
    if not tokens:
        return None

    now = datetime.now(timezone.utc)
    expires_at = tokens["expires_at"]
    if expires_at.tzinfo is None:
        expires_at = expires_at.replace(tzinfo=timezone.utc)

    if now >= expires_at - timedelta(minutes=5):
        logger.info("[FITBIT] Token expired — refreshing")
        try:
            new_tokens = await refresh_tokens(tokens["refresh_token"])
            _save_tokens(conn, new_tokens)
            return new_tokens["access_token"]
        except Exception as exc:
            logger.error("[FITBIT] Token refresh failed: %s", exc)
            return None

    return tokens["access_token"]


# ── Core vitals fetch ─────────────────────────────────────────────────────────

async def get_vitals(conn, date: str = "today") -> dict | None:
    """
    Fetch all daily vitals: sleep (with stages), HR, steps, SpO2, HRV, AZM, activities.
    Returns a normalised dict or None if not connected / fetch fails.
    """
    access_token = await _get_valid_access_token(conn)
    if not access_token:
        return None

    headers = {"Authorization": f"Bearer {access_token}"}

    async with httpx.AsyncClient(timeout=20.0) as client:
        (sleep_r, hr_r, steps_r, spo2_r, hrv_r, azm_r, act_r) = await _gather_all(
            client, headers, date
        )

    result: dict = {}

    # ── Sleep ─────────────────────────────────────────────────────────────────
    try:
        summary = sleep_r.get("summary", {})
        total_mins = summary.get("totalMinutesAsleep", 0)
        result["sleep_hrs"] = round(total_mins / 60, 2) if total_mins else None

        if sleep_r.get("sleep"):
            main_sleep = next((s for s in sleep_r["sleep"] if s.get("isMainSleep")), sleep_r["sleep"][0])
            result["sleep_efficiency"]  = main_sleep.get("efficiency")
            result["sleep_score"]       = main_sleep.get("levels", {}).get("summary", {}).get("score") \
                                          or sleep_r.get("sleep", [{}])[0].get("score")

            levels = main_sleep.get("levels", {}).get("summary", {})
            result["sleep_deep_mins"]   = levels.get("deep",  {}).get("minutes")
            result["sleep_light_mins"]  = levels.get("light", {}).get("minutes")
            result["sleep_rem_mins"]    = levels.get("rem",   {}).get("minutes")
            result["sleep_awake_mins"]  = levels.get("wake",  {}).get("minutes")
            result["sleep_start_time"]  = main_sleep.get("startTime")
            result["sleep_end_time"]    = main_sleep.get("endTime")
            result["sleep_duration_mins"] = main_sleep.get("minutesAsleep")
    except Exception as exc:
        logger.warning("[FITBIT] Sleep parse error: %s", exc)
        result.setdefault("sleep_hrs", None)

    # ── Heart rate ────────────────────────────────────────────────────────────
    try:
        rhr = hr_r.get("activities-heart", [{}])[0].get("value", {}).get("restingHeartRate")
        result["resting_hr"] = rhr
    except Exception:
        result["resting_hr"] = None

    # ── Steps ─────────────────────────────────────────────────────────────────
    try:
        steps = steps_r.get("activities-steps", [{}])[0].get("value")
        result["steps"] = int(steps) if steps else None
    except Exception:
        result["steps"] = None

    # ── SpO2 ──────────────────────────────────────────────────────────────────
    try:
        spo2_val = spo2_r.get("value", {}).get("avg") or spo2_r.get("SpO2") or \
                   (spo2_r.get("spo2Avg") if isinstance(spo2_r, dict) else None)
        result["spo2"] = round(float(spo2_val), 1) if spo2_val else None
    except Exception:
        result["spo2"] = None

    # ── HRV ───────────────────────────────────────────────────────────────────
    try:
        hrv_data = hrv_r.get("hrv", [])
        if hrv_data:
            daily = hrv_data[-1].get("value", {})
            result["hrv_rmssd"] = daily.get("rmssd") or daily.get("dailyRmssd")
        else:
            result["hrv_rmssd"] = None
    except Exception:
        result["hrv_rmssd"] = None

    # ── Active Zone Minutes ───────────────────────────────────────────────────
    try:
        azm_vals = azm_r.get("activities-active-zone-minutes", [{}])
        if azm_vals:
            azm_val = azm_vals[0].get("value", {})
            if isinstance(azm_val, dict):
                result["active_zone_mins"] = azm_val.get("activeZoneMinutes") or \
                    (azm_val.get("fatBurnActiveZoneMinutes", 0) +
                     azm_val.get("cardioActiveZoneMinutes", 0) +
                     azm_val.get("peakActiveZoneMinutes", 0))
            else:
                result["active_zone_mins"] = int(azm_val) if azm_val else None
        else:
            result["active_zone_mins"] = None
    except Exception:
        result["active_zone_mins"] = None

    # ── Activities / Calories ─────────────────────────────────────────────────
    try:
        summary_a = act_r.get("summary", {})
        result["calories_out"] = summary_a.get("caloriesOut")
        result["active_mins"]  = summary_a.get("veryActiveMinutes", 0) + \
                                  summary_a.get("fairlyActiveMinutes", 0)
        result["activities"]   = act_r.get("activities", [])
    except Exception:
        result["calories_out"] = None
        result["active_mins"]  = None
        result["activities"]   = []

    return result


async def _gather_all(client, headers, date):
    responses = await asyncio.gather(
        _get(client, f"{_API_BASE}/sleep/date/{date}.json", headers),
        _get(client, f"{_API_BASE}/activities/heart/date/{date}/1d.json", headers),
        _get(client, f"{_API_BASE}/activities/steps/date/{date}/1d.json", headers),
        _get(client, f"{_API_BASE}/spo2/date/{date}.json", headers),
        _get(client, f"{_API_BASE}/hrv/date/{date}.json", headers),
        _get(client, f"{_API_BASE}/activities/active-zone-minutes/date/{date}/1d.json", headers),
        _get(client, f"{_API_BASE}/activities/date/{date}.json", headers),
        return_exceptions=True,
    )
    return tuple(r if not isinstance(r, Exception) else _log_exc(r) for r in responses)


def _log_exc(exc: Exception) -> dict:
    logger.debug("[FITBIT] API endpoint unavailable: %s", exc)
    return {}


async def _get(client, url, headers) -> dict:
    resp = await client.get(url, headers=headers)
    resp.raise_for_status()
    return resp.json()


# ── Food log sync (outbound: healthOS → Fitbit) ───────────────────────────────

_MEAL_TYPE_MAP = {
    "breakfast": 1, "morning_snack": 2, "lunch": 3,
    "afternoon_snack": 4, "dinner": 5, "snack": 6, "meal": 6, "prep": 6,
}


async def log_food_to_fitbit(
    conn,
    meal_name: str,
    kcal: int,
    meal_type: str = "meal",
    log_date: str = "today",
) -> bool:
    """
    Push a consumed meal's calorie count to Fitbit's food log API.
    Returns True if successful, False if not connected or Fitbit API fails.
    Only calories are logged (custom macros require Fitbit Premium API).
    Fire-and-forget safe — errors are logged but not raised.
    """
    access_token = await _get_valid_access_token(conn)
    if not access_token:
        logger.debug("[FITBIT] Food log skipped — not connected")
        return False

    meal_type_id = _MEAL_TYPE_MAP.get(meal_type.lower(), 6)
    headers = {"Authorization": f"Bearer {access_token}"}

    async with httpx.AsyncClient(timeout=15.0) as client:
        try:
            resp = await client.post(
                f"{_API_BASE}/foods/log.json",
                headers=headers,
                params={
                    "foodName":   meal_name[:200],
                    "mealTypeId": meal_type_id,
                    "unitId":     304,      # grams (nominal placeholder)
                    "amount":     100,
                    "date":       log_date,
                    "calories":   max(1, kcal),
                },
            )
            if resp.status_code == 201:
                logger.info("[FITBIT] Food log synced: %s (%d kcal)", meal_name, kcal)
                return True
            logger.warning("[FITBIT] Food log failed %d: %s", resp.status_code, resp.text[:200])
            return False
        except Exception as exc:
            logger.error("[FITBIT] Food log exception: %s", exc)
            return False
