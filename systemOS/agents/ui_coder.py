"""
systemOS/agents/ui_coder.py — UI generation agent.

Takes a task payload with a natural-language description, loads relevant vault
components as context, and has the coder model generate a complete React page.

Payload schema:
  {
    "prompt": "Build an inventory dashboard with a stats row and a product table",
    "page_type": "dashboard" | "landing" | "form" | "custom",  # optional hint
    "project_name": "nnl-inventory",                            # output folder name
  }

Results schema stored to DB:
  {
    "code": "...",           # full App.tsx content
    "css": "...",            # supplemental CSS (copy of _tokens.css + any extras)
    "output_path": "...",    # absolute path to written file
    "tokens": {...},
    "model": "...",
    "vault_files_used": [...],
  }
"""

import json
import logging
import os
from pathlib import Path

import asyncpg

from systemOS.llm import complete_ex

logger = logging.getLogger(__name__)

VAULT_DIR = Path(__file__).parent.parent / "sops" / "ui_vault"
OUTPUT_DIR = VAULT_DIR / "outputs"

# Map page type hints to the most relevant vault files
PAGE_TYPE_HINTS: dict[str, list[str]] = {
    "dashboard": ["page_shell.tsx", "stat_card.tsx", "data_table.tsx", "card.tsx", "badge.tsx"],
    "landing":   ["nav_bar.tsx", "hero_section.tsx", "card.tsx", "badge.tsx"],
    "form":      ["page_shell.tsx", "card.tsx", "form_row.tsx", "modal.tsx", "badge.tsx"],
    "custom":    ["page_shell.tsx", "stat_card.tsx", "data_table.tsx", "card.tsx",
                  "form_row.tsx", "badge.tsx", "hero_section.tsx", "nav_bar.tsx", "modal.tsx"],
}


def _load_vault_file(filename: str) -> str:
    path = VAULT_DIR / filename
    if path.exists():
        return path.read_text()
    return ""


def _build_context(vault_files: list[str]) -> str:
    parts = []
    for f in vault_files:
        content = _load_vault_file(f)
        if content:
            parts.append(f"=== {f} ===\n{content}")
    return "\n\n".join(parts)


async def _pick_vault_files(prompt: str, page_type: str) -> list[str]:
    """Fast model picks which vault files are needed for this specific prompt."""
    index = _load_vault_file("_index.md")
    if not index:
        return PAGE_TYPE_HINTS.get(page_type, PAGE_TYPE_HINTS["custom"])

    selection_prompt = (
        f"You are selecting React component files needed to build this UI:\n\n"
        f"Request: {prompt}\n\n"
        f"Available components:\n{index}\n\n"
        f"Reply with ONLY a JSON array of filenames needed, e.g.: "
        f'["page_shell.tsx", "stat_card.tsx", "card.tsx"]\n'
        f"Choose 3–6 most relevant files. No explanation."
    )

    try:
        result = await complete_ex(
            messages=[{"role": "user", "content": selection_prompt}],
            model="gemma4-moe:latest",
        )
        text = result["text"].strip()
        # Extract JSON array from response
        start = text.find("[")
        end = text.rfind("]") + 1
        if start >= 0 and end > start:
            files = json.loads(text[start:end])
            # Validate against what actually exists
            available = {f.name for f in VAULT_DIR.glob("*.tsx")}
            valid = [f for f in files if f in available]
            if valid:
                return valid
    except Exception as e:
        logger.warning("[ui_coder] Vault file selection failed, using defaults: %s", e)

    return PAGE_TYPE_HINTS.get(page_type, PAGE_TYPE_HINTS["custom"])


