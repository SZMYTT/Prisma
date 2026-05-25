"""
systemOS skill_builder — Dynamic tool acquisition.

Scrapes API documentation (URL or package name), uses the LLM to generate
a CLI-invocable tool wrapper, and persists it to ~/.systemOS/skills/.

CoderAgent loads these skills at init time and injects them as context.

Usage:
    from systemOS.agents.skill_builder import acquire_skill, load_skills, list_skills
    await acquire_skill("stripe", "https://stripe.com/docs/api")
    skills = await load_skills()
"""

from __future__ import annotations

import asyncio
import json
import logging
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

logger = logging.getLogger(__name__)

SKILLS_DIR = Path.home() / ".systemOS" / "skills"

_ACQUIRE_SYSTEM = """You are a tool-schema generator. Given documentation or a README for a library or API,
produce a single JSON object describing a CLI-invocable skill that a coding agent can call.

The JSON must have exactly these fields:
{
  "name": "<snake_case_skill_name>",
  "description": "<one sentence: what this skill does>",
  "usage_example": "<a short Python snippet or CLI invocation showing typical use>",
  "install_hint": "<pip install ... or brew install ... if needed, else empty string>",
  "tool_schema": {
    "description": "<same as top-level description>",
    "parameters": {
      "type": "object",
      "properties": {
        "<param_name>": {"type": "string", "description": "..."}
      },
      "required": ["<param_name>"]
    }
  }
}

Respond with ONLY the JSON object. No markdown fences. No extra prose."""


# ── Internal helpers ──────────────────────────────────────────────────────────

def _skills_dir() -> Path:
    SKILLS_DIR.mkdir(parents=True, exist_ok=True)
    return SKILLS_DIR


def _skill_path(name: str) -> Path:
    return _skills_dir() / f"{name}.json"


def _is_url(source: str) -> bool:
    return source.startswith("http://") or source.startswith("https://")


async def _fetch_docs(source: str) -> str:
    """Fetch documentation text from a URL or a package name."""
    if _is_url(source):
        try:
            from systemOS.mcp.browser import scrape
            text = await scrape(source, max_chars=6000)
            return text or f"No content scraped from {source}"
        except Exception as exc:
            logger.warning("Browser scrape failed (%s); using source string directly", exc)
            return f"Documentation source: {source}"

    # Package name — try pip show + README
    docs_parts: list[str] = []
    try:
        result = subprocess.run(
            [sys.executable, "-m", "pip", "show", source],
            capture_output=True, text=True, timeout=10,
        )
        if result.returncode == 0:
            docs_parts.append(result.stdout.strip())
    except Exception:
        pass

    # Try to find a README in the installed package
    try:
        import importlib.util
        spec = importlib.util.find_spec(source)
        if spec and spec.origin:
            pkg_dir = Path(spec.origin).parent
            for readme_name in ("README.md", "README.rst", "README.txt", "README"):
                readme = pkg_dir / readme_name
                if readme.exists():
                    content = readme.read_text(errors="replace")[:4000]
                    docs_parts.append(f"README:\n{content}")
                    break
    except Exception:
        pass

    if docs_parts:
        return "\n\n".join(docs_parts)
    return f"Package: {source}\n(No detailed documentation found — generate a generic wrapper)"


def _parse_json_from_response(text: str) -> dict[str, Any] | None:
    """Extract a JSON object from LLM output, tolerating fenced code blocks."""
    # Strip markdown fences if present
    text = re.sub(r"^```(?:json)?\s*", "", text.strip(), flags=re.MULTILINE)
    text = re.sub(r"\s*```$", "", text.strip(), flags=re.MULTILINE)
    text = text.strip()

    # Try direct parse
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        pass

    # Try to extract first {...} block
    match = re.search(r"\{[\s\S]+\}", text)
    if match:
        try:
            return json.loads(match.group(0))
        except json.JSONDecodeError:
            pass

    return None


# ── Public API ────────────────────────────────────────────────────────────────

async def acquire_skill(name: str, source: str) -> dict[str, Any]:
    """Scrape docs for `source` and generate a skill JSON, saved to ~/.systemOS/skills/.

    Args:
        name:   Identifier for the skill (snake_case). Used as filename.
        source: URL to API docs, or a Python package name.

    Returns:
        The saved skill dict.

    Raises:
        ValueError: If the LLM output cannot be parsed as valid skill JSON.
    """
    from systemOS.llm import complete

    logger.info("Acquiring skill '%s' from %s", name, source)
    docs = await _fetch_docs(source)

    messages = [
        {
            "role": "user",
            "content": (
                f"Generate a skill schema for the following library/API.\n"
                f"Skill name to use: {name}\n\n"
                f"Documentation:\n{docs}"
            ),
        }
    ]

    raw = await complete(messages, system=_ACQUIRE_SYSTEM, max_tokens=1024)
    skill = _parse_json_from_response(raw)

    if skill is None:
        raise ValueError(
            f"Could not parse skill JSON from LLM response.\nRaw output:\n{raw}"
        )

    # Normalise and stamp
    skill["name"] = name
    skill["source"] = source
    skill["acquired_at"] = datetime.now(timezone.utc).isoformat()

    path = _skill_path(name)
    path.write_text(json.dumps(skill, indent=2), encoding="utf-8")
    logger.info("Skill '%s' saved to %s", name, path)
    return skill


async def load_skills() -> list[dict[str, Any]]:
    """Load all acquired skills from ~/.systemOS/skills/."""
    skills_dir = _skills_dir()
    skills: list[dict[str, Any]] = []
    for path in sorted(skills_dir.glob("*.json")):
        try:
            skills.append(json.loads(path.read_text(encoding="utf-8")))
        except Exception as exc:
            logger.warning("Could not load skill file %s: %s", path, exc)
    return skills


async def list_skills() -> list[str]:
    """Return names of all acquired skills."""
    return [s["name"] for s in await load_skills()]


def load_skills_sync() -> list[dict[str, Any]]:
    """Synchronous variant for use in __init__ contexts."""
    skills_dir = _skills_dir()
    skills: list[dict[str, Any]] = []
    for path in sorted(skills_dir.glob("*.json")):
        try:
            skills.append(json.loads(path.read_text(encoding="utf-8")))
        except Exception:
            pass
    return skills


def format_skills_context(skills: list[dict[str, Any]]) -> str:
    """Format skills list as a compact context block for injection into agent system prompts."""
    if not skills:
        return ""
    lines = ["<acquired_skills>", "The following skills were previously acquired and are available:"]
    for s in skills:
        name = s.get("name", "?")
        desc = s.get("description", "")
        example = s.get("usage_example", "")
        lines.append(f"  - {name}: {desc}")
        if example:
            lines.append(f"    Example: {example}")
    lines.append("</acquired_skills>")
    return "\n".join(lines)
