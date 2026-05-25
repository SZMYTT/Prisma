"""
LLM client abstraction — switches between Ollama (local) and Anthropic based on env.

Shared module. Import from any project:
    from systemOS.llm import complete, complete_ex

Priority:
  1. If OLLAMA_URL is set → use Ollama (configurable model)
  2. Else if OLLAMA_MAC_URL is set → use Ollama (prismaOS compat alias)
  3. Else if ANTHROPIC_API_KEY is set → use Anthropic
  4. Else raise clearly

Usage:
    from systemOS.llm import complete, complete_ex

    # Simple call — returns text string
    text = await complete(messages=[{"role": "user", "content": "..."}], fast=True)

    # Extended call — returns text + token usage + model info
    result = await complete_ex(messages=[...])
    print(result["text"])           # response string
    print(result["tokens"])         # {"prompt": 120, "completion": 340, "total": 460}
    print(result["model"])          # "llama3.3:70b"
    print(result["backend"])        # "ollama" | "anthropic"

    fast=True  → cheaper/smaller model (query generation, classification)
    fast=False → capable model (synthesis, extraction)
    model=...  → override model for this call (Ollama only)
"""

import asyncio
import json
import logging
import os
import time
from collections.abc import AsyncGenerator, Callable
from typing import TypedDict

import httpx
from langfuse import Langfuse

logger = logging.getLogger(__name__)

# Initialize Langfuse client only if keys are present in .env
langfuse_client = None
if os.getenv("LANGFUSE_PUBLIC_KEY") and os.getenv("LANGFUSE_SECRET_KEY"):
    langfuse_client = Langfuse(
        public_key=os.getenv("LANGFUSE_PUBLIC_KEY"),
        secret_key=os.getenv("LANGFUSE_SECRET_KEY"),
        host=os.getenv("LANGFUSE_HOST", "http://localhost:3030")
    )


ANTHROPIC_MODEL_FAST = "claude-haiku-4-5-20251001"
ANTHROPIC_MODEL_FULL = "claude-sonnet-4-6"


class LLMResult(TypedDict):
    text: str
    tokens: dict        # {"prompt": int, "completion": int, "total": int}
    model: str
    backend: str        # "ollama" | "anthropic"
    duration_ms: float  # wall-clock time for the full API round-trip
    tokens_per_sec: float  # completion tokens / duration in seconds


def _local_llm_url() -> str:
    return os.getenv("LOCAL_LLM_URL") or ""


def _ollama_url() -> str:
    """Return the Ollama base URL, falling back to OLLAMA_MAC_URL for prismaOS compat."""
    return (
        os.getenv("OLLAMA_URL")
        or os.getenv("OLLAMA_MAC_URL")
        or ""
    )


def _backend() -> str:
    if _local_llm_url():
        return "local_openai"
    if _ollama_url():
        return "ollama"
    if os.getenv("ANTHROPIC_API_KEY"):
        return "anthropic"
    raise RuntimeError(
        "No LLM backend configured. Set LOCAL_LLM_URL, OLLAMA_URL (for local Ollama) or ANTHROPIC_API_KEY."
    )


async def complete(
    messages: list[dict],
    system: str | None = None,
    fast: bool = False,
    max_tokens: int = 8192,
    model: str | None = None,
    response_format: dict | None = None,
    num_ctx: int | None = None,
    keep_alive: int = 300,
) -> str:
    """
    Send messages to the configured LLM. Returns the response text.

    Args:
        messages:   list of {"role": "user"|"assistant", "content": "..."}
        system:     optional system prompt (prepended as system role)
        fast:       use smaller/faster model (Haiku or same Ollama model)
        max_tokens: max response length
        model:      override the model for this call (Ollama only)
        num_ctx:    context window size (Ollama only) — caps KV cache memory usage
        keep_alive: seconds to keep model in VRAM after call (default 300s)
    """
    result = await complete_ex(messages=messages, system=system, fast=fast,
                               max_tokens=max_tokens, model=model,
                               response_format=response_format, num_ctx=num_ctx,
                               keep_alive=keep_alive)
    return result["text"]


