# healthOS — Full Task Step Context

> Referenced from `../TODO.md`. Jump to any section anchor to read a specific step.  
> **Codebase root**: `/home/szmyt/server-services/`  
> **healthOS root**: `healthOS/`  
> **DB**: `health.*` schema, systemos-postgres, port 5433, user `daniel`  
> **Web app**: `healthOS/web/app.py` (FastAPI, 2275 lines)  
> **Services**: `healthOS/services/` — fitbit.py, sync.py, readiness.py, ai_coach.py, meal_planner.py  
> **Auth**: `healthOS/middleware/auth.py` → `require_api_key` FastAPI dependency  
> **API v1** (all need `Authorization: Bearer <API_KEY>`):  
> `GET /api/v1/dashboard/today`, `/api/v1/metrics`, `/api/v1/readiness/today`,  
> `/api/v1/meal-plan/week`, `POST /api/v1/workouts`, `/api/v1/ai/chat`, `/api/v1/insights/latest`

---

## A-1

### Schema: meal_prep_inventory + macro_day_templates

**Status**: `[x]` Done  
**Session estimate**: 15 min  
**Folders**: `healthOS/db/`

**What already exists in `health.recipes`**: `id, user_id, name, notes, batch_cook (BOOLEAN), portions (SMALLINT), created_at`  
**What already exists in `health.meal_logs`**: `id, user_id, recipe_id, meal_name, meal_type, consumed_at`

**Append to `healthOS/db/schema.sql`**:

```sql
-- ── Batch Cook Inventory ──────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS health.meal_prep_inventory (
    id               SERIAL       PRIMARY KEY,
    user_id          INT          NOT NULL DEFAULT 1,
    recipe_id        INT          REFERENCES health.recipes(id) ON DELETE SET NULL,
    custom_name      VARCHAR(200),
    total_portions   SMALLINT     NOT NULL,
    portions_left    DECIMAL(4,2) NOT NULL,
    prepared_at      DATE         NOT NULL DEFAULT CURRENT_DATE,
    expiration_at    DATE,
    storage_type     VARCHAR(20)  NOT NULL DEFAULT 'freezer'
                     CHECK (storage_type IN ('fridge','freezer')),
    notes            TEXT,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_meal_prep_available
    ON health.meal_prep_inventory (user_id, portions_left, expiration_at)
    WHERE portions_left > 0;

ALTER TABLE health.meal_logs
    ADD COLUMN IF NOT EXISTS prep_inventory_id INT
        REFERENCES health.meal_prep_inventory(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS servings   DECIMAL(4,2) NOT NULL DEFAULT 1.00,
    ADD COLUMN IF NOT EXISTS kcal       INT,
    ADD COLUMN IF NOT EXISTS protein_g  DECIMAL(6,2),
    ADD COLUMN IF NOT EXISTS carbs_g    DECIMAL(6,2),
    ADD COLUMN IF NOT EXISTS fat_g      DECIMAL(6,2);

-- ── Dynamic macro day templates ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS health.macro_day_templates (
    id               SERIAL       PRIMARY KEY,
    user_id          INT          NOT NULL DEFAULT 1,
    name             VARCHAR(50)  NOT NULL,
    kcal_offset      INT          NOT NULL DEFAULT 0,
    protein_offset_g DECIMAL(5,2) NOT NULL DEFAULT 0,
    carbs_offset_g   DECIMAL(5,2) NOT NULL DEFAULT 0,
    fat_offset_g     DECIMAL(5,2) NOT NULL DEFAULT 0,
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);
```

**Run**: `psql $DATABASE_URL -f healthOS/db/schema.sql`

**Done when**: `\d health.meal_prep_inventory` and `\d health.macro_day_templates` exist in psql with no errors.

---

## A-2

### Service: inventory.py — Batch Cook Vault

**Status**: `[x]` Done  
**Session estimate**: 20 min  
**Folders**: `healthOS/services/`

**Pattern to follow**: `healthOS/services/meal_planner.py` — plain functions, `conn` as first arg, return `list[dict]` or `dict`, no FastAPI imports, caller handles `commit()`.

