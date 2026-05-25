"""
Host-level tool wrappers for codingOS CLI agent.
Implements file actions, search, and direct subprocess command execution on the host system.
Incorporates a pre-approved commands list to run standard dev tasks seamlessly.
"""

import asyncio
import difflib
import logging
import os
import shlex
import subprocess
from pathlib import Path
from typing import Dict, List, Any, Tuple

from rich.console import Console
from rich.panel import Panel
from rich.syntax import Syntax
from rich.text import Text
from rich.box import ROUNDED

logger = logging.getLogger("codingOS.tools")
console = Console()

_PYTEST_TRIGGERS = ("pytest", "python -m pytest", "python3 -m pytest")


def _maybe_render_pytest(cmd: str, output: str) -> None:
    """Call tui.render_pytest_results if the command looks like a pytest invocation."""
    stripped = cmd.strip()
    if any(stripped.startswith(t) for t in _PYTEST_TRIGGERS):
        from codingOS import tui
        tui.render_pytest_results(output)

# Pre-approved command prefixes — no prompt needed for these.
PRE_APPROVED_PREFIXES = [
    # Git inspection
    "git status", "git diff", "git log", "git show", "git branch", "git rev-parse",
    # Linting & formatting
    "ruff check", "ruff format", "ruff --", "black --check", "flake8", "eslint",
    # Testing
    "pytest", "python3 -m pytest", "python -m pytest", "npm test", "vitest", "jest",
    # File system (read-only)
    "ls", "pwd", "find", "grep", "cat", "tail", "head", "wc", "du", "df",
    # File/dir creation (safe)
    "mkdir", "touch", "cp", "mv",
    # Python execution
    "python3 ", "python ", "pip install", "pip3 install",
    # Node
    "npm install", "npm run", "npx",
    # Build tools
    "make", "cargo build", "go build",
]

# Thread-safe session allowlist for commands approved during the current run
session_approved_commands: List[str] = []


def is_command_approved(cmd_str: str) -> bool:
    """Check if the shell command is pre-approved or in the session allowlist."""
    clean_cmd = cmd_str.strip()
    
    # Check if exact command is session-approved
    if clean_cmd in session_approved_commands:
        return True
        
    # Check against prefix allowlist
    for prefix in PRE_APPROVED_PREFIXES:
        if clean_cmd.startswith(prefix):
            return True
            
    return False


async def run_host_command(cmd_str: str, cwd: Path, force_interactive: bool = True) -> Tuple[bool, str, str, int]:
    """
    Run a shell command on the host directly.
    Prompts the user for manual y/n approval if not pre-approved.
    """
    clean_cmd = cmd_str.strip()
    
    # Security/approval check
    if not is_command_approved(clean_cmd):
        if force_interactive:
            console.print()
            console.print(Panel(
                Text(f"  $ {clean_cmd}", style="bold white"),
                title="[bold yellow]⚡ Run command[/bold yellow]",
                border_style="yellow",
                box=ROUNDED,
                padding=(0, 1),
            ))
            console.print("  [grey50]Allow? [bold white]y[/bold white] / [bold white]n[/bold white] / [bold white]a[/bold white](lways): [/grey50]", end="")
            try:
                choice = input().strip().lower()
            except (KeyboardInterrupt, EOFError):
                choice = "n"

            if choice in ("a", "always"):
                session_approved_commands.append(clean_cmd)
                console.print("  [bold green]✓ Added to session allowlist[/bold green]")
            elif choice not in ("y", "yes"):
                console.print("  [bold red]✗ Declined[/bold red]")
                return False, "", "Command execution declined by user.", -1
        else:
            return False, "", "Command requires manual approval.", -1

    # Execute subprocess
    try:
        proc = await asyncio.create_subprocess_shell(
            clean_cmd,
            cwd=str(cwd),
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE,
        )
        
        stdout_b, stderr_b = await proc.communicate()
        
        stdout = stdout_b.decode("utf-8", errors="replace")
        stderr = stderr_b.decode("utf-8", errors="replace")
        returncode = proc.returncode
        
        return returncode == 0, stdout, stderr, returncode
    except Exception as e:
        return False, "", str(e), -1


