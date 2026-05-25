"""
Promptfoo custom Python provider bridge.
Implements the call_api interface to route evaluations directly to
your local gemma4:31b-it-q8_0 model via systemOS.llm.
"""

import asyncio
import sys
from pathlib import Path

# Dynamically locate and bootstrap .venv packages so they are importable by the system Python
current_file_dir = Path(__file__).parent.resolve()
workspace_dir = current_file_dir.parent.parent
sys.path.insert(0, str(workspace_dir))

# Scan lib directory inside the .venv for Python version specific packages
venv_lib_dir = workspace_dir / ".venv" / "lib"
if venv_lib_dir.exists():
    for py_version_dir in venv_lib_dir.glob("python*"):
        site_packages = py_version_dir / "site-packages"
        if site_packages.exists():
            sys.path.insert(0, str(site_packages))

from dotenv import load_dotenv
# Load systemOS config envs
load_dotenv(current_file_dir.parent.parent / ".env")

from systemOS.llm import complete


def call_api(prompt: str, options: dict, context: dict) -> dict:
    """
    Synchronous entrypoint required by Promptfoo.
    Runs our asynchronous complete() function inside a new event loop and returns the output.
    """
    try:
        # Resolve target model from options or default to gemma4:latest
        model = options.get("model") or "gemma4:latest"
        
        # Execute the LLM call synchronously
        response = asyncio.run(
            complete(
                messages=[{"role": "user", "content": prompt}],
                model=model,
                max_tokens=2000,
            )
        )
        
        return {
            "output": response
        }
    except Exception as e:
        return {
            "error": str(e)
        }
