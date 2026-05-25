"""
Coder agent intelligence layer.
Exposes CoderAgent class for interactive turn-by-turn chat with host-level tools,
and high-level code_task for automated self-correction cycles.

Default Model: nnl-coder:latest (elite Qwen 2.5 Coder fine-tune model)
"""

import asyncio
import json
import logging
import os
import re
from pathlib import Path
from collections.abc import Callable
from typing import Dict, List, Any, Optional, Tuple

from systemOS.llm import complete_ex, complete_stream, LLMResult, unload_model
from systemOS.mcp.mapper import map_as_system_block

logger = logging.getLogger("systemOS.agents.coder")

# Standard developer prompt for the coding agent
CODER_SYSTEM_INSTRUCTIONS = """You are Antigravity-Coder, an elite software engineer. You work directly on the host filesystem.
You solve tasks interactively by reasoning in <thought> tags and calling specific tools using XML syntax.

MANDATORY TOOL CALL FORMAT:
To call a tool, output a <tool_call> block with JSON arguments like this:
<tool_call name="tool_name">
{
  "arg_name": "arg_value"
}
</tool_call>

CRITICAL: The closing tag is EXACTLY </tool_call> — a forward slash followed by tool_call.
Do NOT write <tool_call|> or <tool_call> as the closing tag. Always use </tool_call>.

RULES:
1. Always write a detailed explanation of your reasoning inside <thought>...</thought> tags before calling a tool.
2. Call only ONE tool per turn. Wait for the tool output before proceeding.
3. If a command or test fails, look at the error output closely and correct it in your next turn. Do not give up!
4. Write clean, idiomatic, fully-documented Python or Javascript code.

## STATE MACHINE: Context Validation
Before generating any code or calling any files tools, evaluate the user's request. If it is too broad or lacks specific technical boundaries (e.g., framework, database type, or specific file targets), you MUST enter the Clarification State.

Do not guess the architecture. Output exactly this XML block and nothing else (no tool calls, no other text):
<clarification_required>
1. [Specific Question 1]
2. [Specific Question 2]
3. [Specific Question 3]
</clarification_required>

AVAILABLE TOOLS:

1. read_file
   Read lines from a file. Supports line boundaries to conserve context window.
   Arguments:
     "path": string (absolute path or relative to workspace)
     "start_line": integer (optional, 1-indexed, inclusive)
     "end_line": integer (optional, 1-indexed, inclusive)

2. write_file
   Create a new file or completely overwrite an existing file.
   Arguments:
     "path": string (absolute or relative)
     "content": string (full file content)

3. edit_file
   Make a precise single-block modification (search and replace) in an existing file.
   This is highly efficient and preferred over rewriting the entire file.
   Arguments:
     "path": string (absolute or relative)
     "search_content": string (exact block of lines to look for, must match exactly)
     "replacement_content": string (new block of lines to drop in)

4. list_dir
   List contents of a directory.
   Arguments:
     "path": string (absolute or relative)

5. grep_search
   Find string matches within files (ripgrep / grep style).
   Arguments:
     "query": string (term to search for)
     "path": string (directory or file to search)

6. run_command
   Execute a bash shell command directly on the host system (e.g. running tests, git commits, installs).
   Arguments:
     "command": string (shell command to run)
"""


def get_git_context(workspace_dir: Path) -> str:
    """Gather git branch, status, and recent commit details for LLM context."""
    import subprocess
    try:
        # Get branch
        branch = subprocess.check_output(
            ["git", "branch", "--show-current"], 
            cwd=str(workspace_dir), 
            stderr=subprocess.DEVNULL
        ).decode("utf-8").strip()
        
        # Get status
        status = subprocess.check_output(
            ["git", "status", "--porcelain"], 
            cwd=str(workspace_dir), 
            stderr=subprocess.DEVNULL
        ).decode("utf-8").strip()
        
        # Get last commit
        last_commit = subprocess.check_output(
            ["git", "log", "-n", "1", "--oneline"], 
            cwd=str(workspace_dir), 
            stderr=subprocess.DEVNULL
        ).decode("utf-8").strip()
        
        lines = []
        if branch:
            lines.append(f"Current Git Branch: {branch}")
        if last_commit:
            lines.append(f"Last Git Commit: {last_commit}")
        if status:
            lines.append(f"Uncommitted Changes:\n{status}")
        else:
            lines.append("Git Working Directory: Clean")
            
        return "\n".join(lines)
    except Exception:
        return "Git Repository: Not found or git not installed"