def tool_read_file(path_str: str, base_dir: Path, start_line: int = 1, end_line: int | None = None) -> str:
    """Safe read file tool supporting boundary lines."""
    try:
        filepath = Path(path_str)
        if not filepath.is_absolute():
            filepath = base_dir / filepath
            
        filepath = filepath.resolve()
        
        if not filepath.exists() or not filepath.is_file():
            return f"Error: File does not exist at {path_str}"
            
        lines = filepath.read_text(encoding="utf-8", errors="replace").splitlines()
        
        start = max(1, start_line)
        end = end_line if end_line is not None else len(lines)
        end = min(len(lines), end)
        
        if start > len(lines):
            return f"Error: Start line {start} exceeds total file lines ({len(lines)})"
            
        output = []
        for idx in range(start - 1, end):
            # Include line numbers in output for easier editing later
            output.append(f"{idx + 1}: {lines[idx]}")
            
        header = f"--- Reading {path_str} (Lines {start}-{end} of {len(lines)}) ---\n"
        return header + "\n".join(output)
    except Exception as e:
        return f"Error reading file: {str(e)}"


def tool_write_file(path_str: str, content: str, base_dir: Path) -> str:
    """Safe write file tool that creates parent directories and shows a diff."""
    try:
        filepath = Path(path_str)
        if not filepath.is_absolute():
            filepath = base_dir / filepath

        filepath.parent.mkdir(parents=True, exist_ok=True)

        old_lines: list[str] = []
        is_new = not filepath.exists()
        if not is_new:
            old_lines = filepath.read_text(encoding="utf-8", errors="replace").splitlines(keepends=True)

        filepath.write_text(content, encoding="utf-8")

        # Show a compact diff (or "new file" notice)
        new_lines = content.splitlines(keepends=True)
        if is_new:
            preview = content[:400] + ("…" if len(content) > 400 else "")
            console.print(Panel(
                Syntax(preview, _lang_for(path_str), theme="monokai", line_numbers=False),
                title=f"[bold green]+ {path_str}[/bold green]  [grey50](new file, {len(new_lines)} lines)[/grey50]",
                border_style="green",
                box=ROUNDED,
                padding=(0, 1),
            ))
        else:
            diff = list(difflib.unified_diff(old_lines, new_lines, lineterm="", n=2))
            if diff:
                diff_text = "\n".join(diff[:60]) + ("\n…" if len(diff) > 60 else "")
                console.print(Panel(
                    Syntax(diff_text, "diff", theme="monokai"),
                    title=f"[bold yellow]~ {path_str}[/bold yellow]  [grey50]({len(diff)} diff lines)[/grey50]",
                    border_style="yellow",
                    box=ROUNDED,
                    padding=(0, 1),
                ))

        return f"File successfully written to {path_str} ({len(content)} characters)."
    except Exception as e:
        return f"Error writing file: {str(e)}"


def _lang_for(path_str: str) -> str:
    ext = Path(path_str).suffix.lower()
    return {".py": "python", ".js": "javascript", ".ts": "typescript",
            ".html": "html", ".css": "css", ".json": "json",
            ".md": "markdown", ".yaml": "yaml", ".yml": "yaml",
            ".sh": "bash", ".toml": "toml"}.get(ext, "text")


def tool_edit_file(path_str: str, search_content: str, replacement_content: str, base_dir: Path) -> str:
    """Smart line-replacement editor. Prevents redundant rewrites and saves tokens."""
    try:
        filepath = Path(path_str)
        if not filepath.is_absolute():
            filepath = base_dir / filepath
            
        if not filepath.exists():
            return f"Error: File does not exist at {path_str}"
            
        file_content = filepath.read_text(encoding="utf-8", errors="replace")
        
        # Clean both search and target content to avoid carriage return mismatch
        search_clean = search_content.replace("\r\n", "\n").strip()
        file_clean = file_content.replace("\r\n", "\n")
        
        # Find exact matches
        occurrences = file_clean.count(search_clean)
        
        if occurrences == 0:
            # Helpful debugging suggestion
            return (
                f"Error: Search block not found in {path_str}.\n"
                f"Please verify exact indentation and line breaks. "
                f"Double-check you are not including line numbers."
            )
        elif occurrences > 1:
            return (
                f"Error: Found {occurrences} duplicate matches for the search block in {path_str}.\n"
                f"Please refine your search block to make it completely unique."
            )
            
        # Perform replacement
        new_content = file_clean.replace(search_clean, replacement_content.replace("\r\n", "\n"))
        filepath.write_text(new_content, encoding="utf-8")
        return f"File {path_str} successfully edited (replaced 1 block)."
    except Exception as e:
        return f"Error editing file: {str(e)}"