**Tables used** (from A-1):
- `health.meal_prep_inventory`: `id, user_id, recipe_id, custom_name, total_portions, portions_left, storage_type, prepared_at, expiration_at, notes`
- `health.recipes`: `id, name, portions` (for macro-per-serving calculation)
- `health.recipe_ingredients` + `health.ingredients`: `quantity_g, kcal, protein_g, carbs_g, fat_g`

**Create `healthOS/services/inventory.py`** with these functions:

1. `add_batch(conn, recipe_id, portions, storage_type, custom_name, notes) -> int`
   - Inserts into `meal_prep_inventory`
   - Sets `expiration_at = date.today() + timedelta(days=4)` if `storage_type == 'fridge'`, else `None`
   - Returns new row `id`

2. `consume_portion(conn, inventory_id, servings=1.0) -> dict`
   - Fetches `portions_left` — raises `ValueError` if `< servings`
   - `UPDATE meal_prep_inventory SET portions_left = portions_left - %s`
   - Returns `{"inventory_id": id, "portions_left": new_float}`

3. `get_available(conn) -> list[dict]`
   - JOIN `meal_prep_inventory` → `recipes` → `recipe_ingredients` → `ingredients`
   - Compute `kcal/protein/carbs/fat per serving` = `SUM(quantity_g/100 * macro) / NULLIF(portions, 0)`
   - Include `expiring_soon: bool` = `expiration_at IS NOT NULL AND (expiration_at - today) <= 2`
   - ORDER BY `storage_type`, `expiration_at NULLS LAST`, `prepared_at`

4. `get_expiring_soon(conn, days=2) -> list[dict]`
   - WHERE `portions_left > 0 AND expiration_at IS NOT NULL AND expiration_at <= today + days`

**Future-proofing notes**:
- `portions_left` is `DECIMAL(4,2)` — step A-3 supports 0.5-portion logging
- `get_available()` computes `macros_per_serving` — A-3 returns this to Swift app unchanged
- `expiring_soon` flag drives the fridge/freezer widget card in B-5

**Done when**: `from services.inventory import get_available` imports cleanly from `healthOS/web/app.py` with no ImportError.

---

## A-3

### API: Inventory CRUD Routes + meal_logs Macro Tracking

**Status**: `[x]` Done  
**Session estimate**: 30 min  
**Folders**: `healthOS/web/`

**Depends on**: A-1 (schema), A-2 (inventory.py service)

**Add to `healthOS/web/app.py`**:

At the import block (top of file, after existing service imports):
```python
from services.inventory import add_batch, consume_portion, get_available, get_expiring_soon
```

Add these 6 routes (after the meal-plan routes, around line 2200):

**Internal routes** (no auth, web dashboard):
- `GET /api/inventory` → calls `get_available(conn)`, returns JSONResponse
- `POST /api/inventory` → body `{recipe_id?, custom_name?, portions, storage_type?, notes?}` → `add_batch()` → `conn.commit()` → returns `{id}` 201
- `POST /api/inventory/{inventory_id}/consume` → body `{servings?, meal_type?}` → `consume_portion()` → INSERT into `health.meal_logs` with macros → `conn.commit()` → returns `{meal_log_id, consumed_at, portions_left}`
- `GET /api/inventory/expiring` → `get_expiring_soon(conn)`

**External v1 routes** (with `dependencies=[Depends(require_api_key)]`, for Swift app):
- `GET /api/v1/inventory` → same as internal
- `POST /api/v1/inventory` → same as internal
- `POST /api/v1/inventory/{inventory_id}/consume` → same as internal

**For the consume route**, after `consume_portion()` succeeds, INSERT to `meal_logs`:
```python
# macros come from get_available() — find the item and multiply by servings
available = get_available(conn)
item = next((i for i in available if i["id"] == inventory_id), None)
macros = item["macros_per_serving"] if item else {}
# INSERT INTO health.meal_logs (user_id, prep_inventory_id, meal_type, servings, kcal, protein_g, carbs_g, fat_g)
```

