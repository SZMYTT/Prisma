#!/usr/bin/env python3
"""
codingOS — Dynamic Phase Orchestrator.

Runs an arbitrary, repeating sequence of Architect (Think), Developer (Code), and
Auditor (Audit) phases — each with its own model. Models are loaded and unloaded
on-demand; VRAM is confirmed clear via /api/ps before each model swap.

Example sequences:
  --sequence t,c,a           → Think → Code → Audit  (once)
  --sequence t,c,a --cycles 3 → repeats 3 times
  --sequence t,c,t,c,a       → Two think/code passes before audit
"""

import argparse
import asyncio
import json as _json
import logging
import os
import re
import sys
from dataclasses import dataclass
from datetime import datetime
from pathlib import Path
from typing import Any, Optional

import yaml

from rich.live import Live
from rich.panel import Panel
from rich.text import Text
from rich.box import ROUNDED

# Bootstrap project paths
current_file_dir = Path(__file__).parent.resolve()
sys.path.insert(0, str(current_file_dir))
sys.path.insert(0, str(current_file_dir.parent))

from dotenv import load_dotenv
load_dotenv(current_file_dir.parent / ".env")

from codingOS import tui
from codingOS.tools import execute_tool
from systemOS.agents.coder import CoderAgent
from systemOS.llm import unload_model

logging.basicConfig(
    level=logging.WARNING,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    handlers=[
        logging.FileHandler(current_file_dir.parent / "orchestrator.log"),
        logging.StreamHandler(sys.stderr),
    ],
)
logging.getLogger("httpx").setLevel(logging.WARNING)
logging.getLogger("httpcore").setLevel(logging.WARNING)
logger = logging.getLogger(__name__)


# ── Phase Definitions ─────────────────────────────────────────────────────────

@dataclass
class PhaseSpec:
    key: str          # "t" | "c" | "a"
    label: str        # Human-readable name
    model_attr: str   # which CLI model arg to use: "thinker" | "coder"
    description: str
    prompt_template: str  # receives {task} and {cycle} format vars


