"""
Terminal UI (TUI) layer for codingOS.
Uses rich to construct a stunning, highly premium developer interface
with colorful banners, formatted markdown responses, custom status spinners,
and distinct panels for reasoning and action tool outputs.
"""

import re

from rich.console import Console
from rich.panel import Panel
from rich.prompt import Prompt
from rich.rule import Rule
from rich.table import Table
from rich.text import Text
from rich.status import Status
from rich.markdown import Markdown
from rich.live import Live
from rich.box import ROUNDED, SIMPLE_HEAD

console = Console()

BANNER_TEXT = """
  ██████╗ ██████╗ ██████╗ ██╗███╗   ██╗ ██████╗  ██████╗ ███████╗
 ██╔════╝██╔═══██╗██╔══██╗██║████╗  ██║██╔════╝ ██╔═══██╗██╔════╝
 ██║     ██║   ██║██║  ██║██║██╔██╗ ██║██║  ███╗██║   ██║███████╗
 ██║     ██║   ██║██║  ██║██║██║╚██╗██║██║   ██║██║   ██║╚════██║
 ╚██████╗╚██████╔╝██████╔╝██║██║ ╚████║╚██████╔╝╚██████╔╝███████║
  ╚══════╝ ╚═════╝ ╚═════╝ ╚═╝╚═╝  ╚═══╝ ╚═════╝  ╚═════╝ ╚══════╝
"""


