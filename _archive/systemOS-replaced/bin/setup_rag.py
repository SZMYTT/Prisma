#!/usr/bin/env python3
"""
RAG/Memory stack setup checker and bootstrapper.

Run this once after deploying Qdrant + RAGFlow to verify everything is connected.

    source .venv/bin/activate
    python -m systemOS.bin.setup_rag

It will:
  1. Check Qdrant is reachable
  2. Check RAGFlow is reachable
  3. Check nomic-embed-text is available on Ollama (pull it if not)
  4. Check Neo4j is reachable
  5. Print a summary with next steps
"""

import asyncio
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from dotenv import load_dotenv
load_dotenv()

import httpx

_QDRANT_HOST    = os.getenv("QDRANT_HOST", "localhost")
_QDRANT_PORT    = os.getenv("QDRANT_PORT", "6333")
_RAGFLOW_URL    = os.getenv("RAGFLOW_URL", "http://localhost:8088")
_OLLAMA_URL     = os.getenv("OLLAMA_URL", "http://100.76.139.41:11434")
_NEO4J_URI      = os.getenv("NEO4J_URI", "bolt://localhost:7687")
_EMBED_MODEL    = os.getenv("MEMORY_EMBED_MODEL", "nomic-embed-text")

_G  = "\033[92m✅"
_W  = "\033[93m⚠️ "
_E  = "\033[91m✗ "
_R  = "\033[0m"


async def check_qdrant() -> bool:
    try:
        async with httpx.AsyncClient(timeout=5.0) as c:
            r = await c.get(f"http://{_QDRANT_HOST}:{_QDRANT_PORT}/healthz")
            if r.status_code == 200:
                print(f"{_G} Qdrant    — http://{_QDRANT_HOST}:{_QDRANT_PORT}{_R}")
                return True
    except Exception as e:
        pass
    print(f"{_E} Qdrant    — not reachable at {_QDRANT_HOST}:{_QDRANT_PORT}{_R}")
    print(f"     Fix: docker compose up -d qdrant")
    return False


async def check_ragflow() -> bool:
    try:
        async with httpx.AsyncClient(timeout=8.0) as c:
            r = await c.get(f"{_RAGFLOW_URL}/api/v1/health", follow_redirects=True)
            if r.status_code in (200, 401, 404):  # 401 = running but needs auth key
                print(f"{_G} RAGFlow   — {_RAGFLOW_URL}{_R}")
                return True
    except Exception:
        pass
    print(f"{_W} RAGFlow   — not reachable at {_RAGFLOW_URL}{_R}")
    print(f"     It may still be starting (large image). Wait 2 min then retry.")
    print(f"     Start: docker compose up -d ragflow")
    return False


async def check_ollama() -> tuple[bool, bool]:
    """Returns (ollama_up, embed_model_present)."""
    try:
        async with httpx.AsyncClient(timeout=8.0) as c:
            r = await c.get(f"{_OLLAMA_URL}/api/tags")
            if r.status_code == 200:
                models = [m["name"] for m in r.json().get("models", [])]
                embed_ok = any(_EMBED_MODEL.split(":")[0] in m for m in models)
                print(f"{_G} Ollama    — {_OLLAMA_URL}{_R}")
                if embed_ok:
                    print(f"{_G} Embedding — {_EMBED_MODEL} present{_R}")
                else:
                    print(f"{_W} Embedding — {_EMBED_MODEL} NOT found{_R}")
                    print(f"     Fix: ollama pull {_EMBED_MODEL}  (run on Mac)")
                return True, embed_ok
    except Exception:
        pass
    print(f"{_W} Ollama    — not reachable at {_OLLAMA_URL}{_R}")
    print(f"     Mac may be asleep / Tailscale offline. mem0 needs Ollama to initialise.")
    return False, False


async def check_neo4j() -> bool:
    try:
        async with httpx.AsyncClient(timeout=5.0) as c:
            r = await c.get("http://localhost:7474")
            if r.status_code in (200, 301, 302):
                print(f"{_G} Neo4j     — http://localhost:7474{_R}")
                return True
    except Exception:
        pass
    print(f"{_W} Neo4j     — not reachable (graph memory will be disabled){_R}")
    print(f"     Start: docker compose up -d neo4j")
    return False


async def main():
    print("\n\033[1m─── RAG/Memory Stack Health Check ─────────────────────\033[0m\n")

    qdrant_ok   = await check_qdrant()
    ragflow_ok  = await check_ragflow()
    ol_ok, em_ok = await check_ollama()
    neo4j_ok    = await check_neo4j()

    print("\n\033[1m─── Summary ────────────────────────────────────────────\033[0m")

    if qdrant_ok and ol_ok and em_ok:
        print(f"\n{_G} mem0 agent memory is ready to use.{_R}")
        print("""
Usage in any agent:
    from systemOS.mcp.mem0 import remember, recall_as_context

    await remember("User prefers bullet-point reports", user_id="daniel")
    context = await recall_as_context("report format", user_id="daniel")
""")
    else:
        print(f"\n{_W} mem0 not fully ready — fix issues above first.{_R}")

    if ragflow_ok:
        print(f"{_G} RAGFlow document RAG is ready.{_R}")
        api_key = os.getenv("RAGFLOW_API_KEY", "")
        if not api_key:
            print(f"\n{_W} RAGFLOW_API_KEY not set in .env{_R}")
            print(f"     1. Open RAGFlow: {_RAGFLOW_URL}")
            print(f"     2. Settings → API → Generate key")
            print(f"     3. Add RAGFLOW_API_KEY=<key> to server-services/.env")
        else:
            print("""
Usage in any agent:
    from systemOS.mcp.rag import query_docs, upload_document

    result = await query_docs("minimum order for bergamot?", dataset_name="Supplier Docs")
    print(result["answer"])
""")

    print("\nServices map:")
    print(f"  Qdrant   → http://localhost:6333  (vector DB)")
    print(f"  RAGFlow  → http://localhost:8088  (document RAG + web UI)")
    print(f"  ChromaDB → http://localhost:8001  (research findings storage)")
    print(f"  Neo4j    → http://localhost:7474  (knowledge graph)")
    print(f"  Ollama   → {_OLLAMA_URL}")
    print()


if __name__ == "__main__":
    asyncio.run(main())