async def complete_ex(
    messages: list[dict],
    system: str | None = None,
    fast: bool = False,
    max_tokens: int = 8192,
    model: str | None = None,
    response_format: dict | None = None,
    num_ctx: int | None = None,
    keep_alive: int = 300,
) -> LLMResult:
    """
    Like complete() but returns the full result including token counts, model info,
    wall-clock duration, and tokens/sec throughput.

    keep_alive: seconds Ollama keeps the model in VRAM after this call (default 300s).
    Set to 0 only when you want to explicitly evict — use unload_model() for that instead.
    """
    backend = _backend()

    if system:
        messages = [{"role": "system", "content": system}] + messages

    t0 = time.monotonic()
    if backend == "local_openai":
        result = await _local_openai(messages, max_tokens, model_override=model,
                                    response_format=response_format)
    elif backend == "ollama":
        result = await _ollama(messages, max_tokens, model_override=model,
                             response_format=response_format, num_ctx=num_ctx,
                             keep_alive=keep_alive)
    else:
        result = await _anthropic(messages, fast, max_tokens)
    duration_ms = (time.monotonic() - t0) * 1000

    completion_tokens = result["tokens"].get("completion", 0)
    tokens_per_sec = (completion_tokens / (duration_ms / 1000)) if duration_ms > 0 else 0.0
    result["duration_ms"] = round(duration_ms, 1)
    result["tokens_per_sec"] = round(tokens_per_sec, 2)

    logger.info(
        "[LLM] %s | model=%s | prompt=%d completion=%d | %.1fs | %.1f tok/s",
        backend, result["model"],
        result["tokens"].get("prompt", 0),
        completion_tokens,
        duration_ms / 1000,
        tokens_per_sec,
    )

    # Log to Langfuse if client is initialized
    if langfuse_client:
        try:
            langfuse_client.generation(
                name="complete-fast" if fast else "complete",
                model=result.get("model", ""),
                input=messages,
                output=result.get("text", ""),
                usage={
                    "prompt_tokens": result["tokens"].get("prompt", 0),
                    "completion_tokens": result["tokens"].get("completion", 0),
                    "total_tokens": result["tokens"].get("total", 0),
                },
                metadata={
                    "backend": result.get("backend", ""),
                    "fast": fast,
                    "duration_ms": result["duration_ms"],
                    "tokens_per_sec": result["tokens_per_sec"],
                }
            )
            langfuse_client.flush()
        except Exception as e:
            logger.warning("[LLM] Langfuse logging failed: %s", e)

    return result


async def complete_stream(
    messages: list[dict],
    system: str | None = None,
    model: str | None = None,
    max_tokens: int = 4000,
    num_ctx: int = 8192,
    on_token: Callable[[str], None] | None = None,
    keep_alive: int = 300,
) -> LLMResult:
    """
    Stream tokens from Ollama, calling on_token(chunk) for each piece.
    Returns the final LLMResult (same shape as complete_ex) when done.

    Falls back to complete_ex for non-Ollama backends (Anthropic doesn't stream here).
    """
    if system:
        messages = [{"role": "system", "content": system}] + messages

    if _backend() != "ollama":
        result = await complete_ex(messages=messages, model=model, max_tokens=max_tokens)
        if on_token:
            on_token(result["text"])
        return result

    model_name = model or os.getenv("OLLAMA_MODEL", "gemma4:26b")
    base_url = _ollama_url()

    payload = {
        "model": model_name,
        "messages": messages,
        "stream": True,
        "keep_alive": keep_alive,
        "options": {"num_ctx": num_ctx, "num_predict": max_tokens},
    }

    full_text = ""
    t0 = time.monotonic()

    async with httpx.AsyncClient(timeout=1200.0) as client:
        async with client.stream("POST", f"{base_url}/api/chat", json=payload) as resp:
            resp.raise_for_status()
            async for line in resp.aiter_lines():
                if not line.strip():
                    continue
                try:
                    data = json.loads(line)
                except json.JSONDecodeError:
                    continue

                chunk = data.get("message", {}).get("content", "")
                if chunk:
                    full_text += chunk
                    if on_token:
                        on_token(chunk)

                if data.get("done"):
                    duration_ms = (time.monotonic() - t0) * 1000
                    completion = data.get("eval_count", 0)
                    prompt_tok = data.get("prompt_eval_count", 0)
                    tok_per_sec = (completion / (duration_ms / 1000)) if duration_ms > 0 else 0.0
                    result = LLMResult(
                        text=full_text.strip(),
                        tokens={"prompt": prompt_tok, "completion": completion,
                                "total": prompt_tok + completion},
                        model=model_name,
                        backend="ollama",
                        duration_ms=round(duration_ms, 1),
                        tokens_per_sec=round(tok_per_sec, 2),
                    )
                    logger.info(
                        "[LLM] stream ollama %s | prompt=%d completion=%d | %.1fs | %.1f tok/s",
                        model_name, prompt_tok, completion, duration_ms / 1000, tok_per_sec,
                    )
                    return result

    # If stream ended without done=true, return what we have
    duration_ms = (time.monotonic() - t0) * 1000
    return LLMResult(
        text=full_text.strip(), tokens={"prompt": 0, "completion": 0, "total": 0},
        model=model_name, backend="ollama",
        duration_ms=round(duration_ms, 1), tokens_per_sec=0.0,
    )