**Done when**: `curl http://localhost:4002/api/inventory` returns `[]` (empty list, HTTP 200) on a running healthOS instance.

---

## A-4

### Service: nutrition_optimizer.py + /api/v1/macros/today

**Status**: `[x]` Done  
**Session estimate**: 25 min  
**Folders**: `healthOS/services/`, `healthOS/web/`

**Depends on**: A-1 (macro_day_templates), A-3 (meal_logs has kcal/protein/carbs/fat columns)

**Tables read**:
- `health.user_targets`: `kcal, protein_g, carbs_g, fat_g, water_ml` (ORDER BY `effective_from DESC LIMIT 1`)
- `health.macro_day_templates`: `name, kcal_offset, protein_offset_g, carbs_offset_g, fat_offset_g`
- `health.workout_logs`: `started_at` — check if `DATE(started_at) = CURRENT_DATE`
- `health.workout_templates`: `name` — join to get workout name for template matching
- `health.meal_logs`: `SUM(kcal), SUM(protein_g), SUM(carbs_g), SUM(fat_g)` WHERE `DATE(consumed_at) = CURRENT_DATE`
- `health.metrics`: `value` WHERE `metric_type = 'calories_out' AND DATE(created_at) = CURRENT_DATE` (Fitbit active burn)

**Create `healthOS/services/nutrition_optimizer.py`** with:

`get_todays_targets(conn) -> dict` returning:
```json
{
  "date": "2026-05-31",
  "base": {"kcal": 2500, "protein_g": 180, "carbs_g": 250, "fat_g": 70, "water_ml": 2500},
  "offset": {"template_name": "Strength Day", "kcal_offset": 300, "protein_offset_g": 20, ...},
  "effective": {"kcal": 2800, "protein_g": 200, "carbs_g": 250, "fat_g": 70, "water_ml": 2500},
  "consumed": {"kcal": 1200, "protein_g": 95, "carbs_g": 110, "fat_g": 38},
  "remaining": {"kcal": 1600, "protein_g": 105, "carbs_g": 140, "fat_g": 32},
  "fitbit_burn": 2850,
  "is_training_day": true
}
```

**Fitbit burn adjustment logic**: If `fitbit_burn > 2200` (baseline), add `round((fitbit_burn - 2200) * 0.5)` to effective kcal. `2200` is a hardcoded default — B-3 (HealthKit sync) will later POST a more accurate TDEE.

**Training-day offset**: Query today's `workout_logs` joined to `workout_templates`. If a template was used, find the best-matching `macro_day_templates` row by keyword match on template name. Fall back to first template if no keyword match.

**Add to `web/app.py`**:
```python
from services.nutrition_optimizer import get_todays_targets

@app.get("/api/macros/today")
def macros_today():
    with get_conn() as conn:
        return JSONResponse(get_todays_targets(conn))

@app.get("/api/v1/macros/today", dependencies=[Depends(require_api_key)])
def v1_macros_today():
    with get_conn() as conn:
        return JSONResponse(get_todays_targets(conn))
```

**Done when**: `GET /api/macros/today` returns a JSON object with `effective`, `consumed`, and `remaining` keys.

---

## A-5

### Fitbit: Outbound Food Log Sync

**Status**: `[x]` Done  
**Session estimate**: 20 min  
**Folders**: `healthOS/services/`, `healthOS/web/`

**Depends on**: A-3 (consume route exists and commits meal_logs)

**Add to `healthOS/services/fitbit.py`** (after existing token management code):