PHASE_CATALOG: dict[str, PhaseSpec] = {
    "t": PhaseSpec(
        key="t",
        label="Architect — Deep Analysis & Planning",
        model_attr="thinker",
        description=(
            "Performs a deep codebase analysis, decomposes tasks into 2-10 logical parts,\n"
            "and creates focused part-specific plans and tasks."
        ),
        prompt_template=(
            "Goal: {task}\n"
            "Cycle: {cycle}\n\n"
            "You are the Lead System Architect. Your role is to decompose the user's main task into "
            "2 to 10 sequential, highly-focused parts/sub-tasks, and orchestrate their phase-by-phase planning.\n"
            "Follow these guidelines strictly:\n"
            "1. If this is Cycle 1, you MUST first design a comprehensive master orchestration plan "
            "and write it to 'master_plan.md'. Split the main goal into 2 to 10 logical components (e.g. Part 1: Models, "
            "Part 2: Database Store, Part 3: Business Logic, etc.). Define distinct files, checklists, and test targets for each part.\n"
            "2. For the current active part, generate or update a focused implementation plan file named "
            "'plan_part_[N].md' (where N is the part number). Outline the exact data models, method definitions, "
            "external dependencies, and named tests for this part only. Do not try to plan all parts at once.\n"
            "3. If the previous part has just been completed by the developer and audited by the auditor, update 'master_plan.md' "
            "to mark it as COMPLETED and transition the next part to IN_PROGRESS.\n"
            "4. Read all existing files, plans, and audit documents in the progression context to maintain situational awareness.\n"
            "5. ANTI-LAZINESS RULE: Explicitly instruct the developer in your plan to write 100% complete files with zero shorthands, "
            "unfinished mock placeholders, or truncated codes. Make sure they use all necessary tokens.\n\n"
            "PHASE SIGNAL: When you have finished updating the plans and checklists for the active part, "
            "end your final response with exactly: <PHASE_DONE/>\n"
            "Do NOT emit this until the planning document for the active part is fully written.\n\n"
            "ORCHESTRATOR SIGNAL: When all 2 to 10 decomposed parts of your master plan are fully completed, all "
            "tests pass, and all audits are clean, also append: <ORCHESTRATOR_DONE/>"
        ),
    ),
    "c": PhaseSpec(
        key="c",
        label="Developer — Code Generation & Self-Correction",
        model_attr="coder",
        description=(
            "Reads the active part plan, implements all required changes,\n"
            "runs tests, and auto-corrects until all pass."
        ),
        prompt_template=(
            "Goal: {task}\n"
            "Cycle: {cycle}\n\n"
            "You are the Lead Developer. Your role is to read the 'master_plan.md' and the current active plan "
            "(e.g. 'plan_part_[N].md') and implement the required files for the active part.\n"
            "Follow these guidelines strictly:\n"
            "1. Read 'master_plan.md' and the active implementation plan in full.\n"
            "2. Focus exclusively on implementing and testing the files specified for the current active part. "
            "Do not start implementing future parts prematurely.\n"
            "3. ANTI-LAZINESS MANDATE: You must write 100% complete files with comprehensive functions, error handling, "
            "and logging. Never output lazy markers like '# ... existing code ...' or leave methods empty. Use all "
            "necessary tokens. There is no step limit holding you back; the orchestrator will dynamically grant you "
            "additional steps as long as you are actively coding and verifying.\n"
            "4. Write and run a robust pytest suite for this specific part.\n"
            "5. Run 'ruff check <file>' or similar linting tools on all modified files and fix every warning/error.\n"
            "6. Re-run your tests until every single one passes with 100% success.\n\n"
            "PHASE SIGNAL: Only when all files for the active part are written, tests pass, and ruff is clean, "
            "end your final response with exactly: <PHASE_DONE/>\n"
            "Do NOT emit this signal if any test is failing or any active file is unfinished."
        ),
    ),
    "a": PhaseSpec(
        key="a",
        label="Auditor — Quality & Security Review",
        model_attr="thinker",
        description=(
            "Adversarially reviews all generated code against the active plan\n"
            "and writes findings to 'audit_part_[N].md'."
        ),
        prompt_template=(
            "Goal: {task}\n"
            "Cycle: {cycle}\n\n"
            "You are the Senior Auditor. Your role is to perform an adversarial review of all code, tests, and "
            "plans written for the active part of the project.\n"
            "Follow these guidelines strictly:\n"
            "1. Read 'master_plan.md', the active plan 'plan_part_[N].md', and all files modified/created for this part.\n"
            "2. Run the pytest suite and inspect the terminal command output closely.\n"
            "3. Audit the implementation against edge cases, exception handling, data sanitization, secure coding practices, "
            "and plan compliance. Check for any lazy placeholder codes or structural shortcutting.\n"
            "4. Document your detailed findings in 'audit_part_[N].md'. Rate each finding by "
            "severity (CRITICAL/HIGH/MEDIUM/LOW) with precise remediation instructions.\n"
            "5. If there are outstanding CRITICAL or HIGH bugs, the system will loop back to the developer phase to fix them.\n\n"
            "PHASE SIGNAL: Only when you have read all active files, captured the test results, and fully documented "
            "your adversarial findings into 'audit_part_[N].md', end your final response with exactly: <PHASE_DONE/>"
        ),
    ),
}

PHASE_ALIASES = {
    "think": "t", "thinker": "t", "architect": "t", "plan": "t", "1": "t",
    "code": "c", "coder": "c", "developer": "c", "dev": "c", "2": "c",
    "audit": "a", "auditor": "a", "review": "a", "3": "a",
}

_DEFAULT_PHASES_YML = Path(__file__).parent / "phases.yml"


def load_phases(path: Path | None = None) -> dict[str, PhaseSpec]:
    """Load phase definitions from a YAML file.

    Falls back to the built-in PHASE_CATALOG if the file is missing or invalid.
    Extends PHASE_ALIASES with any new phase keys found in the YAML.
    """
    yml_path = path or _DEFAULT_PHASES_YML
    if not yml_path.exists():
        logger.warning("phases.yml not found at %s — using built-in catalog", yml_path)
        return dict(PHASE_CATALOG)

    try:
        with yml_path.open() as f:
            data = yaml.safe_load(f)
        phases_raw = data.get("phases", {})
        catalog: dict[str, PhaseSpec] = {}
        for key, spec in phases_raw.items():
            catalog[key] = PhaseSpec(
                key=spec["key"],
                label=spec["label"],
                model_attr=spec["model_attr"],
                description=spec.get("description", ""),
                prompt_template=spec.get("prompt_template", ""),
            )
            # Register any new aliases
            if key not in PHASE_ALIASES:
                PHASE_ALIASES[key] = key
        logger.info("Loaded %d phases from %s", len(catalog), yml_path)
        return catalog
    except Exception as exc:
        logger.error("Failed to load phases.yml (%s) — using built-in catalog", exc)
        return dict(PHASE_CATALOG)