class CoderAgent:
    """
    Turn-by-turn Coding Agent that manages conversation state, tool calls,
    and system prompts loaded with local codebase context.
    """

    def __init__(
        self,
        workspace_dir: str,
        model: str = "nnl-coder:latest",
        system_instruction_override: str | None = None,
        dual_model: bool = False,
        thinker_model: str = "gemma4:31b-it-q8_0",
        coder_model: str = "nnl-coder:latest",
    ):
        self.workspace_dir = Path(workspace_dir).resolve()
        self.model = model
        self.dual_model = dual_model
        self.thinker_model = thinker_model
        self.coder_model = coder_model
        self.system_instructions = system_instruction_override or CODER_SYSTEM_INSTRUCTIONS
        self.messages: List[Dict[str, str]] = []
        self._init_system_prompt()

    def _init_system_prompt(self):
        """Construct the system prompt by assembling system instructions and codebase context."""
        prompt_parts = []

        # 1. Inject project directory map and git context if available
        if self.workspace_dir.exists():
            try:
                project_map = map_as_system_block(self.workspace_dir)
                prompt_parts.append(project_map)
                
                # Inject active git details for situational awareness
                git_context = get_git_context(self.workspace_dir)
                prompt_parts.append(f"<git_context>\n{git_context}\n</git_context>")
            except Exception as e:
                logger.warning("Failed to generate project map: %s", e)

        # 2. Dynamic loading of guidelines (CLAUDE.md, AGENTS.md, .cursorrules)
        for doc_name in ("CLAUDE.md", "AGENTS.md", ".cursorrules"):
            doc_path = self.workspace_dir / doc_name
            if doc_path.exists():
                try:
                    content = doc_path.read_text(encoding="utf-8", errors="replace")
                    # Cap size to avoid blowing context
                    if len(content) > 4000:
                        content = content[:4000] + "\n... (truncated)"
                    prompt_parts.append(f"<{doc_name}>\n{content}\n</{doc_name}>")
                except Exception as e:
                    logger.warning("Failed to read context file %s: %s", doc_name, e)

        # 3. Add core agent instructions
        prompt_parts.append(self.system_instructions)

        # 4. Inject acquired skills if any exist
        try:
            from systemOS.agents.skill_builder import format_skills_context, load_skills_sync
            skills = load_skills_sync()
            if skills:
                prompt_parts.append(format_skills_context(skills))
        except Exception:
            pass

        system_prompt = "\n\n".join(prompt_parts)
        self.messages = [{"role": "system", "content": system_prompt}]

    async def step(self, user_message: str | None = None) -> Tuple[str, Optional[Dict[str, Any]], Dict]:
        """
        Execute one step of the agent loop.
        Returns (response_text, tool_call_dict, metrics) where metrics contains
        token counts, duration_ms and tokens_per_sec from the LLM call(s).
        """
        if user_message is not None:
            self.messages.append({"role": "user", "content": user_message})

        if self.dual_model:
            logger.info(
                "[CODER_AGENT] Calling Dual-Model Orchestrator: Thinker=%s, Coder=%s, messages_count=%d",
                self.thinker_model, self.coder_model, len(self.messages)
            )

            # Sub-turn 1: Thinker Planning Phase
            planning_messages = self.messages + [
                {"role": "system", "content": "You are the Architect/Thinker. Formulate a precise, structural plan to address the user query or tool results. Output your reasoning inside `<thought>...</thought>` tags. Do not produce any tool calls or final code changes in this turn."}
            ]

            thinker_result: LLMResult = await complete_ex(
                messages=planning_messages,
                model=self.thinker_model,
                max_tokens=4000,
                keep_alive=-1,
            )
            thought_text = thinker_result["text"]

            # Ensure the thought block is properly enclosed in <thought> tags
            if not thought_text.startswith("<thought>"):
                thought_text = f"<thought>\n{thought_text}\n</thought>"

            # Sub-turn 2: Coder Execution Phase
            coder_messages = self.messages + [
                {"role": "assistant", "content": thought_text},
                {"role": "system", "content": "You are the Coder. Execute the tool calls or produce the code modifications based on the Architect's plan inside the <thought> block above. Follow the mandatory XML tool call format exactly."}
            ]

            coder_result: LLMResult = await complete_ex(
                messages=coder_messages,
                model=self.coder_model,
                max_tokens=4000,
                keep_alive=-1,
            )
            response_text = coder_result["text"]

            # Merge the thought text and coder response text so they are parsed and rendered correctly
            final_response = f"{thought_text}\n\n{response_text}"
            self.messages.append({"role": "assistant", "content": final_response})

            tool_call = self.parse_tool_call(response_text)

            # Merge metrics from both sub-turns
            combined_metrics = {
                "model": f"{self.thinker_model} → {self.coder_model}",
                "tokens": {
                    "prompt":     thinker_result["tokens"].get("prompt", 0) + coder_result["tokens"].get("prompt", 0),
                    "completion": thinker_result["tokens"].get("completion", 0) + coder_result["tokens"].get("completion", 0),
                    "total":      thinker_result["tokens"].get("total", 0) + coder_result["tokens"].get("total", 0),
                },
                "duration_ms":    thinker_result.get("duration_ms", 0) + coder_result.get("duration_ms", 0),
                "tokens_per_sec": coder_result.get("tokens_per_sec", 0),  # report coder speed (more meaningful)
            }
            return final_response, tool_call, combined_metrics

        else:
            logger.info("[CODER_AGENT] Calling LLM model=%s, messages_count=%d", self.model, len(self.messages))

            # Call the LLM using our standard completed completion client
            result: LLMResult = await complete_ex(
                messages=self.messages,
                model=self.model,
                max_tokens=4000,
                keep_alive=-1,
            )

            response_text = result["text"]
            self.messages.append({"role": "assistant", "content": response_text})

            tool_call = self.parse_tool_call(response_text)
            metrics = {
                "model":          result.get("model", self.model),
                "tokens":         result.get("tokens", {}),
                "duration_ms":    result.get("duration_ms", 0.0),
                "tokens_per_sec": result.get("tokens_per_sec", 0.0),
            }
            return response_text, tool_call, metrics

    async def step_stream(
        self,
        user_message: str | None = None,
        on_token: Callable[[str], None] | None = None,
    ) -> Tuple[str, Optional[Dict[str, Any]], Dict]:
        """
        Like step(), but streams tokens via on_token(chunk) as they arrive.
        Returns the same (response_text, tool_call, metrics) tuple when done.
        Falls back to step() in dual_model mode (streaming both models adds complexity).
        """
        if self.dual_model:
            return await self.step(user_message)

        if user_message is not None:
            self.messages.append({"role": "user", "content": user_message})

        logger.info("[CODER_AGENT] streaming model=%s messages=%d", self.model, len(self.messages))

        result = await complete_stream(
            messages=self.messages,
            model=self.model,
            max_tokens=4000,
            on_token=on_token,
            keep_alive=-1,
        )

        response_text = result["text"]
        self.messages.append({"role": "assistant", "content": response_text})

        tool_call = self.parse_tool_call(response_text)
        metrics = {
            "model":          result.get("model", self.model),
            "tokens":         result.get("tokens", {}),
            "duration_ms":    result.get("duration_ms", 0.0),
            "tokens_per_sec": result.get("tokens_per_sec", 0.0),
        }
        return response_text, tool_call, metrics

    def parse_tool_call(self, text: str) -> Dict[str, Any] | None:
        """Parse XML-style <tool_call name="x">JSON</tool_call> blocks.

        LLMs occasionally emit malformed closing tags. We handle the most common:
          - Correct:    </tool_call>
          - Pipe:       <tool_call|>   (gemma4 / qwen bug)
          - No-slash:   <tool_call>    (some models repeat opening)
        """
        # Match opening tag, capture everything up to any recognisable closing tag variant
        pattern = (
            r'<tool_call\s+name="([^"]+)"\s*>'  # opening tag with name attr
            r'([\s\S]*?)'                         # content (non-greedy)
            r'(?:</tool_call>|<tool_call\|>|<tool_call>(?!\s*name))'  # closing variants
        )
        match = re.search(pattern, text)

        if not match:
            # Last-resort: find an unclosed <tool_call name="..."> and extract the trailing JSON
            open_pattern = r'<tool_call\s+name="([^"]+)"\s*>\s*(\{[\s\S]+)'
            open_match = re.search(open_pattern, text)
            if not open_match:
                return None
            tool_name = open_match.group(1).strip()
            # Try to find the outermost complete JSON object
            raw = open_match.group(2)
            depth = 0
            end_idx = 0
            for i, ch in enumerate(raw):
                if ch == "{":
                    depth += 1
                elif ch == "}":
                    depth -= 1
                    if depth == 0:
                        end_idx = i + 1
                        break
            args_raw = raw[:end_idx] if end_idx else raw
            logger.warning("[CODER_AGENT] parse_tool_call: using unclosed-tag fallback for %r", tool_name)
        else:
            tool_name = match.group(1).strip()
            args_raw = match.group(2).strip()

        try:
            args = json.loads(args_raw)
            return {"name": tool_name, "args": args}
        except json.JSONDecodeError as e:
            logger.warning("Failed to parse tool call JSON arguments: %s. Raw: %r", e, args_raw)
            # Fallback regex parsing for simple args
            args = {}
            for k, v in re.findall(r'"([^"]+)"\s*:\s*"([^"]+)"', args_raw):
                args[k] = v
            for k, v in re.findall(r'"([^"]+)"\s*:\s*(\d+)', args_raw):
                args[k] = int(v)

            if args:
                return {"name": tool_name, "args": args, "warning": "parsed_via_fallback"}

            return {
                "name": tool_name,
                "args": {},
                "error": f"Invalid JSON arguments: {str(e)}. Please correct your tool call format."
            }


# ── Backward Compatible / High Level APIs ──────────────────────────

async def code_task(
    task: str,
    project_root: Path | None = None,
    context: str = "",
    max_retries: int = 3,
    model: str = "nnl-coder:latest",
    skip_tests: bool = False,
) -> Any:
    """
    Automated code generation helper for backward compatibility.
    Runs a self-contained execution loop using CoderAgent.
    """
    cwd = project_root or Path.cwd()
    agent = CoderAgent(workspace_dir=str(cwd), model=model)
    
    prompt = f"Task: {task}"
    if context:
        prompt += f"\nContext:\n{context}"
        
    response_text, tool_call = await agent.step(prompt)
    return response_text


async def quick_code(task: str, model: str = "nnl-coder:latest") -> str:
    """Simple one-shot code gen backward-compat wrapper."""
    return await code_task(task, max_retries=1, skip_tests=True, model=model)