```python
_MEAL_TYPE_MAP = {
    "breakfast": 1, "morning_snack": 2, "lunch": 3,
    "afternoon_snack": 4, "dinner": 5, "snack": 6, "meal": 6, "prep": 6,
}

async def log_food_to_fitbit(conn, meal_name: str, kcal: int,
                              meal_type: str = "meal", log_date: str = "today") -> bool:
    """Push consumed meal calories to Fitbit food log. Returns True on success."""
    access_token = await _get_valid_access_token(conn)
    if not access_token:
        return False
    headers = {"Authorization": f"Bearer {access_token}"}
    meal_type_id = _MEAL_TYPE_MAP.get(meal_type.lower(), 6)
    async with httpx.AsyncClient(timeout=15.0) as client:
        try:
            resp = await client.post(
                f"{_API_BASE}/foods/log.json", headers=headers,
                params={"foodName": meal_name[:200], "mealTypeId": meal_type_id,
                        "unitId": 304, "amount": 100, "date": log_date, "calories": max(1, kcal)}
            )
            return resp.status_code == 201
        except Exception as exc:
            logger.error("[FITBIT] Food log exception: %s", exc)
            return False
```

**Update `consume_inventory` route in `web/app.py`** — after `conn.commit()`, fire-and-forget:
```python
import asyncio
# After conn.commit():
if item and macros.get("kcal", 0) > 0:
    asyncio.create_task(
        fitbit_svc.log_food_to_fitbit(
            conn, item["name"], round(macros["kcal"] * servings), meal_type
        )
    )
```

**Note**: `asyncio.create_task()` is fire-and-forget — failure does not block the API response.

**Done when**: After consuming a prepped meal with known kcal, a food log entry appears in the Fitbit mobile app's food diary within 30 seconds.

---

## B-1

### Xcode: Project Setup + APIClient.swift

**Status**: `[ ]`  
**Session estimate**: 45 min  
**Folders**: Create `HealthOSApp/` at `server-services/HealthOSApp/`

**Goal**: Create the Xcode project skeleton and the core `APIClient.swift`. Every subsequent Swift step imports from this file.

**Xcode project structure to create**:
```
HealthOSApp/
├── HealthOSApp.xcodeproj
├── HealthOSApp/
│   ├── HealthOSApp.swift          ← @main, sets up APIClient env object
│   ├── Services/
│   │   ├── APIClient.swift        ← All server networking
│   │   └── SyncManager.swift      ← SwiftData offline queue (stub for B-3)
│   ├── Views/
│   │   └── ContentView.swift      ← TabView placeholder
│   ├── Models/                    ← Codable response structs (in APIClient.swift)
│   └── Widgets/                   ← Empty placeholder target
```

**`APIClient.swift`** must implement:
- `BASE_URL = "http://100.76.139.41:4002"` (Mac Tailscale IP)
- `API_KEY` loaded from `Info.plist` key `HEALTHOS_API_KEY` (not hardcoded in source)
- `func request<T: Decodable>(_ path:, method:, body:) async throws -> T` — core method with Bearer auth header
- Convenience methods: `getDashboardToday()`, `getReadinessToday()`, `getMacrosToday()`, `getInventory()`, `consumeInventoryItem(id:servings:mealType:)`, `logMetric(type:value:unit:)`, `getMealPlanWeek()`, `chatWithAI(message:)`
- Error type `APIError: Error` with cases: `.invalidURL`, `.networkError(Error)`, `.httpError(Int, String)`, `.decodingError(Error)`, `.notConnectedToTailscale`

**All Codable models** (match exact JSON field names from `/api/v1/*` responses):
- `DashboardResponse` — `readiness: ReadinessScore?, metrics: DashboardMetrics?, today_meals: [MealPlanEntry]?`
- `ReadinessScore` — `date, score, sleep_factor, hr_factor, hrv_factor, strength_factor`
- `MacroTargets` — `date, effective: MacroValues, consumed: MacroValues, remaining: MacroValues, is_training_day, fitbit_burn`
- `MacroValues` — `kcal, protein_g, carbs_g, fat_g`
- `InventoryItem` — `id, name, portions_left, storage_type, prepared_at, expiration_at, expiring_soon, macros_per_serving: MacroValues`
- `MealPlanEntry` — `day_of_week, day_name, meal_type, recipe_name, macros: MacroValues?`
- `ChatResponse` — `response: String`
- `ConsumeResponse` — `meal_log_id, portions_left`