async def _local_openai(
    messages: list[dict],
    max_tokens: int,
    model_override: str | None = None,
    response_format: dict | None = None,
) -> LLMResult:
    model = model_override or os.getenv("LOCAL_LLM_MODEL", "custom-model")
    base_url = _local_llm_url()
    logger.info("[LLM] local_openai %s — %d messages base=%s", model, len(messages), base_url)

    payload = {
        "model": model,
        "messages": messages,
        "max_tokens": max_tokens,
        "temperature": 0.0,
    }
    if response_format:
        # Standard OpenAI uses response_format object e.g. {"type": "json_object"}
        payload["response_format"] = response_format

    async with httpx.AsyncClient(timeout=1200.0) as client:
        resp = await client.post(
            f"{base_url.rstrip('/')}/chat/completions",
            json=payload,
        )
        resp.raise_for_status()
        data = resp.json()

    text = data["choices"][0]["message"]["content"].strip()
    usage = data.get("usage", {})
    tokens = {
        "prompt":     usage.get("prompt_tokens", 0),
        "completion": usage.get("completion_tokens", 0),
        "total":      usage.get("total_tokens", 0),
    }
    return LLMResult(text=text, tokens=tokens, model=model, backend="local_openai",
                     duration_ms=0.0, tokens_per_sec=0.0)



async def _ollama(
    messages: list[dict],
    max_tokens: int,
    model_override: str | None = None,
    response_format: dict | None = None,
    num_ctx: int | None = None,
    keep_alive: int = 300,
) -> LLMResult:
    model = model_override or os.getenv("OLLAMA_MODEL", "gemma4:26b")
    base_url = _ollama_url()
    logger.info("[LLM] ollama %s — %d messages ctx=%s", model, len(messages), num_ctx or "default")

    # Default to a conservative context window to minimise KV-cache VRAM allocation.
    # CRITICAL: must use native /api/chat — the OpenAI-compat /v1/chat/completions endpoint
    # ignores the options field entirely, causing Ollama to allocate the model's full default
    # context (262k for gemma4) in KV cache, blowing VRAM.
    ctx_value = num_ctx or 8192

    payload: dict = {
        "model": model,
        "messages": messages,
        "stream": False,
        "keep_alive": keep_alive,
        "options": {
            "num_ctx": ctx_value,
            "num_predict": max_tokens,
        },
    }
    if response_format:
        # Native endpoint uses 'format' not 'response_format'
        fmt = response_format.get("type", "")
        if fmt == "json_object":
            payload["format"] = "json"

    async with httpx.AsyncClient(timeout=1200.0) as client:
        resp = await client.post(
            f"{base_url}/api/chat",   # <-- native endpoint, respects options.num_ctx
            json=payload,
        )
        resp.raise_for_status()
        data = resp.json()

    # Native /api/chat response format differs from the OpenAI-compat format
    text = data["message"]["content"].strip()
    tokens = {
        "prompt":     data.get("prompt_eval_count", 0),
        "completion": data.get("eval_count", 0),
        "total":      data.get("prompt_eval_count", 0) + data.get("eval_count", 0),
    }
    logger.debug("[LLM] ollama tokens — prompt=%d completion=%d ctx=%d",
                 tokens["prompt"], tokens["completion"], ctx_value)
    return LLMResult(text=text, tokens=tokens, model=model, backend="ollama",
                     duration_ms=0.0, tokens_per_sec=0.0)  # timing filled in by complete_ex


