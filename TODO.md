# Agent To-Do Queue
<!--
  Claude Code: Read this file at the START of every session before doing anything else.
  Find the FIRST [ ] item across all sections. Read its linked _tasks file for full context.
  Mark [/] BEFORE starting work. Mark [x] only after the "Done when:" condition passes.
  Never skip steps. Never execute steps out of order within a project.
-->

## Queue Rules

- Complete **ONE step per session** (steps are sized for a single quota window)
- Mark `[/]` **before** starting — if a session crashes, the state is clear
- Mark `[x]` only after the `Done when:` condition in the step detail passes
- If blocked by missing info or a dependency, mark `[!]` and add a one-line note
- Steps within a project must run **in order** — steps across projects are independent

---

## 🔴 healthOS — Meal Prep & Inventory (Phase A)

> **Context**: healthOS runs at port 4002. DB is `health.*` schema in systemos-postgres (port 5433).  
> All services are in `healthOS/services/`, API routes in `healthOS/web/app.py`.  
> Full step context: `_tasks/healthOS.md`

- [x] **A-1** Schema: `meal_prep_inventory` + `macro_day_templates` tables → [`_tasks/healthOS.md#A-1`](_tasks/healthOS.md#a-1)
- [x] **A-2** Service: `inventory.py` — batch cook vault business logic → [`_tasks/healthOS.md#A-2`](_tasks/healthOS.md#a-2)
- [x] **A-3** API: Inventory CRUD routes + `meal_logs` macro columns → [`_tasks/healthOS.md#A-3`](_tasks/healthOS.md#a-3)
- [x] **A-4** Service: `nutrition_optimizer.py` + `GET /api/v1/macros/today` → [`_tasks/healthOS.md#A-4`](_tasks/healthOS.md#a-4)
- [x] **A-5** Fitbit: outbound food log sync on consume event → [`_tasks/healthOS.md#A-5`](_tasks/healthOS.md#a-5)



## 🟡 healthOS — Native Swift iOS App (Phase B)

> **Context**: Xcode project lives at `HealthOSApp/` (sibling of `healthOS/`).  
> API base: `http://100.76.139.41:4002` via Tailscale. All `/api/v1/*` need `Authorization: Bearer <API_KEY>`.  
> Full step context: `_tasks/healthOS.md`

- [ ] **B-1** Xcode: Project skeleton + `APIClient.swift` + all Codable response models → [`_tasks/healthOS.md#B-1`](_tasks/healthOS.md#b-1)
- [ ] **B-2** SwiftUI: `DashboardView` — readiness ring, vitals tiles, macro bars → [`_tasks/healthOS.md#B-2`](_tasks/healthOS.md#b-2)
- [ ] **B-3** HealthKit: `HealthKitManager.swift` — read + push to server on launch → [`_tasks/healthOS.md#B-3`](_tasks/healthOS.md#b-3)
- [ ] **B-4** SwiftUI: `ActiveWorkoutView` + Live Activity / Dynamic Island → [`_tasks/healthOS.md#B-4`](_tasks/healthOS.md#b-4)
- [ ] **B-5** SwiftUI: `MealPrepView` — inventory grid + one-tap consume → [`_tasks/healthOS.md#B-5`](_tasks/healthOS.md#b-5)
- [ ] **B-6** WidgetKit: Readiness (small) + Macro bars (medium) interactive widgets → [`_tasks/healthOS.md#B-6`](_tasks/healthOS.md#b-6)
- [ ] **B-7** App Intents: Siri shortcuts — log weight, readiness query, log water, meal suggest → [`_tasks/healthOS.md#B-7`](_tasks/healthOS.md#b-7)

## 🟢 healthOS — AI Ear Coach (Phase C)

> **Context**: Ollama at `http://100.76.139.41:11434`. Requires `pgvector` extension in DB.  
> New endpoint needed: `GET /api/v1/ear-coach`. Full step context: `_tasks/healthOS.md`

- [ ] **C-1** Server: Podcast ingestion pipeline + pgvector knowledge store → [`_tasks/healthOS.md#C-1`](_tasks/healthOS.md#c-1)
- [ ] **C-2** Swift: `AudioCoachManager.swift` + AirPods audio ducking → [`_tasks/healthOS.md#C-2`](_tasks/healthOS.md#c-2)

---

## ✅ Completed

<!-- Move [x] items here when a full phase is done to keep the active queue clean -->

- [x] **Phase 1** healthOS restore from archive + schema applied (32 tables)
- [x] **Phase 2** Fitbit Air integration — sleep stages, SpO2, HRV, AZM (7 parallel API calls)
- [x] **Phase 3** Readiness score engine (`services/readiness.py`) + meal planner
- [x] **Phase 5** Dashboard overhaul — readiness hero card, factor bars, meal plan snippet
- [x] **Phase 6** AI layer — chat, weekly summary, pattern detection, recommendations
- [x] **Phase 7** External API (`/api/v1/*`) + Bearer key auth middleware