**Security note**: `API_KEY` must be stored in `Info.plist` and gitignored (add `*.xcconfig` with actual key to `.gitignore`). Source code never contains the key literal.

**Done when**: `APIClient()` compiles in Xcode with zero errors and zero warnings. `getDashboardToday()` can be called and returns data when tested against live healthOS server on Tailscale.

---

## B-2

### SwiftUI: DashboardView

**Status**: `[ ]`  
**Session estimate**: 60 min  
**Folders**: `HealthOSApp/HealthOSApp/Views/Dashboard/`

**Depends on**: B-1 (APIClient + models)

**Data sources**:
- `APIClient.getDashboardToday()` → `DashboardResponse`
- `APIClient.getMacrosToday()` → `MacroTargets`

**Design system** (Apple Health × Fitbit hybrid):
- Background: `Color(.systemGroupedBackground)`
- Cards: `.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))`
- Readiness color: `score >= 70` → `.green`, `>= 50` → `.orange`, `< 50` → `.red`
- Metric font: `.system(size: 28, weight: .bold, design: .rounded)`
- Typography: SF Pro Rounded for numbers, SF Pro Text for labels

**Components to build** (each a separate `struct` in the same file or separate files):

1. `ReadinessRingView(score: Int, label: String, factors: [FactorBar])` — circular `trim()` ring, score centred, 4 factor bars below with colour coding

2. `VitalsTileRow(sleep: Double?, restingHr: Int?, steps: Int?)` — 3-column HStack of glass cards: icon + value + unit label

3. `MacroProgressSection(macros: MacroTargets)` — 4 horizontal `ProgressView` bars for Protein / Carbs / Fat / Calories; shows `consumed / effective` and remaining

4. `TodayMealsPreview(meals: [MealPlanEntry])` — compact list, each row: meal type chip + recipe name + kcal

5. `DashboardView` — `NavigationStack` → `ScrollView(.vertical)` → `VStack(spacing: 20)` → above components. Pull-to-refresh via `.refreshable {}`. Offline banner when `APIError.notConnectedToTailscale`. `redacted(reason: .placeholder)` while loading.

**Future-proofing**: `ReadinessRingView` accepts `factors` array — B-6 widget reuses the same view in a simplified form. `MacroProgressSection` is self-contained — B-5 (`MealPrepView`) will embed it at the top.

**Done when**: `DashboardView` previews in Xcode with mock data and renders real data when connected to healthOS via Tailscale.

---

## B-3

### HealthKit: HealthKitManager + Server Sync

**Status**: `[ ]`  
**Session estimate**: 40 min  
**Folders**: `HealthOSApp/HealthOSApp/Services/`

**Depends on**: B-1 (APIClient.logMetric)

**HealthKit types to READ** (map to healthOS metric_type):
| HealthKit type | `metric_type` | unit |
|---|---|---|
| `.bodyMass` | `weight` | `kg` |
| `.restingHeartRate` | `resting_hr` | `bpm` |
| `.activeEnergyBurned` | `active_energy` | `kcal` |
| `.stepCount` | `steps` | `steps` |
| `.sleepAnalysis` (`.asleep`) | `sleep_hrs` | `hrs` |

**Create `HealthKitManager.swift`**:
- `requestAuthorization() async throws` — request read access for all 5 types
- `syncToday() async` — for each type, query HK for today's value, call `APIClient.shared.logMetric()`, store `lastSyncDate` in `UserDefaults`
- Deduplication: skip sync if `UserDefaults["lastSyncDate"] == today` (only sync once per day unless forced)
- `forceSyncToday() async` — bypass dedup check (called on pull-to-refresh in DashboardView)

**HealthKit WRITE** (workouts logged in app → Apple Health):
- Call from `ActiveWorkoutView` when workout is finished (B-4)
- `func saveWorkoutToHealthKit(name: String, start: Date, end: Date, energyKcal: Double?) async throws`
- Creates `HKWorkout` with `.traditionalStrengthTraining` activity type

**Call from `HealthOSApp.swift`**:
```swift
.task {
    try? await HealthKitManager.shared.requestAuthorization()
    await HealthKitManager.shared.syncToday()
}
```

