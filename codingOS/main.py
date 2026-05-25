#!/usr/bin/env python3
"""
codingOS — Primary CLI Entrypoint.
Handles argparse routing, environment bootstrap, and the interactive TUI tool-call loop.
"""

import argparse
import asyncio
import logging
import os
import re
import sys
import time
from pathlib import Path

# Bootstrap project paths so systemOS is importable
current_file_dir = Path(__file__).parent.resolve()
sys.path.insert(0, str(current_file_dir))
sys.path.insert(0, str(current_file_dir.parent))

from dotenv import load_dotenv

# Load server-services environment config
load_dotenv(current_file_dir.parent / ".env")
load_dotenv(Path.cwd() / ".env")

from systemOS.agents.coder import CoderAgent
from codingOS.tools import execute_tool
from codingOS import tui

# Setup logging levels
logging.basicConfig(
    level=logging.WARNING,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    handlers=[logging.FileHandler(current_file_dir.parent / "orchestrator.log"), logging.StreamHandler(sys.stderr)]
)
# Keep console clean from verbose httpx or other debug logs
logging.getLogger("httpx").setLevel(logging.WARNING)
logging.getLogger("httpcore").setLevel(logging.WARNING)


def parse_thought_and_clean(text: str) -> tuple[str, str]:
    """Extract <thought> block and return (thought, remaining_text_cleaned)."""
    thought_match = re.search(r"<thought>([\s\S]*?)</thought>", text)
    thought = thought_match.group(1).strip() if thought_match else ""
    
    # Strip thought tags from final print text so they are only displayed once in their clean Panel
    clean_text = re.sub(r"<thought>[\s\S]*?</thought>", "", text).strip()
    return thought, clean_text


async def run_interactive_loop(workspace_dir: Path, model: str, yolo: bool, dual: bool = False):
    """Start and run the TUI keyboard-interactive chat loop."""
    tui.show_banner(model_name=f"{model} (Dual-Model Orchestrated)" if dual else model, workspace_path=str(workspace_dir))

    # Initialise reusable coding agent
    agent = CoderAgent(workspace_dir=str(workspace_dir), model=model, dual_model=dual)

    # Session-level metrics accumulator
    session_start = time.monotonic()
    session_prompt_tokens = 0
    session_completion_tokens = 0
    session_total_tokens = 0
    session_steps = 0

    while True:
        user_input = tui.print_user_prompt()

        if not user_input:
            continue

        # Handle slash commands
        if user_input.lower() in ("/exit", "/quit"):
            elapsed = time.monotonic() - session_start
            tui.render_session_summary(
                session_prompt_tokens, session_completion_tokens,
                session_total_tokens, elapsed, session_steps,
            )
            tui.console.print("\n[bold red]Terminating codingOS session. Goodbye! ☤[/bold red]\n")
            break
        elif user_input.lower() in ("/new", "/reset"):
            tui.console.print("\n[bold yellow]♻ Resetting agent conversation history...[/bold yellow]")
            agent = CoderAgent(workspace_dir=str(workspace_dir), model=model, dual_model=dual)
            tui.console.print("[bold green]✓ Done. Ready for fresh task.[/bold green]\n")
            continue
        elif user_input.lower() == "/help":
            tui.show_help()
            continue
        elif user_input.lower() == "/status":
            from systemOS.agents.coder import get_git_context
            from codingOS.tools import session_approved_commands
            git_ctx = get_git_context(workspace_dir)
            elapsed = time.monotonic() - session_start
            tui.console.print("\n[bold purple]☤ codingOS Current Session Status:[/bold purple]")
            tui.console.print(f"  [grey46]Workspace path:[/grey46]               [bold white]{workspace_dir}[/bold white]")
            tui.console.print(f"  [grey46]Active Model:[/grey46]                 [bold cyan]{model}[/bold cyan]")
            tui.console.print(f"  [grey46]Bypass Confirmations (Yolo):[/grey46]  [bold white]{'Enabled' if yolo else 'Disabled'}[/bold white]")
            tui.console.print(f"  [grey46]Pre-approved Commands:[/grey46]        [bold green]{len(session_approved_commands)}[/bold green]")
            tui.console.print("\n[bold blue]Git Repository State:[/bold blue]")
            tui.console.print(f"  {git_ctx.replace(chr(10), chr(10) + '  ')}")
            tui.render_session_summary(
                session_prompt_tokens, session_completion_tokens,
                session_total_tokens, elapsed, session_steps,
            )
            continue

        # Standard task prompt
        prompt = user_input

        while prompt is not None:
            # 1. Ask model for thoughts and actions
            with tui.LiveAgentSpinner("Thinking...") as spinner:
                response_text, tool_call, metrics = await agent.step(prompt)

            # Accumulate session metrics
            session_steps += 1
            t = metrics.get("tokens", {})
            session_prompt_tokens     += t.get("prompt", 0)
            session_completion_tokens += t.get("completion", 0)
            session_total_tokens      += t.get("total", 0)

            # Reset prompt so we don't loop endlessly unless a tool output requires feedback
            prompt = None

            # 2. Parse and render internal thought reasoning
            thought, clean_text = parse_thought_and_clean(response_text)
            if thought:
                tui.render_agent_thought(thought)

            # Intercept Context Clarification Loop tags
            clarification_match = re.search(
                r"<clarification_required>([\s\S]*?)</clarification_required>",
                response_text,
            )
            if clarification_match:
                questions = clarification_match.group(1).strip()
                tui.render_clarification_prompt(questions)

                try:
                    tui.console.print("\n[bold magenta]Provide clarification (or type 'abort' to stop):[/bold magenta] ", end="")
                    user_answers = input().strip()
                except (KeyboardInterrupt, EOFError):
                    user_answers = "abort"

                if user_answers.lower() == "abort":
                    tui.console.print("[bold red]Session aborted.[/bold red]\n")
                    break

                # Reconstruct prompt with answers and loop back
                prompt = (
                    f"Original Request: {user_input}\n"
                    f"Clarification Provided: {user_answers}\n"
                    "Proceed with generating the codebase or executing the task."
                )
                tui.console.print("\n[bold green]✓ Context gathered. Resuming execution...[/bold green]\n")
                continue

            # 3. If model requests a tool call, run it
            if tool_call:
                tui.render_tool_start(tool_call["name"], tool_call.get("args", {}))

                tool_output = await execute_tool(
                    tool_call=tool_call,
                    base_dir=workspace_dir,
                    force_interactive=not yolo,
                )

                is_success = "Error" not in tool_output
                tui.render_tool_output(tool_output, is_success=is_success)

                # Show per-step metrics below the tool output
                tui.render_metrics_bar(metrics)

                # Feed tool output back to agent as the next prompt
                prompt = tool_output

            else:
                # 4. No tool call → render final markdown reply + metrics
                if clean_text:
                    tui.render_markdown_content(clean_text)
                tui.render_metrics_bar(metrics)