# ── Phase Execution ───────────────────────────────────────────────────────────

def get_progression_context(workspace_dir: Path) -> str:
    """
    Scans the workspace directory to build a dynamic context block of the project's
    current state, latest achievements, active files, git status, and plan progress.
    """
    context_parts = []

    # 1. Master Plan & Checklist
    master_plan_path = workspace_dir / "master_plan.md"
    if master_plan_path.exists():
        try:
            content = master_plan_path.read_text(encoding="utf-8", errors="replace")
            if len(content) > 3000:
                content = content[:3000] + "\n... (truncated)"
            context_parts.append(f"<master_plan>\n{content}\n</master_plan>")
        except Exception as e:
            logging.warning("Failed to read master_plan.md: %s", e)

    # 2. Part Plan or Checklist Files
    try:
        plan_files = list(workspace_dir.glob("plan_part_*.md")) + list(workspace_dir.glob("task_*.md"))
        if plan_files:
            plan_contents = []
            for pf in plan_files:
                try:
                    content = pf.read_text(encoding="utf-8", errors="replace")
                    if len(content) > 2000:
                        content = content[:2000] + "\n... (truncated)"
                    plan_contents.append(f"<{pf.name}>\n{content}\n</{pf.name}>")
                except Exception:
                    pass
            if plan_contents:
                context_parts.append("\n\n".join(plan_contents))
    except Exception as e:
        logging.warning("Failed to glob plan files: %s", e)

    # 3. Active Git Context (git status, uncommitted files, etc.)
    try:
        from systemOS.agents.coder import get_git_context
        git_ctx = get_git_context(workspace_dir)
        context_parts.append(f"<git_status>\n{git_ctx}\n</git_status>")
    except Exception:
        pass

    # 4. Check for Auditor Part Reports
    try:
        audit_files = list(workspace_dir.glob("audit_part_*.md"))
        if audit_files:
            audit_contents = []
            for af in audit_files:
                try:
                    content = af.read_text(encoding="utf-8", errors="replace")
                    if len(content) > 1500:
                        content = content[:1500] + "\n... (truncated)"
                    audit_contents.append(f"<{af.name}>\n{content}\n</{af.name}>")
                except Exception:
                    pass
            if audit_contents:
                context_parts.append("\n\n".join(audit_contents))
    except Exception as e:
        logging.warning("Failed to glob audit files: %s", e)

    return "\n\n".join(context_parts)


