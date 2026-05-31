# systemOS Grid Task Queue (GTQ) & WebUI — Version 2.0 Specifications

This specification defines **Version 2.0 (Grid Hub V2)**, turning the Grid Task Queue into a highly sophisticated **Grid Command Center & Multi-Agent Swarm Coordinator**. 

It includes upgraded visual designs, detailed token and execution analytics, deep **Hermes Agent integration**, and configurable category settings.

---

## 1. Upgraded Cyberpunk Obsidian Theme (Visual Identity)

We shift from standard dark mode to a premium **Obsidian Cyberpunk Terminal** theme. It uses deep obsidian blacks, highly contrasting neons, translucent glass panels, and glow effects defined as native CSS variables.

```
┌────────────────────────────────────────────────────────────────────────┐
│  Fleet Command  ·  Global Queue  ·  Swarm Analytics  ·  Hermes Portal   │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│   Fleet Status: [ONLINE]          Active Workers: [ 3 ]                │
│                                                                        │
│   +-------------------------+      +-------------------------------+   │
│   | Node: Mac Studio        |      | Node: Gaming PC               |   │
│   | VRAM: [|||||||||..] 78% |      | VRAM: [|||||||||||] 100%      |   │
│   | State: IDLE             |      | State: BUSY (Image Gen)       |   │
│   +-------------------------+      +-------------------------------+   │
│                                                                        │
│   Active Task Swarm Ledger:                                            │
│   +----------------------------------------------------------------+   │
│   | ID    | Project   | Cat    | Status    | Speed  | Total Tokens |   │
│   +-------+-----------+--------+-----------+--------+--------------+   │
│   | cc95  | store-v2  | hermes | [RUNNING] | 42 t/s | 14,200 tok   |   │
│   | a8e1  | retail    | coding | [PENDING] | --     | --           |   │
│   +----------------------------------------------------------------+   │
│                                                                        │
└────────────────────────────────────────────────────────────────────────┘
```

### CSS `@theme` variables (in `src/index.css`)
```css
@theme {
  --color-background: #050507;               /* Ultra-deep Obsidian black */
  --color-card: rgba(10, 10, 14, 0.85);        /* High-opacity translucent card */
  --color-border: rgba(0, 240, 255, 0.15);     /* Cyber Cyan border accent */
  
  --color-cyber-neon-cyan: #00f0ff;          /* Glowing Electric Cyan */
  --color-cyber-neon-green: #00ff66;         /* Laser-glowing Cyber Emerald */
  --color-cyber-neon-pink: #ff0055;          /* Glowing Laser Rose (Error/Preempt) */
  --color-cyber-neon-gold: #ffcc00;          /* Solar Gold (Warning/LOCKED) */
}
```

---

## 2. Advanced Task Metrics & Token Analytics

To give you precise visibility into model efficiency, speed, and VRAM utilization, the queue data model and UI are upgraded to track **Rich Token Metrics**.

### Database Schema Updates (SQL DDL Migration)
We add performance tracking columns to `grid.grid_tasks`:
```sql
ALTER TABLE grid.grid_tasks
ADD COLUMN prompt_tokens INT DEFAULT 0,
ADD COLUMN completion_tokens INT DEFAULT 0,
ADD COLUMN total_tokens INT DEFAULT 0,
ADD COLUMN tokens_per_sec FLOAT DEFAULT 0.0,
ADD COLUMN duration_ms INT DEFAULT 0;
```

### UI Features
* **Model Speed Meter:** Real-time throughput tracker (e.g., `52.4 t/s`) displaying the speed of active tasks.
* **Token Balance Sheet:** Breakdown of `Prompt` vs. `Completion` tokens in the details drawer, along with estimated task compute efficiency.
* **Analytics Rollup Sparklines:** Linear graphs displaying collective token counts processed by the fleet over 24 hours.

---

## 3. Dynamic Multi-Category Configurations

Instead of rigid `coding` and `image_gen` rules, V2.0 supports five distinct categories with custom parameters editable directly in the UI dashboard.

### Active Categories:
1. **`reasoning` (Thinker/Planner):** Handles deep Chain-of-Thought orchestration. Capped at high context windows (e.g. `32k+` context).
2. **`coding` (Developer/Executor):** Optimized for syntactical code writing and linting.
3. **`image_gen` (Creative Diffusers):** Triggers image pipelines (e.g. FLUX, SDXL).
4. **`creative_copy` (Copywriting/Marketing):** Fast, low-latency text models for social post generations.
5. **`hermes_agent` (Autonomous Swarm):** Multi-turn agent loops running complex workflows.

### New Category Control Tab:
A visual management interface enabling you to customize parameters per category:
* **System Prompt Override:** Default system prompt given to models executing tasks in this category.
* **Affinity Hardware Tags:** Pin the category to specific capabilities (e.g., `reasoning` always maps to `llm_31b` or `llm_26b`).
* **Retry Boundaries:** Maximum failover retries (1 to 5) before a task is forced to `FAILED` status.

---

## 4. Deep Hermes Agent Swarm Integration

The signature upgrade of V2.0 is the deep, native integration of your **Hermes Agent** (`~/.hermes/hermes-agent`) into the Grid Task Queue.

```
                    +-----------------------------+
                    | Central Grid Hub            |
                    | (Task: Category = 'hermes') |
                    +--------------+--------------+
                                   |
                                   | 1. Claim task
                                   v
                    +--------------+--------------+
                    | Node Worker Daemon          |
                    +--------------+--------------+
                                   |
                                   | 2. POST /api/session
                                   v
                    +--------------+--------------+
                    | Local Hermes Gateway        |
                    | (Executes Soul / Commands)  |
                    +-----------------------------+
```

### The Worker Pipeline (`worker.py` upgrades):
1. **The Claim:** The GTQ Spoke Worker locks and claims a task labeled `category = 'hermes_agent'`.
2. **Gateway Hooking:** The worker connects to the local **Hermes Gateway API** (`http://localhost:8000` or Tailscale address) and initializes a new agent session using the prompt payload and your configured `SOUL.md` profile.
3. **Active State Synchronization:**
   * While the Hermes Agent executes its multi-turn tool loops (e.g., terminal commands, search, file writes), the GTQ Worker polls the local `state.db` or `/api/session/status`.
   * It feeds live execution updates (e.g., *"Hermes called tool: run_command"*, *"Hermes wrote file: app.js"*) directly into `grid.grid_tasks.results`.
4. **Live Dashboard Visualizer:**
   * Inside the task detail drawer, a dedicated **Hermes Terminal Panel** renders the live, real-time thoughts (`<thought>`), memories, and active tool calls of the Hermes Agent as it executes.
   * You can see exactly what files your Hermes Agent is editing or what terminal commands it is executing in a premium dark-first workspace canvas!