async def run_oneshot_mode(prompt: str, workspace_dir: Path, model: str, yolo: bool, dual: bool = False):
    """Run a single prompt to completion (ideal for pipes / scripting)."""
    agent = CoderAgent(workspace_dir=str(workspace_dir), model=model, dual_model=dual)

    current_prompt = prompt
    while current_prompt is not None:
        response_text, tool_call, _metrics = await agent.step(current_prompt)
        current_prompt = None

        if tool_call:
            tool_output = await execute_tool(
                tool_call=tool_call,
                base_dir=workspace_dir,
                force_interactive=False,
            )
            current_prompt = tool_output
        else:
            thought, clean_text = parse_thought_and_clean(response_text)
            print(clean_text)



def main():
    parser = argparse.ArgumentParser(description="codingOS — Local Claude Code Agent Replacement")
    parser.add_argument(
        "-z", "--oneshot",
        help="Execute a single prompt in non-interactive oneshot mode and exit.",
        type=str,
        default=None,
    )
    parser.add_argument(
        "-m", "--model",
        help="Specify the LLM model to target. Defaults to local nnl-coder:latest.",
        type=str,
        default="nnl-coder:latest",
    )
    parser.add_argument(
        "-d", "--dual",
        help="Enable Dual-Model (Thinker + Coder) Orchestration for overnight/high-quality sessions.",
        action="store_true",
    )
    parser.add_argument(
        "--cwd",
        help="Override the target workspace directory. Defaults to current path.",
        type=str,
        default=None,
    )
    parser.add_argument(
        "-y", "--yolo",
        help="Auto-approve all shell commands (bypass approval verification prompts).",
        action="store_true",
    )
    parser.add_argument(
        "--menu",
        help="Show interactive mode/model picker before starting.",
        action="store_true",
    )

    try:
        import argcomplete
        argcomplete.autocomplete(parser)
    except ImportError:
        pass

    args = parser.parse_args()

    # Workspace selection
    workspace_str = args.cwd or os.getcwd()
    workspace_dir = Path(workspace_str).resolve()

    if not workspace_dir.exists() or not workspace_dir.is_dir():
        print(f"Error: Target directory does not exist or is not a folder: {workspace_str}")
        sys.exit(1)

    # Mode picker — only when --menu flag is passed
    if args.menu and not args.oneshot:
        selection = tui.show_mode_picker()
        args.model = selection["model"]
        if selection["mode"] == "overnight":
            from codingOS import overnight as _overnight
            task = selection["task"] or ""
            try:
                asyncio.run(
                    _overnight.run_orchestrator(
                        task=task,
                        workspace_dir=workspace_dir,
                        sequence=_overnight.parse_sequence("t,c,a"),
                        thinker_model="gemma4:26b",
                        coder_model=args.model,
                        yolo=args.yolo,
                        vram_cooldown=20,
                        max_phases=30,
                    )
                )
            except KeyboardInterrupt:
                print("\nOvernight session interrupted.")
            return
        elif selection["mode"] == "dual":
            args.dual = True

    if args.oneshot:
        try:
            asyncio.run(run_oneshot_mode(args.oneshot, workspace_dir, args.model, args.yolo, args.dual))
        except KeyboardInterrupt:
            print("\nSession aborted by user.")
    else:
        try:
            asyncio.run(run_interactive_loop(workspace_dir, args.model, args.yolo, args.dual))
        except KeyboardInterrupt:
            print("\nSession closed.")


if __name__ == "__main__":
    main()