async def run_phase(
    phase_num: int,
    total_phases: int,
    spec: PhaseSpec,
    model: str,
    task: str,
    cycle: int,
    workspace_dir: Path,
    yolo: bool,
    min_steps: int = 10,
    max_steps: int = 30,
    thinker_model: str = "gemma4:26b",
) -> str:
    """Drive a single phase to completion. Returns the final LLM response text."""

    label = f"[{phase_num}/{total_phases}+] {spec.label}"
    tui.show_phase_start(phase_num, label, model, spec.description)

    agent = CoderAgent(workspace_dir=str(workspace_dir), model=model)
    
    # Prepend Progression Context if available
    progression_ctx = get_progression_context(workspace_dir)
    formatted_prompt = spec.prompt_template.format(task=task, cycle=cycle)
    if progression_ctx:
        prompt = (
            "Here is the dynamic progression context showing the active project structure, "
            "git status, and master plan progress. Review this context carefully:\n"
            f"<progression_context>\n{progression_ctx}\n</progression_context>\n\n"
            f"{formatted_prompt}"
        )
    else:
        prompt = formatted_prompt

    current_prompt: Optional[str] = prompt
    step = 0
    last_response = ""

    while True:
        if step >= max_steps:
            tui.console.print(f"  [yellow]⚠ Phase {phase_num} hit max_steps={max_steps} — forcing exit[/yellow]")
            break
        step += 1
        phase_color = tui.PHASE_COLORS[(phase_num - 1) % len(tui.PHASE_COLORS)]

        # Accumulate streamed tokens; Live panel disappears (transient) when done
        streamed_chunks: list[str] = []

        def _on_token(chunk: str) -> None:
            streamed_chunks.append(chunk)

        output_text = Text(style="grey70")
        panel_title = f"[{phase_color}]Phase {phase_num} · Step {step}[/{phase_color}]"

        def _make_panel(content) -> Panel:
            return Panel(content, title=panel_title, border_style="grey23", box=ROUNDED, padding=(0, 1))

        async def _stream_with_live(prompt: str) -> tuple:
            loading = Text("⏳ Loading model...", style="grey46 italic")
            first: list[bool] = [False]
            with Live(_make_panel(loading), refresh_per_second=12, console=tui.console, transient=True) as live:
                def _tok(chunk: str) -> None:
                    if not first[0]:
                        live.update(_make_panel(output_text))
                        first[0] = True
                    output_text.append(chunk)
                result = await agent.step_stream(prompt, on_token=_tok)
            return result

        response_text, tool_call, metrics = await _stream_with_live(current_prompt)

        last_response = response_text

        # Post-render: split out <thought> blocks
        thought_match = re.search(r"<thought>([\s\S]*?)</thought>", response_text)
        if thought_match:
            tui.render_agent_thought(thought_match.group(1).strip())

        clean_text = re.sub(r"<thought>[\s\S]*?</thought>", "", response_text).strip()
        # Strip signals from display
        clean_text = clean_text.replace(PHASE_DONE_SIGNAL, "").replace(DONE_SIGNAL, "").strip()

        phase_done = PHASE_DONE_SIGNAL in response_text or DONE_SIGNAL in response_text

        if tool_call:
            tui.render_tool_start(tool_call["name"], tool_call.get("args", {}))

            # --- Dynamic Step Scaling Engine ---
            modifying_tools = {"write_file", "edit_file", "run_command"}
            if tool_call["name"] in modifying_tools and max_steps < 60:
                max_steps = min(max_steps + 5, 60)
                tui.console.print(f"  [bold cyan]☤ Active coding/verification detected — extending step budget to max_steps={max_steps}[/bold cyan]")
            # ------------------------------------

            tool_output = await execute_tool(
                tool_call=tool_call,
                base_dir=workspace_dir,
                force_interactive=not yolo,
            )
            is_ok = "Error" not in tool_output
            tui.render_tool_output(tool_output, is_success=is_ok)
            tui.render_metrics_bar(metrics)
            current_prompt = tool_output

            # --- Live Interleaved Companion Auditor loop ---
            # If the developer writes/edits a file and the execution succeeded, trigger background review
            if spec.key == "c" and tool_call["name"] in ("write_file", "edit_file") and is_ok:
                try:
                    rel_path = tool_call["args"]["path"]
                    file_path = workspace_dir / rel_path
                    if file_path.exists():
                        file_content = file_path.read_text(encoding="utf-8", errors="replace")
                        auditor_prompt = (
                            f"Adversarially review the code just written or edited at path '{rel_path}':\n"
                            f"```python\n{file_content}\n```\n\n"
                            f"Identify any critical bugs, secure coding flaws, plan compliance issues, or edge cases. "
                            f"Provide a concise, 1-paragraph checklist of recommended fixes. "
                            f"If perfect, respond ONLY with 'No issues found.'"
                        )
                        tui.console.print("  [purple]☤ Background Companion Auditor reviewing edits...[/purple]")
                        
                        from systemOS.llm import complete_ex
                        audit_result = await complete_ex(
                            messages=[{"role": "user", "content": auditor_prompt}],
                            model=thinker_model,
                            keep_alive=-1
                        )
                        audit_notes = audit_result["text"].strip()
                        
                        if "No issues found" not in audit_notes and len(audit_notes) > 10:
                            tui.console.print(Panel(
                                Text(audit_notes, style="plum2"),
                                title="[plum3]Live Companion Auditor Feedback[/plum3]",
                                border_style="plum4",
                                box=ROUNDED,
                                padding=(0, 1)
                            ))
                            current_prompt += (
                                f"\n\n[LIVE AUDITOR CRITICAL CHECKLIST]\n"
                                f"Please review and fix these companion auditor concerns immediately:\n"
                                f"{audit_notes}"
                            )
                except Exception as e:
                    logging.warning("Live companion Auditor failed: %s", e)
            # -----------------------------------------------
        else:
            if clean_text:
                tui.render_markdown_content(clean_text)
            tui.render_metrics_bar(metrics)

            if phase_done and step >= min_steps:
                tui.console.print(f"  [grey50]✓ Phase {phase_num} complete at step {step}[/grey50]")
                break
            elif phase_done:
                remaining = min_steps - step
                current_prompt = (
                    f"You signalled done at step {step} but the minimum depth is {min_steps} steps. "
                    f"{remaining} more steps required. Continue — what have you not yet examined or done?"
                )
            else:
                current_prompt = (
                    "Continue. What is your next action? "
                    "Call a tool or keep working — do not stop until the phase is fully complete."
                )

    tui.show_phase_complete(phase_num, spec.label)
    return last_response


