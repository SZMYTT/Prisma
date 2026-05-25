# systemOS Grid Task Queue (GTQ) WebUI — Engineering & Implementation Guide

This guide is a comprehensive specification to construct a centralized, highly interactive, premium dark-mode visual command center for the Grid Task Queue. 

It is designed to connect seamlessly with the FastAPI Hub (port 8600) and PostgreSQL database specified in `systemOS/GRID_QUEUE_IMPL.md`.

---

## 1. Upgraded System Architecture & Tech Stack

To deliver a premium, high-fidelity developer experience under real-time constraints, the UI and API are designed with event-driven streaming:

```
+-----------------------------------------------------------------------------------+
|                                 FASTAPI HUB (Port 8600)                           |
|                                                                                   |
|  +---------------------------+              +----------------------------------+  |
|  | pg_notify Trigger         |              | Server-Sent Events (SSE)         |  |
|  | task_channel/node_channel +=============>| GET /api/stream/events           |  |
|  +---------------------------+              +----------------+-----------------+  |
+--------------------------------------------------------------|--------------------+
                                                               |
                                                               | SSE Stream
                                                               v
+--------------------------------------------------------------+--------------------+
|                                  REACT VITE CLIENT                                |
|                                                                                   |
|  +---------------------------+              +----------------------------------+  |
|  | React Query Client        |              | useGridEvents()                  |  |
|  | Cache Invalidation        |<=============+ Custom Hook (SSE Event Listener) |  |
|  +-------------+-------------+              +----------------------------------+  |
|                |                                                                  |
|                v                                                                  |
|  +-------------+-------------+              +----------------------------------+  |
|  | fleetCommand View         |              | globalQueue View                 |  |
|  | (Distributed Node Cards)  |              | (shadcn Data Table & Actions)    |  |
|  +-------------+-------------+              +----------------+-----------------+  |
|                |                                             |                    |
|                v                                             v                    |
|  +-------------+-------------+              +----------------+-----------------+  |
|  | dagVisualizer (ReactFlow) |              | overrideCenter View              |  |
|  | (Interactive Dependency)  |              | (Global Burst Control Panel)     |  |
|  +---------------------------+              +----------------------------------+  |
+-----------------------------------------------------------------------------------+
```

### The Tech Stack
* **Framework:** React + TypeScript + Vite.
* **Styling (CSS):** Tailwind CSS + Lucide Icons + custom premium Glassmorphic CSS.
* **Component Library:** `shadcn/ui` (accessible, premium dark-mode custom-built elements: Data Tables, Dialogs, Radial Gauges, Hover Cards).
* **State & Data Fetching:** `@tanstack/react-query` for asynchronous caching and cache validation, coupled with browser-native **Server-Sent Events (SSE)**.
* **Flow & DAG Visualization:** `reactflow` (to render interactive node dependency graphs).

---

## 2. API Gateway Upgrades (FastAPI SSE Broker)

To feed the React frontend, the FastAPI backend (`systemOS/grid/hub.py`) needs a real-time event broker.

### File: `systemOS/grid/hub.py` (Additions)

```python
import asyncio
from typing import AsyncGenerator
from fastapi import APIRouter
from sse_starlette.sse import EventSourceResponse
from systemOS.grid import db

router = APIRouter()

# Keep track of active SSE listeners
class SSEBroker:
    def __init__(self):
        self.listeners: list[asyncio.Queue] = []

    def register(self) -> asyncio.Queue:
        q = asyncio.Queue()
        self.listeners.append(q)
        return q

    def remove(self, q: asyncio.Queue):
        if q in self.listeners:
            self.listeners.remove(q)

    def broadcast(self, event_type: str, data: dict):
        for q in self.listeners:
            q.put_nowait({"event": event_type, "data": data})

sse_broker = SSEBroker()

# Background task listening on Postgres NOTIFY
async def pg_event_listener(pool):
    async with pool.acquire() as conn:
        # Register channel listeners
        await conn.add_listener("task_channel", lambda *args: sse_broker.broadcast("task_updated", {"id": args[2]}))
        await conn.add_listener("override_channel", lambda *args: sse_broker.broadcast("override_triggered", {"payload": args[2]}))
        while True:
            await asyncio.sleep(1)

@router.get("/api/stream/events")
async def stream_events():
    """Server-Sent Events stream delivering 60fps database updates to the client."""
    q = sse_broker.register()
    async def event_generator() -> AsyncGenerator[dict, None]:
        try:
            while True:
                event = await q.get()
                yield {
                    "event": event["event"],
                    "data": json.dumps(event["data"])
                }
        except asyncio.CancelledError:
            sse_broker.remove(q)
            raise

    return EventSourceResponse(event_generator())
```

---

## 3. Premium Dashboard Views & Features

