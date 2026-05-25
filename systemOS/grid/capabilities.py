# systemOS/grid/capabilities.py
"""
Maps config/models.py MODELS keys → hardware_req tags used in grid_tasks.hardware_req.
Workers call build_capabilities() at startup to auto-derive their capability set.
"""
import os
import logging
from systemOS.config.models import MODELS

logger = logging.getLogger(__name__)

VRAM_REQUIREMENTS: dict[str, float] = {
    "llm_31b":       34.0,   # gemma4:31b-it-q8_0  (33.8 GB)
    "llm_26b":       18.5,   # gemma4:26b / nnl fine-tunes (18.0 GB)
    "llm_8b":        10.0,   # gemma4:latest auditor (9.6 GB)
    "llm_code_32b":  20.5,   # nnl-coder:latest (19.9 GB)
    "gpu_diffusion":  8.0,   # FLUX-schnell minimum VRAM
    "cpu_only":       0.0,   # embed, fast classification tasks
}

# Maps MODELS dict keys (config/models.py) → hardware_req tags
MODEL_KEY_TO_HW_REQ: dict[str, str] = {
    "architect":    "llm_31b",
    "researcher":   "llm_31b",
    "orchestrator": "llm_31b",
    "mapmaker":     "llm_31b",
    "content":      "llm_26b",
    "finance":      "llm_26b",
    "legal":        "llm_26b",
    "precise":      "llm_26b",
    "refiner":      "llm_26b",
    "fast":         "llm_26b",
    "coder":        "llm_code_32b",
    "auditor":      "llm_8b",
    "vision":       "llm_8b",
    "embed":        "cpu_only",
}


def get_node_vram_gb() -> float:
    """Read NODE_VRAM_GB from .env. Returns 0.0 (cpu_only) if unset or invalid."""
    try:
        return float(os.getenv("NODE_VRAM_GB", "0"))
    except ValueError:
        logger.warning("Invalid NODE_VRAM_GB env var — defaulting to 0.0")
        return 0.0


def build_capabilities(vram_gb: float | None = None) -> list[str]:
    """
    Return hardware_req tags this node can serve, derived from available VRAM.
    Always includes 'cpu_only'. On a 64 GB node returns all tags.

    Usage in worker.py:
        from systemOS.grid.capabilities import build_capabilities
        caps = build_capabilities()  # reads NODE_VRAM_GB from .env
    """
    if vram_gb is None:
        vram_gb = get_node_vram_gb()
    return sorted(tag for tag, req_gb in VRAM_REQUIREMENTS.items() if req_gb <= vram_gb)


def model_for_task(hardware_req: str) -> str | None:
    """Reverse lookup: hardware_req → Ollama model name (first matching MODELS entry)."""
    for model_key, hw_tag in MODEL_KEY_TO_HW_REQ.items():
        if hw_tag == hardware_req:
            cfg = MODELS.get(model_key)
            if cfg:
                return cfg.get("model")
    return None