# ── Checkpoint ────────────────────────────────────────────────────────────────

DONE_SIGNAL = "<ORCHESTRATOR_DONE/>"
PHASE_DONE_SIGNAL = "<PHASE_DONE/>"
CHECKPOINT_FILE = ".overnight_checkpoint.json"


def _ckpt_path(workspace_dir: Path) -> Path:
    return workspace_dir / CHECKPOINT_FILE


def save_checkpoint(workspace_dir: Path, **data: Any) -> None:
    data["saved_at"] = datetime.now().isoformat()
    _ckpt_path(workspace_dir).write_text(_json.dumps(data, indent=2))


def load_checkpoint(workspace_dir: Path) -> dict | None:
    p = _ckpt_path(workspace_dir)
    if not p.exists():
        return None
    try:
        return _json.loads(p.read_text())
    except Exception:
        return None


def clear_checkpoint(workspace_dir: Path) -> None:
    p = _ckpt_path(workspace_dir)
    if p.exists():
        p.unlink()


# ── Orchestrator ───────────────────────────────────────────────────────────────


async def run_orchestrator(
    task: str,
    workspace_dir: Path,
    sequence: list[str],
    thinker_model: str,
    coder_model: str,
    yolo: bool,
    vram_cooldown: int,
    max_phases: int,
    resume_from: int = 0,
) -> None:
    """
    Dynamically orchestrate phases until the Architect signals completion.
    Saves a checkpoint after each phase; use --resume to continue after a crash.
    """
    model_map = {"thinker": thinker_model, "coder": coder_model}

    preview_phases = [
        {"name": PHASE_CATALOG[k].label, "model": model_map[PHASE_CATALOG[k].model_attr]}
        for k in sequence
    ]
    tui.show_overnight_banner(preview_phases, str(workspace_dir))

    if resume_from:
        tui.console.print(
            f"  [bold yellow]↩ Resuming from phase {resume_from + 1}[/bold yellow]  "
            f"[grey46](skipping {resume_from} completed phases)[/grey46]\n"
        )
    else:
        tui.console.print(
            f"  [grey46]Dynamic mode — loops until Architect signals done "
            f"or [bold]{max_phases}[/bold] phases reached.[/grey46]\n"
        )

    # Checkpoint metadata shared across saves
    ckpt_base = dict(
        task=task, sequence=sequence,
        thinker_model=thinker_model, coder_model=coder_model,
        yolo=yolo, max_phases=max_phases,
    )

    active_model: Optional[str] = None
    phase_num = 0
    done = False
    last_think_output = ""

    while not done and phase_num < max_phases:
        for key in sequence:
            if phase_num >= max_phases:
                tui.console.print(
                    f"\n  [bold yellow]⚠ Reached max-phases limit ({max_phases}). Stopping.[/bold yellow]\n"
                )
                done = True
                break

            phase_num += 1

            # Skip phases already completed before the resume point
            if phase_num <= resume_from:
                tui.console.print(f"  [grey30]↩ Phase {phase_num} already done — skipping[/grey30]")
                # Track which model phase would have used so first real phase knows what to load
                active_model = model_map[PHASE_CATALOG[key].model_attr]
                continue

            spec = PHASE_CATALOG[key]
            next_model = model_map[spec.model_attr]

            # Model swap with confirmed VRAM drain
            if active_model is not None and active_model != next_model:
                tui.console.print(
                    f"  [grey46]↩ Using [bold]{next_model}[/bold] (both models stay warm in VRAM).[/grey46]"
                )
            elif active_model == next_model:
                tui.console.print(
                    f"  [grey46]↩ Keeping [bold]{next_model}[/bold] loaded.[/grey46]"
                )
            active_model = next_model

            try:
                phase_output = await run_phase(
                    phase_num=phase_num,
                    total_phases=max_phases,
                    spec=spec,
                    model=next_model,
                    task=task,
                    cycle=(phase_num - 1) // len(sequence) + 1,
                    workspace_dir=workspace_dir,
                    yolo=yolo,
                    min_steps=10,
                    max_steps=30,
                    thinker_model=thinker_model,
                )
            except (KeyboardInterrupt, asyncio.CancelledError):
                # Phase was interrupted mid-run — checkpoint at previous phase boundary
                save_checkpoint(workspace_dir, **ckpt_base, completed_phases=phase_num - 1)
                tui.console.print(
                    f"\n  [bold yellow]⚠ Interrupted during phase {phase_num}[/bold yellow]\n"
                    f"  [grey46]Checkpoint saved after phase {phase_num - 1}.[/grey46]\n"
                    f"  [bold cyan]Resume with:  overnight-agent --resume --cwd {workspace_dir}[/bold cyan]\n"
                )
                raise

            # Phase complete — save checkpoint
            save_checkpoint(workspace_dir, **ckpt_base, completed_phases=phase_num)

            # After a Think phase: check for done signal
            if key == "t":
                last_think_output = phase_output or ""
                if DONE_SIGNAL in last_think_output:
                    tui.console.print(
                        f"\n  [bold green]✓ Architect signalled completion after phase {phase_num}.[/bold green]\n"
                    )
                    done = True
                    break

    # Final unload + clear checkpoint
    if active_model:
        tui.show_vram_cleanup(active_model, 0)
        await unload_model(active_model, wait_secs=5)

    clear_checkpoint(workspace_dir)
    tui.show_overnight_complete([
        "architecture_plan.md  — Architect's evolving design document",
        "audit_report.md       — Auditor's quality & security findings",
        "All generated source files and passing test suites",
    ])