### View 1: Fleet Command (Node Manager)
A responsive grid showing active and inactive machines:
* **Cyberpunk Pulse Indicator:** Glowing green/red status rings showing `ONLINE` or `OFFLINE` based on `last_ping`.
* **VRAM Gauge:** A gorgeous semi-circular radial gauge showing local VRAM allocation (e.g., `38.2 GB / 64.0 GB (59% Used)`).
* **Warm Model Badges:** Badges for models currently loaded in VRAM (`gemma4:31b` [Warm], `flux-schnell` [Cold]).
* **Capabilities Pills:** Clean, custom-designed status badges for tags: `["llm_31b", "image_diffuser", "vlm_8b"]`.

### View 2: The Global Queue (Advanced Task Ledger)
An enterprise-grade data table implementing sorting, search, and filtering:
* **Real-time Synchronization:** Row animations (e.g., green highlight pulse) when tasks change states (e.g., `PENDING` -> `LOCKED` -> `RUNNING`).
* **Metadata Popovers:** Hover cards displaying full execution payloads and error metrics without leaving the queue view.
* **Priority Aging Tracker:** Visual countdown showing if a low-priority task is approaching an automatic aging bump.
* **Row Actions:**
  * **Bump Priority:** Sends `POST /api/tasks/{id}/bump` to increment priority by +10.
  * **Kill Task:** Sends `POST /api/tasks/{id}/kill` to force transition to `FAILED` and raise preemption interrupts.
  * **Requeue Task:** Sends `POST /api/tasks/{id}/requeue` to clear errors and reset status back to `PENDING`.

### View 3: DAG Dependency Canvas (Task Detail Panel)
A sliding panel containing the raw details and visual dependencies:
* **Interactive Graph:** Renders the task's parent and child relationships using `reactflow`.
* **Visual Status Nodes:** Nodes in the graph are custom React components matching database statuses (e.g., Completed = Emerald, Failed = Rose, Running = Cyberpunk Cyan Pulse).
* **Live Terminal Emulator:** An ANSI-formatted log container representing standard outputs or traceback logs if a task hits `FAILED`.

### View 4: System Control Center (Global Overrides)
A settings dashboard giving you macro control:
* **Active Queue Analytics:** Displays linear sparkline charts showing queue sizes over time.
* **Trigger Burst Mode Button:** A large, protected command button (with confirmation) to manually invoke `POST /api/override/burst`. Broadcasts `pg_notify` to immediately flush the image queue.
* **Global Project Kill-Switches:** A table of active projects with toggles to set `is_paused` in the database, allowing you to instantly pause development work on specific projects.

---

## 4. Phase-by-Phase Implementation Instructions

### Phase 1: Vite Bootstrap & UI Design System
* **Step 1:** Run `npm create vite@latest grid-ui -- --template react-ts` inside `/home/szmyt/server-services/systemOS/`.
* **Step 2:** Configure Tailwind CSS and set up the premium Dark-First design tokens in `tailwind.config.js` (defining terminal dark backgrounds `#09090b`, cyber cyan `#06b6d4`, and glowing border assets).
* **Step 3:** Install Lucide icons for high-quality dashboard iconography: `npm install lucide-react`.

### Phase 2: SSE Client & React Query Cache Bridge
* **Step 1:** Add the `pg_event_listener` and `/api/stream/events` endpoint inside `systemOS/grid/hub.py`.
* **Step 2:** Install TanStack React Query in the client: `npm install @tanstack/react-query`.
* **Step 3:** Implement the custom event hook `systemOS/grid-ui/src/hooks/useGridEvents.ts`:
  ```typescript
  import { useEffect } from 'react';
  import { useQueryClient } from '@tanstack/react-query';

  export function useGridEvents() {
    const queryClient = useQueryClient();

    useEffect(() => {
      const eventSource = new EventSource('/api/stream/events');

      eventSource.addEventListener('task_updated', (event) => {
        // Invalidate active task queries to trigger instant, smooth re-fetches
        queryClient.invalidateQueries({ queryKey: ['tasks'] });
      });

      eventSource.addEventListener('override_triggered', () => {
        queryClient.invalidateQueries({ queryKey: ['nodes'] });
      });

      return () => eventSource.close();
    }, [queryClient]);
  }
  ```

### Phase 3: Building Fleet & Queue Components
* **Step 1:** Build `NodeCard.tsx` implementing node statistics, green/red pulse animations, and capabilities.
* **Step 2:** Build `TaskTable.tsx` leveraging data filtering, row highlighting, and actions (Bump, Kill, Requeue).
* **Step 3:** Setup dynamic metrics dashboard reporting queue depths, total nodes online, and active VRAM consumption across the fleet.

### Phase 4: DAG Canvas & Override Center
* **Step 1:** Install `reactflow`: `npm install reactflow`.
* **Step 2:** Build `TaskDetailSidebar.tsx` displaying JSON payloads, ANSI tracebacks, and mapping parent/child dependencies into a responsive flowchart graph.
* **Step 3:** Implement the Override Control Center with the active queue depth gauges, project pause switches, and the Global Burst Mode executor button.