SYSTEM_PROMPT = """You are an expert React/TypeScript UI developer using the Forest Cream design system.
You will be given:
1. A request describing what UI to build
2. Vault component files — working building blocks that use Forest Cream CSS variables

Your job is to generate a complete, working App.tsx file that:
- Uses the vault components by copying/adapting their code inline (do not use import statements for vault files — inline everything into one file)
- Uses only React hooks (useState, useEffect, useCallback) — no external state libraries
- Uses the Forest Cream CSS variables (--c-gold, --c-success, --c-text-primary, etc.) for all colours
- Produces a visually polished, production-quality result
- Includes realistic placeholder data so the UI is immediately usable
- Uses TypeScript interfaces for all props and data shapes

Output ONLY the complete App.tsx code. No markdown fences. No explanation. Start with the imports line."""


async def run_ui_coder_task(task: asyncpg.Record, pool: asyncpg.Pool) -> None:
    """Main entry point called by worker.py for web_designer category tasks."""
    task_id = task["id"]

    async with pool.acquire() as conn:
        await conn.execute(
            "UPDATE grid.grid_tasks SET status = 'RUNNING'::grid.task_status WHERE id = $1",
            task_id,
        )

    payload = task["payload"]
    if isinstance(payload, str):
        payload = json.loads(payload)

    prompt       = payload.get("prompt", "")
    page_type    = payload.get("page_type", "custom")
    project_name = payload.get("project_name", f"ui-{str(task_id)[:8]}")

    logger.info("[ui_coder] Starting task %s — project=%s type=%s", task_id, project_name, page_type)

    try:
        # Step 1: select vault files
        vault_files = await _pick_vault_files(prompt, page_type)
        logger.info("[ui_coder] Using vault files: %s", vault_files)

        vault_context = _build_context(vault_files)

        # Step 2: generate the UI code
        user_message = (
            f"Request: {prompt}\n\n"
            f"Vault components for reference:\n\n{vault_context}"
        )

        result = await complete_ex(
            messages=[{"role": "user", "content": user_message}],
            system=SYSTEM_PROMPT,
            model="nnl-coder:latest",
        )

        code = result["text"].strip()
        # Strip markdown fences if the model wraps them anyway
        if code.startswith("```"):
            lines = code.splitlines()
            if lines[0].startswith("```"):
                lines = lines[1:]
            if lines and lines[-1].strip() == "```":
                lines = lines[:-1]
            code = "\n".join(lines).strip()

        # Step 3: write output files
        out_dir = OUTPUT_DIR / project_name
        out_dir.mkdir(parents=True, exist_ok=True)

        app_path = out_dir / "App.tsx"
        app_path.write_text(code)

        css_src = VAULT_DIR / "_tokens.css"
        css_dst = out_dir / "tokens.css"
        if css_src.exists():
            css_dst.write_text(css_src.read_text())

        logger.info("[ui_coder] Output written to %s", out_dir)

        # Step 4: mark completed
        results_json = json.dumps({
            "code":            code,
            "css":             css_dst.read_text() if css_dst.exists() else "",
            "output_path":     str(app_path),
            "vault_files_used": vault_files,
            "tokens":          result["tokens"],
            "model":           result["model"],
            "project_name":    project_name,
        })

        async with pool.acquire() as conn:
            await conn.execute(
                """
                UPDATE grid.grid_tasks
                SET status = 'COMPLETED'::grid.task_status,
                    results = $2::jsonb,
                    prompt_tokens     = $3,
                    completion_tokens = $4,
                    total_tokens      = $5,
                    updated_at        = NOW()
                WHERE id = $1
                """,
                task_id,
                results_json,
                result["tokens"].get("prompt", 0),
                result["tokens"].get("completion", 0),
                result["tokens"].get("total", 0),
            )
        logger.info("[ui_coder] Task %s completed.", task_id)

    except Exception as exc:
        logger.error("[ui_coder] Task %s failed: %s", task_id, exc)
        async with pool.acquire() as conn:
            await conn.execute(
                "UPDATE grid.grid_tasks SET status = 'FAILED'::grid.task_status, error_log = $2 WHERE id = $1",
                task_id, str(exc),
            )
        raise