**Done when**: After opening the app, weight logged in Apple Health today appears in `GET /api/v1/metrics?type=weight&days=1` response from the server.

---

## B-4

### SwiftUI: ActiveWorkoutView + Live Activity

**Status**: `[ ]`  
**Session estimate**: 90 min  
**Folders**: `HealthOSApp/HealthOSApp/Views/Workouts/`, `HealthOSApp/HealthOSApp/Widgets/`

**Depends on**: B-1 (APIClient), B-3 (HealthKit write)

**API endpoints used** (add v1 mirrors to `healthOS/web/app.py` if missing):
- `GET /api/v1/templates` → list of `{id, name, exercise_count}`
- `GET /api/v1/templates/{id}` → `{name, exercises: [{exercise_id, exercise_name, target_sets, target_reps, target_weight}]}`
- `POST /api/v1/workouts/start` body `{template_id?, name?}` → `{log_id}`
- `POST /api/v1/workouts/{log_id}/sets` body `{exercise_id, set_number, weight, reps, rir}` → `{id, volume}`
- `PUT /api/v1/workouts/{log_id}/finish`
- `GET /api/v1/exercises/{id}/history?limit=5` → last 5 sets (ghost values)

**Live Activity** — `WorkoutLiveActivity.swift`:
```swift
struct WorkoutAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var exerciseName: String
        var setNumber: Int
        var totalSets: Int
        var restSecondsRemaining: Int
    }
    var workoutName: String
}
```
- Compact leading: dumbell SF Symbol + exercise name (truncated)
- Compact trailing: rest timer countdown `MM:SS`
- Expanded: full exercise name, last logged weight × reps, timer, Skip Rest button

**`ActiveWorkoutView`** features:
- Template picker sheet on launch
- Exercise list (from template), each expandable with set rows
- Per-set row: weight `TextField` (kg), reps `Stepper`, RIR slider 0–4
- Ghost values shown as `.placeholder` text from exercise history
- Rest timer: auto-start on set log, 90s default, `+30s` tap button
- `Finish Workout` → `PUT .../finish` → `saveWorkoutToHealthKit()` → dismiss Live Activity

**Done when**: A full workout can be logged from template selection → sets → finish. Live Activity appears on Lock Screen during rest periods and dismisses when workout finishes.

---

## B-5

### SwiftUI: MealPrepView + Inventory

**Status**: `[ ]`  
**Session estimate**: 60 min  
**Folders**: `HealthOSApp/HealthOSApp/Views/Nutrition/`

**Depends on**: B-1 (APIClient), B-2 (MacroProgressSection reused here), A-3 (inventory API)

**API endpoints used**:
- `GET /api/v1/inventory` → `[InventoryItem]`
- `POST /api/v1/inventory/{id}/consume` body `{servings, meal_type}`
- `GET /api/v1/macros/today` → `MacroTargets`
- `GET /api/v1/meal-plan/week` → `[MealPlanEntry]`

**View sections** (in a single `ScrollView`):

1. **Macro Summary** — reuse `MacroProgressSection` from B-2 (pass `macroTargets` from `getMacrosToday()`)

2. **⚠️ Expiring Soon** — horizontal scroll of red-tinted cards for items where `expiringSoon == true`

3. **Freezer** — card grid (2 columns, `LazyVGrid`) of items where `storageType == "freezer"`. Each card: item name, protein badge, portions left, `Eat 1 Portion` button.

4. **Fridge** — same card style, items where `storageType == "fridge"`, expiry date shown.

5. **This Week's Meal Plan** — 7-column horizontal scroll. Each column = one day (Mon–Sun). Rows = breakfast / lunch / dinner / snack. Each cell: recipe name chip.

**UX**: `Eat 1 Portion` button uses optimistic UI — decrement `portionsLeft` locally immediately, then call API. On failure, revert and show toast.

**Consume confirmation sheet**: shows macros being logged (protein / kcal) and meal type picker before confirming.