def show_banner(model_name: str, workspace_path: str):
    """Render a premium developer startup banner."""
    console.print()
    gradient_text = Text(BANNER_TEXT)
    # Give a beautiful violet-to-cyan gradient look
    gradient_text.stylize("bold purple", 0, len(BANNER_TEXT) // 3)
    gradient_text.stylize("bold blue", len(BANNER_TEXT) // 3, 2 * len(BANNER_TEXT) // 3)
    gradient_text.stylize("bold cyan", 2 * len(BANNER_TEXT) // 3)
    
    console.print(gradient_text)
    console.print(f"  [bold white]☤ Local codingOS Terminal Engine Online[/bold white]")
    console.print(f"  [grey46]Active Model:[/grey46] [bold cyan]{model_name}[/bold cyan] | [grey46]Workspace:[/grey46] [bold white]{workspace_path}[/bold white]")
    console.print(f"  [grey46]Type [bold red]/exit[/bold red] or [bold red]/quit[/bold red] to close session | Type [bold yellow]/help[/bold yellow] for instructions[/grey46]")
    console.print("-" * 75)


def show_help():
    """Print standard instructions."""
    console.print("\n[bold yellow]codingOS Quick Help Guide:[/bold yellow]")
    console.print("  [bold cyan]/new[/bold cyan] or [bold cyan]/reset[/bold cyan] - Reset conversation context")
    console.print("  [bold cyan]/status[/bold cyan]               - Show git status, active model, and session metrics")
    console.print("  [bold cyan]/exit[/bold cyan] or [bold cyan]/quit[/bold cyan]  - Safely terminate agent CLI")
    console.print("  [bold cyan]/help[/bold cyan]                 - Display this help message")
    console.print("  Just type what you'd like the agent to build or fix next!\n")


def show_mode_picker(known_models: list[str] | None = None) -> dict:
    """Interactive startup menu to choose session mode and model.

    Returns a dict with keys: mode ("session"|"overnight"|"dual"), model (str),
    task (str|None — only set for overnight mode).
    """
    _MODES = [
        ("1", "session",   "⚡ Session",   "Interactive REPL — keep coding turn-by-turn"),
        ("2", "overnight", "🌙 Overnight",  "Architect → Developer → Auditor pipeline"),
        ("3", "dual",      "🧠 Dual-Model", "Session with Architect + Coder orchestration"),
    ]
    _DEFAULT_MODELS = ["nnl-coder:latest", "gemma4:26b", "qwen2.5-coder:32b", "claude-sonnet-4-6"]
    model_choices = list(dict.fromkeys((known_models or []) + _DEFAULT_MODELS))

    console.print()
    console.print(Rule("[bold purple]codingOS Mode Picker[/bold purple]", style="purple"))
    console.print()

    table = Table(show_header=True, header_style="bold cyan", box=SIMPLE_HEAD, padding=(0, 2))
    table.add_column("#", style="bold yellow", width=3)
    table.add_column("Mode", style="bold white", width=16)
    table.add_column("Description", style="grey82")
    for key, _id, label, desc in _MODES:
        table.add_row(key, label, desc)
    console.print(table)
    console.print()

    mode_key = Prompt.ask(
        "  [bold cyan]Mode[/bold cyan]",
        choices=["1", "2", "3"],
        default="1",
    )
    mode = next(m[1] for m in _MODES if m[0] == mode_key)

    console.print(f"\n  [grey46]Available models:[/grey46] {', '.join(model_choices[:4])}")
    model = Prompt.ask(
        "  [bold cyan]Model[/bold cyan]",
        default=model_choices[0],
    )

    task = None
    if mode == "overnight":
        console.print()
        task = Prompt.ask("  [bold cyan]Task[/bold cyan] (describe what to build)")

    console.print()
    return {"mode": mode, "model": model, "task": task}


def print_user_prompt() -> str:
    """Styled input prompt for the developer."""
    console.print("\n[bold magenta]szmyt[/bold magenta][white]@codingOS[/white]:[bold cyan]~$[/bold cyan] ", end="")
    try:
        return input().strip()
    except (KeyboardInterrupt, EOFError):
        return "/exit"


def render_agent_thought(thought_text: str):
    """Render the agent's internal reasoning block inside a rounded, dark panel."""
    # Strip any extra newlines or redundant headers
    clean_thought = thought_text.strip()
    if clean_thought:
        # Sleek dark blue/grey panel
        panel = Panel(
            Text(clean_thought, style="grey70 italic"),
            title="[bold blue]⚙ Agent Reasoning[/bold blue]",
            border_style="blue",
            box=ROUNDED,
            padding=(1, 2)
        )
        console.print(panel)


def render_markdown_content(markdown_text: str):
    """Render markdown response text cleanly."""
    console.print()
    console.print(Markdown(markdown_text))


def render_tool_start(tool_name: str, args: dict):
    """Display a compact Claude Code-style tool invocation line."""
    # Pick the most meaningful arg to show inline
    primary = ""
    for key in ("command", "path", "query", "content"):
        val = args.get(key, "")
        if val:
            primary = str(val)[:80].replace("\n", "↵")
            break

    icon = {
        "run_command": "⚡",
        "read_file": "📄",
        "write_file": "✏",
        "edit_file": "✏",
        "list_dir": "📂",
        "grep_search": "🔍",
    }.get(tool_name, "⚙")

    line = f"  {icon} [bold cyan]{tool_name}[/bold cyan]"
    if primary:
        line += f"  [grey50]{primary}[/grey50]"
    console.print(line)


def render_tool_output(output: str, is_success: bool = True):
    """Display tool output — compact, indented, truncated like Claude Code."""
    if not output.strip():
        return

    color = "green" if is_success else "red"
    symbol = "✓" if is_success else "✗"

    lines = output.strip().splitlines()
    if len(lines) > 18:
        display = "\n".join(lines[:15]) + f"\n[grey46]… {len(lines) - 15} more lines[/grey46]"
    else:
        display = output.strip()

    console.print(f"  [{color}]{symbol}[/{color}] [grey30]{display}[/grey30]")


class LiveAgentSpinner:
    """Utility class to manage dynamic console spinner status context."""
    
    def __init__(self, message: str = "Thinking..."):
        self.message = message
        self.status = Status(f"[bold purple]{message}[/bold purple]", spinner="dots")

    def __enter__(self):
        self.status.start()
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.status.stop()


def render_clarification_prompt(questions: str):
    """Render the clarification questions in a high-contrast terminal panel."""
    panel = Panel(
        Text(questions.strip(), style="yellow bold"),
        title="[bold yellow]☤ Context Clarification Required[/bold yellow]",
        border_style="yellow",
        box=ROUNDED,
        padding=(1, 2)
    )
    console.print(panel)


def render_metrics_bar(metrics: dict):
    """Render a compact one-line metrics strip after each LLM response."""
    tokens = metrics.get("tokens", {})
    prompt_tok    = tokens.get("prompt", 0)
    completion_tok = tokens.get("completion", 0)
    total_tok     = tokens.get("total", 0)
    duration_ms   = metrics.get("duration_ms", 0.0)
    tok_per_sec   = metrics.get("tokens_per_sec", 0.0)
    model         = metrics.get("model", "?")

    duration_str = (
        f"{duration_ms / 1000:.1f}s" if duration_ms < 60_000
        else f"{duration_ms / 60_000:.1f}m"
    )

    console.print(
        f"  [grey30]─[/grey30] "
        f"[grey50]⏱ {duration_str}[/grey50]  "
        f"[grey50]↑ {prompt_tok:,} prompt[/grey50]  "
        f"[grey50]↓ {completion_tok:,} completion[/grey50]  "
        f"[grey50]Σ {total_tok:,} total[/grey50]  "
        f"[{'green' if tok_per_sec >= 5 else 'yellow'}]{tok_per_sec:.1f} tok/s[/{'green' if tok_per_sec >= 5 else 'yellow'}]  "
        f"[grey46]{model}[/grey46]"
    )


def render_session_summary(
    total_prompt: int,
    total_completion: int,
    total_tokens: int,
    elapsed_secs: float,
    step_count: int,
):
    """Render an end-of-session (or /status) summary panel with full token accounting."""
    elapsed_str = (
        f"{int(elapsed_secs // 3600)}h {int((elapsed_secs % 3600) // 60)}m {int(elapsed_secs % 60)}s"
        if elapsed_secs >= 3600
        else f"{int(elapsed_secs // 60)}m {int(elapsed_secs % 60)}s"
        if elapsed_secs >= 60
        else f"{elapsed_secs:.1f}s"
    )

    content = Text()
    content.append(f"  Steps completed:     ", style="grey50")
    content.append(f"{step_count}\n", style="bold white")
    content.append(f"  Session duration:    ", style="grey50")
    content.append(f"{elapsed_str}\n", style="bold white")
    content.append(f"  Prompt tokens:       ", style="grey50")
    content.append(f"{total_prompt:,}\n", style="bold cyan")
    content.append(f"  Completion tokens:   ", style="grey50")
    content.append(f"{total_completion:,}\n", style="bold cyan")
    content.append(f"  Total tokens:        ", style="grey50")
    content.append(f"{total_tokens:,}\n", style="bold yellow")

    panel = Panel(
        content,
        title="[bold purple]☤ Session Metrics[/bold purple]",
        border_style="purple",
        box=ROUNDED,
        padding=(1, 2),
    )
    console.print()
    console.print(panel)


# ── Pytest Results Renderer ─────────────────────────────────────────────────

_STATUS_STYLE = {
    "PASSED":  ("green",  "✓"),
    "FAILED":  ("red",    "✗"),
    "ERROR":   ("red",    "✗"),
    "SKIPPED": ("grey46", "⊘"),
    "XFAILED": ("grey46", "⊘"),
}


def render_pytest_results(output: str) -> None:
    """
    Parse standard pytest stdout and render a compact Rich results table.
    No-ops if the output doesn't look like pytest (so safe to call on all commands).
    """
    lines = output.splitlines()

    # Quick gate — must have the pytest session header or summary line
    if not any("test session starts" in l or re.search(r"\d+ (passed|failed|error)", l) for l in lines):
        return

    # ── Individual test results ──────────────────────────────────────────────
    results: list[tuple[str, str]] = []
    for line in lines:
        # "tests/foo.py::test_bar PASSED [ 10%]"
        m = re.match(r"^\s*(\S+::\S+)\s+(PASSED|FAILED|ERROR|SKIPPED|XFAILED)", line)
        if m:
            results.append((m.group(1), m.group(2)))

    # ── Failure short messages (FAILED tests/foo.py::test_bar - AssertionError: …) ──
    failure_msgs: dict[str, str] = {}
    for line in lines:
        m = re.match(r"^FAILED\s+(\S+::\S+)\s+-\s+(.+)$", line)
        if m:
            failure_msgs[m.group(1)] = m.group(2)[:80]

    # ── Summary line ─────────────────────────────────────────────────────────
    summary_line = ""
    for line in reversed(lines):
        if re.search(r"\d+ (passed|failed|error|warning)", line):
            summary_line = line.strip(" =")
            break

    if not results and not summary_line:
        return

    # ── Render ───────────────────────────────────────────────────────────────
    console.print()

    if results:
        table = Table(box=SIMPLE_HEAD, padding=(0, 1), show_header=True, header_style="grey50")
        table.add_column("Test", style="grey70", no_wrap=False, ratio=3)
        table.add_column("", width=2, no_wrap=True)       # icon
        table.add_column("Status", width=8, no_wrap=True)
        table.add_column("Detail", style="grey50", ratio=2)

        for test_id, status in results:
            color, icon = _STATUS_STYLE.get(status, ("white", "?"))
            detail = failure_msgs.get(test_id, "")
            table.add_row(
                test_id,
                f"[{color}]{icon}[/{color}]",
                f"[{color}]{status}[/{color}]",
                detail,
            )
        console.print(table)

    # Summary with colour based on pass/fail
    if summary_line:
        has_fail = bool(re.search(r"\d+ (failed|error)", summary_line))
        color = "red" if has_fail else "green"
        console.print(f"  [{color}]{summary_line}[/{color}]")

    console.print()


# ── Overnight Phase Orchestrator UI ────────────────────────────────────────

PHASE_COLORS = [
    "#a855f7",  # Phase 1: Purple (Architect)
    "#22d3ee",  # Phase 2: Cyan (Coder)
    "#f59e0b",  # Phase 3: Amber (Auditor)
    "#34d399",  # Phase 4+: Emerald (extra phases)
]


def show_overnight_banner(phases: list[dict], workspace_path: str):
    """Show a compact overnight agent startup header."""
    console.print()
    console.print(f"  [bold purple]☾ codingOS[/bold purple]  [grey46]overnight agent[/grey46]  [grey30]·[/grey30]  [grey50]{workspace_path}[/grey50]")
    console.print()
    for i, phase in enumerate(phases):
        color = PHASE_COLORS[i % len(PHASE_COLORS)]
        icon = "🏗" if "Architect" in phase["name"] else "⚙" if "Developer" in phase["name"] else "🔍"
        console.print(f"  [{color}]{icon} Phase {i+1}[/{color}]  [white]{phase['name']}[/white]  [grey46]{phase['model']}[/grey46]")
    console.print(Rule(style="grey23"))
    console.print()


def show_phase_start(phase_num: int, phase_name: str, model: str, description: str):
    """Display a compact phase start rule."""
    color = PHASE_COLORS[(phase_num - 1) % len(PHASE_COLORS)]
    console.print()
    console.print(Rule(
        f"[bold {color}]Phase {phase_num}[/bold {color}]  [white]{phase_name}[/white]  [grey46]{model}[/grey46]",
        style="grey30",
    ))
    console.print(f"  [grey46]{description}[/grey46]")
    console.print()


def show_phase_complete(phase_num: int, phase_name: str):
    """Display a phase completion line."""
    color = PHASE_COLORS[(phase_num - 1) % len(PHASE_COLORS)]
    console.print(f"  [{color}]✓[/{color}] [grey50]Phase {phase_num} done[/grey50]  [grey30]{phase_name}[/grey30]")


def show_vram_cleanup(model: str, sleep_secs: int):
    """Display a VRAM cleanup progress notification."""
    console.print(f"  [grey46]⏳ Unloading model [bold]{model}[/bold] and clearing VRAM ({sleep_secs}s cooldown)...[/grey46]")


def show_overnight_complete(artifacts: list[str]):
    """Display the final success summary panel."""
    content = Text()
    content.append("All phases completed successfully!\n\n", style="bold green")
    for artifact in artifacts:
        content.append(f"  📁 {artifact}\n", style="white")
    panel = Panel(
        content,
        title="[bold green]🎉 Overnight Run Complete[/bold green]",
        border_style="green",
        box=ROUNDED,
        padding=(1, 2)
    )
    console.print()
    console.print(panel)
    console.print()
