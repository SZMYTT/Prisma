"""
One-shot Fitbit token exchange — run this after copying the code from the redirect URL.

Usage:
    python scripts/connect_fitbit.py <code_from_url>
"""

import asyncio
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))

from dotenv import load_dotenv
load_dotenv(Path(__file__).parent.parent / ".env")

from db import get_conn
from services import fitbit as fitbit_svc


async def main(code: str):
    print(f"Exchanging code: {code[:12]}...")
    try:
        token_data = await fitbit_svc.exchange_code(code)
    except Exception as e:
        print(f"ERROR: Token exchange failed — {e}")
        print("The code may have expired (they last ~10 minutes). Try the auth URL again.")
        return

    with get_conn() as conn:
        fitbit_svc._save_tokens(conn, token_data)

    print("Connected! Tokens saved to DB.")
    print(f"  Scope:   {token_data.get('scope')}")
    print(f"  Expires: {token_data.get('expires_in', 0) // 3600}h")
    print()
    print("Now run the backfill:")
    print("  python scripts/backfill_fitbit.py")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python scripts/connect_fitbit.py <code>")
        print()
        print("Get the code by visiting the auth URL and copying it from the")
        print("redirect URL bar after approving (e.g. ?code=abc123...)")
        sys.exit(1)

    asyncio.run(main(sys.argv[1]))
