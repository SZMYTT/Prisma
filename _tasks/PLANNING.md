# PLANNING.md — How to Author New Tasks in This System

<!--
  READ THIS if you are an AI agent that has been asked to "plan" something,
  "add it to the task queue", or "break this feature into steps".
  This is the authoring guide — follow it exactly.
-->

This file tells any AI agent (Claude Code, Antigravity, local models) how to
**create** new steps in this task queue system. For how to *execute* steps,
see `_tasks/README.md`.

---

## Core Principle: One Step = One Quota Session

A step must be completable in a single uninterrupted LLM session (~5 hours,
~50 turns). When breaking down a feature, size each step so:
- It touches **one concern** (one service file, one view, one schema change)
- It has a **single verifiable outcome** (the "Done when:" line)
- It carries **all context inside itself** — no cross-reading required during execution

If a feature would take 3 sessions, it becomes 3 steps, not 1.

---

## Step 1 — Create or locate the project detail file

New project → create `_tasks/<ProjectName>.md`
Existing project → open its existing `_tasks/<ProjectName>.md`

Use lowercase+camelCase for filenames: `healthOS.md`, `prismaOS.md`, `nnlos.md`

---

## Step 2 — Write each step using this exact template

Copy this block for every step. Fill in every field. Do not omit any field.

```markdown
## <STEP-ID>

### <Short title — verb + noun>

**Status**: `[ ]`
**Session estimate**: <15 | 30 | 45 | 60 | 90> min
**Folders**: `<comma-separated list of directories to touch>`

**Depends on**: <step ID this requires to be [x] first, or "None">

**Context — what already exists**:
<2-5 bullet points describing the exact current state of relevant files,
table columns, function signatures, or API routes. Be specific — the
executing agent will NOT re-read the codebase during this step.>

**What to build**:
<Precise description of what to create or change. Include:
- Exact file paths to create or modify
- Function signatures with parameter types
- SQL if schema changes are needed
- Code templates for non-trivial logic
- API endpoint shapes (method, path, request body, response shape)
Do NOT leave anything vague. The agent must be able to execute this
without asking any questions.>

**Future-proofing**:
<1-3 bullet points noting what this step intentionally leaves for later,
and what hooks/patterns to include now to make the NEXT step easier.
Example: "Add `source` column as VARCHAR(50) — step X-3 will filter by it.">

**Done when**: <Single testable command or observation that proves completion.>
```

---

## Step 3 — Add the step to TODO.md

Open `../TODO.md` and add a line to the correct project section:

```markdown
- [ ] **<STEP-ID>** <Short title> → [`_tasks/<ProjectName>.md#<step-id-lowercase>`](_tasks/<ProjectName>.md#<step-id-lowercase>)
```

**Anchor format**: The anchor in the link must be the step ID lowercased with hyphens.
`## A-3` → `#a-3`, `## B-1` → `#b-1`

### If it's a new project entirely, add a new section to TODO.md:

```markdown
## 🔵 <ProjectName> — <Feature Area>

> **Context**: <One sentence about what this project is and where its files live.>
> Full step context: `_tasks/<ProjectName>.md`

- [ ] **A-1** <First step title> → [`_tasks/<ProjectName>.md#a-1`](_tasks/<ProjectName>.md#a-1)
- [ ] **A-2** <Second step title> → [`_tasks/<ProjectName>.md#a-2`](_tasks/<ProjectName>.md#a-2)
```

Use emoji to colour-code priority:
- 🔴 Critical / currently active
- 🟡 Next up
- 🟢 Planned / future
- 🔵 New project, not yet started
- ⚪ Low priority / parked

---

## Step 4 — Register the file in _tasks/README.md

Add a row to the table at the bottom:

```markdown
| `<ProjectName>.md` | <ProjectName> — <Feature description> | <Step range e.g. A-1 through B-3> |
```

---

## Sizing Guide — How Long Should Each Step Take?

| Work type | Estimated session time |
|-----------|----------------------|
| Schema-only change (SQL + migration) | 15 min |
| Single Python service file (<150 lines) | 20–30 min |
| API routes wiring (4–6 endpoints) | 30 min |
| Complex service with algorithms | 45–60 min |
| Single SwiftUI view (simple) | 45 min |
| Single SwiftUI view (complex, charts, animations) | 60–90 min |
| Xcode project setup + boilerplate | 45 min |
| WidgetKit or ActivityKit extension | 60 min |
| Full pipeline (ingest + embed + query) | 60 min |
| App Intents / Siri integration | 30 min |

If your estimate exceeds 90 min, **split the step**.

---

## What Makes a Good "Done When:" Line?

It must be:
- **Runnable by the agent without human input** — a curl command, a psql query, an Xcode build check
- **Binary** — it either passes or it doesn't
- **Specific** — not "it works" but "returns HTTP 200 with key X in the JSON body"

**Good examples**:
- `curl http://localhost:4002/api/inventory` returns `[]` (empty list, HTTP 200)
- `\d health.meal_prep_inventory` shows the table in psql with no errors
- `from services.inventory import get_available` imports cleanly from `healthOS/web/app.py`
- Both widgets appear in the iOS widget gallery and display current data
- After logging a squat set, a coaching cue plays through AirPods within 5 seconds

**Bad examples**:
- "The feature works correctly" ← too vague
- "Daniel confirms it looks good" ← requires human
- "Tests pass" ← only valid if the step explicitly includes writing tests

---

## Example: Planning a brand-new feature from scratch

If Daniel says: *"Plan adding a daily water tracking feature to healthOS"*

You would:

1. Break it into steps:
   - Schema: add `water_ml` to `health.metrics` (already exists — skip to API)
   - API: `GET /api/v1/water/today` + `POST /api/v1/water/log`
   - Web UI: water progress bar on dashboard + quick-log buttons (+250ml)
   - Swift: water tile in DashboardView + widget interactive button
   - Siri: `LogWaterIntent` app intent

2. Write each step in `_tasks/healthOS.md` with the full template above

3. Add lines to `TODO.md` under the healthOS section

4. Tell Daniel: *"I've added 4 steps to the queue starting at step X-N. The first one will be picked up next session."*

---

## Local Model Compatibility

See `_tasks/LOCAL_MODELS.md` for guidance on using smaller/local LLMs with this system.
The short answer: the file format works with any model, but step sizing
and context embedding must be adjusted for models with smaller context windows.
