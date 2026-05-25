#!/usr/bin/env python3
"""
Quick diagnostic: loads gemma4:31b with a specific num_ctx via native /api/chat
and reports the actual VRAM usage from /api/ps.
Run: python3 /home/szmyt/server-services/test_ctx.py
"""
import asyncio
import httpx
import sys

BASE = "http://macbook-pro:11434"
MODEL = "gemma4:31b-it-q8_0"
TEST_CTX = int(sys.argv[1]) if len(sys.argv) > 1 else 8192

async def main():
    print(f"\nTesting {MODEL} with num_ctx={TEST_CTX}")
    print("Sending request to native /api/chat ...")

    async with httpx.AsyncClient(timeout=300.0) as client:
        resp = await client.post(
            f"{BASE}/api/chat",
            json={
                "model": MODEL,
                "messages": [{"role": "user", "content": "say hi"}],
                "stream": False,
                "keep_alive": 60,      # keep loaded so we can check VRAM
                "options": {
                    "num_ctx": TEST_CTX,
                    "num_predict": 5,
                },
            }
        )
        resp.raise_for_status()
        d = resp.json()
        print(f"Response:          {d.get('message',{}).get('content','')[:60]}")
        print(f"prompt_eval_count: {d.get('prompt_eval_count')}")
        print(f"eval_count:        {d.get('eval_count')}")

        # Check VRAM usage immediately while model is still loaded
        ps = await client.get(f"{BASE}/api/ps", timeout=5.0)
        ps.raise_for_status()
        models = ps.json().get("models", [])
        print("\n--- VRAM usage (from /api/ps) ---")
        if not models:
            print("  No models loaded")
        for m in models:
            vram_gb = m.get("size_vram", 0) / 1024**3
            total_gb = m.get("size", 0) / 1024**3
            print(f"  {m['name']}")
            print(f"    VRAM:  {vram_gb:.2f} GB")
            print(f"    Total: {total_gb:.2f} GB")
            # The key field - what context size did Ollama actually use?
            details = m.get("details", {})
            print(f"    Details: {details}")

        # Unload
        print("\nUnloading model...")
        await client.post(
            f"{BASE}/api/generate",
            json={"model": MODEL, "keep_alive": 0, "prompt": ""},
        )
        print("Done.")

asyncio.run(main())