**Done when**: Tapping "Eat 1 Portion" on a freezer item updates the server inventory (verify via `GET /api/v1/inventory`), today's macro totals update, and the portion count decrements on screen.

---

## B-6

### WidgetKit: Readiness + Macro Interactive Widgets

**Status**: `[ ]`  
**Session estimate**: 60 min  
**Folders**: `HealthOSApp/HealthOSApp/Widgets/`

**Depends on**: B-1 (response models), B-2 (ReadinessRingView style reference)

**App Group**: `group.com.healthos.shared` — must be enabled in both the main app and the widget extension targets in Xcode.

**Data flow**: Main app saves latest `ReadinessScore` and `MacroTargets` to `UserDefaults(suiteName: "group.com.healthos.shared")` as JSON after every API refresh. Widget reads from the same shared UserDefaults — no network calls in widget process.

**Widget 1 — Readiness (Small)**:
- Provider refreshes every 60 min
- Displays: score number (large, colour-coded), label ("Excellent" etc.), 3 small badges: Sleep / HRV / Resting HR factors

**Widget 2 — Macro Bars (Medium, Interactive iOS 17+)**:
- Displays: 4 horizontal progress bars (Protein / Carbs / Fat / Calories)
- Each shows `consumed / effective` and remaining amount
- Interactive button: `+💧 250ml` — fires `LogWaterIntent: AppIntent`

**`LogWaterIntent`**:
```swift
struct LogWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "Log 250ml Water"
    func perform() async throws -> some IntentResult {
        // Read current water total from shared UserDefaults
        // Increment by 250ml
        // POST to /api/v1/metrics with metric_type="water_ml"
        // Update shared UserDefaults so widget refreshes
        return .result()
    }
}
```

**Done when**: Both widgets appear in the iOS widget gallery. Readiness widget shows current score. Tapping `+💧` on macro widget logs 250ml and updates the displayed water total.

---

## B-7

### App Intents: Siri Shortcuts

**Status**: `[ ]`  
**Session estimate**: 30 min  
**Folders**: `HealthOSApp/HealthOSApp/Intents/`

**Depends on**: B-1 (APIClient)

**Create `HealthOSIntents.swift`** with 4 App Intents:

1. `LogWeightIntent` — `@Parameter var weightKg: Double` → calls `APIClient.shared.logMetric(type: "weight", value: weightKg, unit: "kg")` → returns dialog `"Logged \(weightKg)kg"`

2. `ReadinessQueryIntent` — calls `APIClient.shared.getReadinessToday()` → returns dialog `"Your readiness score today is \(score) — \(label)"`

3. `LogWaterIntent` — same as B-6 interactive button — increments water by 250ml (or `@Parameter var amountMl: Int`)

4. `MealSuggestionIntent` — calls `APIClient.shared.chatWithAI(message: "What should I eat for dinner based on my remaining macros today?")` → speaks the AI response via `IntentResult` dialog

**Create `HealthOSShortcuts.swift`**:
```swift
struct HealthOSShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: LogWeightIntent(),
            phrases: ["Log my weight in \(.applicationName)",
                      "Update weight in \(.applicationName)"])
        AppShortcut(intent: ReadinessQueryIntent(),
            phrases: ["What's my readiness in \(.applicationName)",
                      "How recovered am I"])
    }
}
```

**Done when**: Saying "Hey Siri, log my weight as 79kg in HealthOS" successfully calls the server and Siri reads back the confirmation.

---

## C-1

### Server: Podcast Ingestion + pgvector Knowledge Store

**Status**: `[ ]`  
**Session estimate**: 60 min  
**Folders**: `healthOS/services/`, `healthOS/scripts/`, `healthOS/db/`

**Prerequisites**:
- `ollama pull nomic-embed-text` on Mac (100.76.139.41)
- `pip install openai-whisper pgvector` in `healthOS/venv/`

