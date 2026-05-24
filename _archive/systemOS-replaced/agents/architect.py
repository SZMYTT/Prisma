"""
Architect / Project Manager Agent

Takes a large, high-level coding request (e.g., "Build an MRP system for a bakery")
and breaks it down into a comprehensive implementation plan.
It then extracts atomic coding tasks from that plan and pushes them into
the orchestrator queue so the coder agent can build them one by one.

Status lifecycle for this task:
  running → [generates plan] → [pushes sub-tasks] → awaiting_children
"""

import json
import logging
import re
from typing import Any

from systemOS.llm import complete_ex
from systemOS.services.queue import add_task, set_task_status
from systemOS.config.models import get_model

logger = logging.getLogger(__name__)


_ARCHITECT_PROMPT = """You are the Lead Architect and Project Manager for a high-end software ecosystem.
The user wants to build a new feature or project. 

Your job is to:
1. Write a high-level architecture and implementation plan.
2. Break that plan down into a sequence of ATOMIC, specific coding tasks.
   Each task should be something a junior developer (or a coding agent) can complete in one go.

Think step-by-step in a <thought> block about the requirements.
Then output your plan in a <plan> block.

Finally, you MUST output the atomic coding tasks as a JSON array inside a <tasks> block.
Each task in the JSON array must have:
- "title": A short name for the task
- "description": Extremely specific instructions on what needs to be coded. Mention file paths, DB schemas, and expected outputs. Include all context the coder will need.
- "module": The systemOS project directory this belongs to (e.g., "bakeryOS", "prismaOS").

Example output format:
<thought>
...
</thought>
<plan>
...
</plan>
<tasks>
[
  {
    "title": "Create DB Schema",
    "description": "Modify bakeryOS/db/schema.sql to include an orders table and an ingredients table...",
    "module": "bakeryOS"
  },
  {
    "title": "Build Orders API",
    "description": "In bakeryOS/web/app.py, create a POST /api/orders route that inserts into the DB...",
    "module": "bakeryOS"
  }
]
</tasks>
"""


async def run_architect_task(task: dict, routing: dict) -> None:
    """Run the Project Manager breakdown."""
    task_id = task["id"]
    workspace = task.get("workspace", "system")
    user_name = task.get("user_name", "system")
    input_text = task.get("input", "")
    target_module = task.get("module", "")

    logger.info("[ARCHITECT] Starting breakdown for task %s", task_id[:8])
    await set_task_status(task_id, "running", output="Drafting implementation plan and breaking down tasks...")

    try:
        model_cfg = get_model(routing.get("model_key", "research"))
        
        # 1. Generate the plan and tasks
        messages = [
            {"role": "user", "content": f"Project target module: {target_module}\n\nRequirements:\n{input_text}"}
        ]
        
        result = await complete_ex(
            messages=messages,
            system=_ARCHITECT_PROMPT,
            fast=False,
            model=model_cfg.get("model"),
            max_tokens=24000,
            num_ctx=26624,
        )
        output_text = result["text"]
        
        # 2. Parse the output
        plan_match = re.search(r"<plan>(.*?)</plan>", output_text, re.DOTALL)
        tasks_match = re.search(r"<tasks>(.*?)</tasks>", output_text, re.DOTALL)
        
        plan = plan_match.group(1).strip() if plan_match else "No plan generated."
        tasks_json = tasks_match.group(1).strip() if tasks_match else "[]"
        
        try:
            tasks_list = json.loads(tasks_json)
        except json.JSONDecodeError:
            logger.error("[ARCHITECT] Failed to parse tasks JSON: %s", tasks_json)
            tasks_list = []

        if not tasks_list:
            await set_task_status(
                task_id, 
                "failed", 
                output=f"Architect failed to generate valid sub-tasks.\n\nRaw output:\n{output_text}",
                tokens_used=result["tokens"]["total"],
                model=result["model"],
            )
            return

        # 3. Push sub-tasks to the queue
        for subtask in tasks_list:
            title = subtask.get("title", "Coding task")
            desc = subtask.get("description", "")
            mod = subtask.get("module", target_module)
            
            # Sub-tasks go directly to the 'approved' state conceptually, 
            # but our queue_lane logic pushes them through add_task.
            # We'll queue them, and they'll await approval or auto-run if risk=internal.
            
            await add_task(
                workspace=workspace,
                user=user_name,
                task_type="code",
                risk_level="internal",  # Auto-approve code tasks
                module=mod,
                input=f"Task: {title}\n\nInstructions:\n{desc}\n\nOverall Context:\n{plan}",
                trigger_type="architect_breakdown",
                parent_task_id=task_id,
            )

        logger.info("[ARCHITECT] Pushed %d sub-tasks for %s", len(tasks_list), task_id[:8])

        # 4. Update the parent task
        # Instead of 'done', we mark it as 'awaiting_children'. 
        # queue.py's set_task_status will automatically mark it 'approved'/'done' when all children complete.
        await set_task_status(
            task_id, 
            "awaiting_children", 
            output=f"**Implementation Plan**\n\n{plan}\n\n**Generated {len(tasks_list)} sub-tasks.**",
            tokens_used=result["tokens"]["total"],
            model=result["model"],
        )

    except Exception as e:
        logger.error("[ARCHITECT] Error during breakdown: %s", e, exc_info=True)
        await set_task_status(task_id, "failed", output=f"Architect exception: {e}")