def tool_list_dir(path_str: str, base_dir: Path) -> str:
    """Safe directory lister."""
    try:
        dirpath = Path(path_str)
        if not dirpath.is_absolute():
            dirpath = base_dir / dirpath
            
        dirpath = dirpath.resolve()
        
        if not dirpath.exists() or not dirpath.is_dir():
            return f"Error: Directory does not exist at {path_str}"
            
        output = [f"Contents of directory {path_str}:"]
        
        for item in sorted(dirpath.iterdir(), key=lambda p: (p.is_file(), p.name.lower())):
            # Skip hidden files
            if item.name.startswith("."):
                continue
            suffix = "/" if item.is_dir() else ""
            output.append(f"  {item.name}{suffix}")
            
        return "\n".join(output)
    except Exception as e:
        return f"Error listing directory: {str(e)}"


def tool_grep_search(query: str, path_str: str, base_dir: Path) -> str:
    """Pure Python recursive grep to find exact strings inside codebase."""
    try:
        search_path = Path(path_str)
        if not search_path.is_absolute():
            search_path = base_dir / search_path
            
        search_path = search_path.resolve()
        
        if not search_path.exists():
            return f"Error: Search path {path_str} does not exist."
            
        results = []
        max_matches = 50
        match_count = 0
        
        # Simple recursive file walk
        files_to_scan = []
        if search_path.is_file():
            files_to_scan.append(search_path)
        else:
            for root, dirs, files in os.walk(search_path):
                # Prune common ignore paths in-place
                dirs[:] = [d for d in dirs if d not in {".git", "venv", ".venv", "node_modules", "__pycache__"}]
                for f in files:
                    if f.endswith((".py", ".md", ".json", ".js", ".ts", ".html", ".css", ".yaml", ".yml", ".toml")):
                        files_to_scan.append(Path(root) / f)
                        
        for filepath in sorted(files_to_scan):
            if match_count >= max_matches:
                results.append("\n... (truncated: matched limit of 50 files)")
                break
                
            try:
                content = filepath.read_text(encoding="utf-8", errors="replace")
                lines = content.splitlines()
                file_matches = []
                
                for idx, line in enumerate(lines):
                    if query in line:
                        file_matches.append(f"    Line {idx+1}: {line.strip()[:150]}")
                        
                if file_matches:
                    match_count += 1
                    rel_path = filepath.relative_to(base_dir) if base_dir in filepath.parents else filepath
                    results.append(f"File: {rel_path}")
                    results.extend(file_matches)
                    results.append("")
            except Exception:
                # Ignore read failures on system/binary files
                pass
                
        if not results:
            return f"No matches found for query {query!r}."
            
        return "\n".join(results)
    except Exception as e:
        return f"Error searching files: {str(e)}"


async def execute_tool(tool_call: Dict[str, Any], base_dir: Path, force_interactive: bool = True) -> str:
    """Dispatch and execute tool call inside the CLI."""
    name = tool_call.get("name", "")
    args = tool_call.get("args", {})
    
    logger.info("[TOOLS] Executing %s with args %s", name, args)
    
    if name == "read_file":
        return tool_read_file(
            path_str=args.get("path", ""),
            base_dir=base_dir,
            start_line=args.get("start_line", 1),
            end_line=args.get("end_line"),
        )
    elif name == "write_file":
        return tool_write_file(
            path_str=args.get("path", ""),
            content=args.get("content", ""),
            base_dir=base_dir,
        )
    elif name == "edit_file":
        return tool_edit_file(
            path_str=args.get("path", ""),
            search_content=args.get("search_content", ""),
            replacement_content=args.get("replacement_content", ""),
            base_dir=base_dir,
        )
    elif name == "list_dir":
        return tool_list_dir(
            path_str=args.get("path", "."),
            base_dir=base_dir,
        )
    elif name == "grep_search":
        return tool_grep_search(
            query=args.get("query", ""),
            path_str=args.get("path", "."),
            base_dir=base_dir,
        )
    elif name == "run_command":
        cmd = args.get("command", "")
        success, stdout, stderr, code = await run_host_command(
            cmd_str=cmd,
            cwd=base_dir,
            force_interactive=force_interactive,
        )
        combined = (stdout or "") + (stderr or "")
        # Render structured pytest table if this was a test run
        _maybe_render_pytest(cmd, combined)

        output_parts = [f"Command exit code: {code}"]
        if stdout.strip():
            output_parts.append(f"--- STDOUT ---\n{stdout}")
        if stderr.strip():
            output_parts.append(f"--- STDERR ---\n{stderr}")
        return "\n\n".join(output_parts)
    else:
        return f"Error: Unknown tool '{name}'."
