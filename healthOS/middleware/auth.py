"""
API key authentication for healthOS external API (Swift app via Tailscale).

Usage: Add `api_key: str = Depends(require_api_key)` to any /api/v1/* route.

Configuration: Set API_KEY in .env. The Swift app sends:
    Authorization: Bearer <API_KEY>
"""

import os
from fastapi import Header, HTTPException, status


def require_api_key(authorization: str = Header(default="")) -> str:
    """FastAPI dependency — validates Bearer token against API_KEY env var."""
    configured_key = os.getenv("API_KEY", "")
    if not configured_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="API_KEY not configured on server",
        )
    if not authorization.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authorization header required: Bearer <key>",
        )
    token = authorization.removeprefix("Bearer ").strip()
    if token != configured_key:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Invalid API key",
        )
    return token