async def unload_model(model: str, wait_secs: int = 15) -> None:
    """
    Explicitly evict the specified model from Ollama's VRAM.

    Strategy:
      1. POST to /api/generate with keep_alive=0 and an empty prompt — this
         is the correct Ollama API incantation to trigger immediate unload.
      2. Poll /api/ps until the model no longer appears in the running list
         (or until wait_secs elapses as a safety timeout).
    """
    try:
        base_url = _ollama_url()
        if not base_url:
            return
        async with httpx.AsyncClient(timeout=30.0) as client:
            # Step 1: send keep_alive=0 via the generate endpoint (not chat)
            # /api/generate accepts keep_alive without requiring a real prompt.
            try:
                await client.post(
                    f"{base_url}/api/generate",
                    json={"model": model, "keep_alive": 0, "prompt": ""},
                )
                logger.info("[LLM] Sent keep_alive=0 unload request for: %s", model)
            except Exception as e:
                logger.debug("[LLM] Unload generate call failed for %s: %s", model, e)

            # Step 2: poll /api/ps until the model is gone
            deadline = asyncio.get_event_loop().time() + wait_secs
            while asyncio.get_event_loop().time() < deadline:
                await asyncio.sleep(2)
                try:
                    ps_resp = await client.get(f"{base_url}/api/ps", timeout=5.0)
                    ps_resp.raise_for_status()
                    running = [m.get("name", "") for m in ps_resp.json().get("models", [])]
                    if not any(model in r for r in running):
                        logger.info("[LLM] Confirmed model unloaded from VRAM: %s", model)
                        return
                except Exception:
                    pass  # /api/ps may not exist on older Ollama builds — just wait

            logger.warning("[LLM] Model %s may still be in VRAM after %ds", model, wait_secs)
    except Exception as e:
        logger.debug("[LLM] unload_model error for %s: %s", model, e)


# Backwards-compatible alias — older code uses complete_with_usage
complete_with_usage = complete_ex


def log_llm_call(
    result: LLMResult,
    service: str = "",
    call_type: str = "",
    fast: bool = False,
) -> None:
    """Log token usage from a complete_ex / complete_with_usage call."""
    tokens = result.get("tokens", {})
    logger.info(
        "[LLM] service=%s call_type=%s fast=%s model=%s prompt=%d completion=%d total=%d",
        service, call_type, fast,
        result.get("model", "?"),
        tokens.get("prompt", 0),
        tokens.get("completion", 0),
        tokens.get("total", 0),
    )


async def _anthropic(
    messages: list[dict],
    fast: bool,
    max_tokens: int,
) -> LLMResult:
    import anthropic

    model = ANTHROPIC_MODEL_FAST if fast else ANTHROPIC_MODEL_FULL
    logger.debug("[LLM] anthropic %s", model)

    system_text = None
    filtered = []
    for m in messages:
        if m["role"] == "system":
            system_text = m["content"]
        else:
            filtered.append(m)

    client = anthropic.Anthropic(api_key=os.getenv("ANTHROPIC_API_KEY", ""))
    kwargs = dict(model=model, max_tokens=8192, messages=filtered)
    if system_text:
        kwargs["system"] = system_text

    msg = client.messages.create(**kwargs)
    text = msg.content[0].text.strip()
    tokens = {
        "prompt":     msg.usage.input_tokens,
        "completion": msg.usage.output_tokens,
        "total":      msg.usage.input_tokens + msg.usage.output_tokens,
    }
    logger.debug("[LLM] anthropic tokens — input=%d output=%d", tokens["prompt"], tokens["completion"])
    return LLMResult(text=text, tokens=tokens, model=model, backend="anthropic")