# ── CLI ───────────────────────────────────────────────────────────────────────

def parse_sequence(raw: str) -> list[str]:
    """Parse a sequence string like 't,c,a' or '1,2,3' into canonical phase keys."""
    keys = []
    for token in raw.replace(" ", "").split(","):
        token = token.lower().strip()
        resolved = PHASE_ALIASES.get(token, token)
        if resolved not in PHASE_CATALOG:
            valid = ", ".join(sorted(PHASE_ALIASES.keys()))
            raise argparse.ArgumentTypeError(
                f"Unknown phase '{token}'. Valid values: {valid}"
            )
        keys.append(resolved)
    if not keys:
        raise argparse.ArgumentTypeError("Sequence must contain at least one phase.")
    return keys


def main():
    parser = argparse.ArgumentParser(
        description=(
            "codingOS — Dynamic Phase Orchestrator\n\n"
            "Runs Architect (t), Developer (c), and Auditor (a) phases in any order, "
            "any number of cycles. Models swap with confirmed VRAM eviction between phases.\n\n"
            "Examples:\n"
            "  overnight-agent -y 'Build a rate limiter'\n"
            "  overnight-agent -y --sequence t,c,a --cycles 3 'Build X'\n"
            "  overnight-agent -y --sequence t,c,t,c,a 'Refactor Y'\n"
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "task",
        help="Development goal. Omit when using --resume (loaded from checkpoint).",
        type=str,
        nargs="?",
        default=None,
    )
    parser.add_argument(
        "--resume", "-r",
        help="Resume from the last checkpoint saved in the workspace directory.",
        action="store_true",
    )
    parser.add_argument(
        "--sequence", "-s",
        help=(
            "Comma-separated phase sequence. Keys: t/think, c/code, a/audit (or 1/2/3). "
            "Default: t,c,a"
        ),
        type=str,
        default="t,c,a",
    )
    parser.add_argument(
        "--max-phases", "-n",
        help="Hard limit on total phases before forced stop. Default: 30 (Architect DONE signal exits earlier).",
        type=int,
        default=30,
    )
    parser.add_argument(
        "--thinker", "-t",
        help="Model for Think/Audit phases. Default: gemma4:26b (fast). Use gemma4-31b-8k for max quality.",
        type=str,
        default="gemma4:26b",
    )
    parser.add_argument(
        "--coder", "-c",
        help="Model for Code phases. Default: nnl-coder:latest. Use qwen-coder-8k for max quality.",
        type=str,
        default="nnl-coder:latest",
    )
    parser.add_argument(
        "--cooldown",
        help="Max seconds to poll for VRAM to clear between model swaps. Default: 20",
        type=int,
        default=20,
    )
    parser.add_argument(
        "--cwd",
        help="Override workspace directory. Defaults to current directory.",
        type=str,
        default=None,
    )
    parser.add_argument(
        "-y", "--yolo",
        help="Auto-approve all shell commands in the Developer phase.",
        action="store_true",
    )
    parser.add_argument(
        "--phases",
        help=(
            "Path to a custom phases YAML file. Defaults to codingOS/phases.yml. "
            "Use this to define custom Architect/Developer/Auditor prompts."
        ),
        type=str,
        default=None,
    )

    try:
        import argcomplete
        argcomplete.autocomplete(parser)
    except ImportError:
        pass

    args = parser.parse_args()

    # Load phase catalog — custom YAML overrides built-in definitions
    global PHASE_CATALOG
    PHASE_CATALOG = load_phases(Path(args.phases) if args.phases else None)

    workspace_str = args.cwd or os.getcwd()
    workspace_dir = Path(workspace_str).resolve()
    if not workspace_dir.exists() or not workspace_dir.is_dir():
        tui.console.print(f"[bold red]Error:[/bold red] Directory not found: {workspace_str}")
        sys.exit(1)

    # ── Resume mode: load everything from checkpoint ─────────────────────────
    resume_from = 0
    if args.resume:
        ckpt = load_checkpoint(workspace_dir)
        if not ckpt:
            tui.console.print(
                f"[bold red]No checkpoint found[/bold red] in {workspace_dir}\n"
                f"[grey50](expected {CHECKPOINT_FILE})[/grey50]"
            )
            sys.exit(1)
        task        = ckpt["task"]
        sequence    = ckpt["sequence"]
        # CLI args override checkpoint for models (so you can resume with a different model)
        thinker     = args.thinker if args.thinker != parser.get_default("thinker") else ckpt.get("thinker_model", args.thinker)
        coder       = args.coder   if args.coder   != parser.get_default("coder")   else ckpt.get("coder_model",   args.coder)
        yolo        = args.yolo or ckpt.get("yolo", False)
        max_phases  = args.max_phases if args.max_phases != parser.get_default("max_phases") else ckpt.get("max_phases", args.max_phases)
        resume_from = ckpt.get("completed_phases", 0)
        tui.console.print(
            f"  [grey46]Checkpoint: {ckpt.get('saved_at', '?')}  "
            f"completed {resume_from}/{max_phases} phases[/grey46]"
        )
    else:
        if not args.task:
            tui.console.print("[bold red]Error:[/bold red] task argument is required (or use --resume).")
            sys.exit(1)
        task       = args.task
        thinker    = args.thinker
        coder      = args.coder
        yolo       = args.yolo
        max_phases = args.max_phases
        try:
            sequence = parse_sequence(args.sequence)
        except argparse.ArgumentTypeError as e:
            tui.console.print(f"[bold red]Error:[/bold red] {e}")
            sys.exit(1)

    try:
        asyncio.run(run_orchestrator(
            task=task,
            workspace_dir=workspace_dir,
            sequence=sequence,
            thinker_model=thinker,
            coder_model=coder,
            yolo=yolo,
            vram_cooldown=args.cooldown,
            max_phases=max_phases,
            resume_from=resume_from,
        ))
    except (KeyboardInterrupt, asyncio.CancelledError):
        pass  # interrupt message already printed inside run_orchestrator


if __name__ == "__main__":
    main()