**Append to `healthOS/db/schema.sql`**:
```sql
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS health.knowledge_chunks (
    id          SERIAL PRIMARY KEY,
    source_name VARCHAR(200) NOT NULL,
    chunk_index INT NOT NULL,
    content     TEXT NOT NULL,
    embedding   vector(768),    -- nomic-embed-text output dimension
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_knowledge_embedding
    ON health.knowledge_chunks USING ivfflat (embedding vector_cosine_ops)
    WITH (lists = 100);
```

**Create `healthOS/scripts/ingest_podcast.py`**:
- Usage: `python scripts/ingest_podcast.py path/to/file.mp3 --name "source_name"`
- Step 1: Transcribe with `whisper.load_model("base").transcribe(path)["text"]`
- Step 2: Chunk transcript at sentence boundaries into ~500-char pieces with 50-char overlap
- Step 3: For each chunk, POST to `http://100.76.139.41:11434/api/embeddings` body `{"model": "nomic-embed-text", "prompt": chunk_text}` → get `embedding` float list
- Step 4: INSERT into `health.knowledge_chunks (source_name, chunk_index, content, embedding)`

**Create `healthOS/services/ear_coach.py`**:
```python
async def get_workout_cue(conn, exercise: str, context: str) -> str:
    """Retrieve relevant podcast coaching knowledge and synthesise a cue."""
    # 1. Embed the query: POST to Ollama embeddings endpoint
    # 2. Query: SELECT content FROM health.knowledge_chunks ORDER BY embedding <=> query_vector LIMIT 3
    # 3. Build prompt: "You are a strength coach. Knowledge: {chunks}. Context: {exercise} {context}. Give one coaching cue under 40 words."
    # 4. Call Ollama chat endpoint (same as ai_coach.py pattern)
    # 5. Return response string
```

**Add to `healthOS/web/app.py`**:
```python
from services.ear_coach import get_workout_cue

@app.get("/api/v1/ear-coach", dependencies=[Depends(require_api_key)])
async def v1_ear_coach(exercise: str = "", rir: int = 2, weight: float = 0, reps: int = 0):
    context = f"weight={weight}kg, reps={reps}, RIR={rir}"
    with get_conn() as conn:
        cue = await get_workout_cue(conn, exercise, context)
    return JSONResponse({"cue": cue})
```

**Done when**: `python scripts/ingest_podcast.py test.mp3 --name test` populates `health.knowledge_chunks`. `GET /api/v1/ear-coach?exercise=squat&rir=1&weight=120&reps=5` returns `{"cue": "..."}` with a non-empty string.

---

## C-2

### Swift: AudioCoachManager + AirPods Integration

**Status**: `[ ]`  
**Session estimate**: 45 min  
**Folders**: `HealthOSApp/HealthOSApp/Services/`

**Depends on**: B-1 (APIClient, BASE_URL, API_KEY), B-4 (ActiveWorkoutView integration point), C-1 (ear-coach endpoint live)

**Create `AudioCoachManager.swift`**:
- `AVSpeechSynthesizer` + `AVAudioSession` with `.duckOthers` option
- Voice: `AVSpeechSynthesisVoice(identifier: "com.apple.voice.enhanced.en-GB.Daniel")` (UK English Siri-style Neural)
- Rate: `0.50` (slightly slower — legible in loud gym environments)
- `func speak(_ text: String)` — activates audio session with duck others, fires utterance
- `func fetchAndSpeakCue(exercise: String, rir: Int, weight: Double, reps: Int) async` — calls `/api/v1/ear-coach` endpoint, then calls `speak()`
- `AVSpeechSynthesizerDelegate.speechSynthesizer(_:didFinish:)` — deactivates audio session, sets `isSpeaking = false`

**Integration in `ActiveWorkoutView`** (from B-4):
After a set is logged and rest timer starts:
```swift
Task {
    await AudioCoachManager.shared.fetchAndSpeakCue(
        exercise: currentExercise.name,
        rir: loggedRIR, weight: loggedWeight, reps: loggedReps
    )
}
```

**Done when**: After logging a squat set in the Active Workout view, a coaching cue plays through AirPods within 5 seconds. Background music ducks during speech and returns to full volume after the cue finishes.
