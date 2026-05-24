#!/usr/bin/env python3
import sys
import os
import httpx
from mcp.server.fastmcp import FastMCP

# Initialize FastMCP Server
mcp = FastMCP("AnythingLLM Server")

# Config from environment
ANYTHINGLLM_URL = os.getenv("ANYTHINGLLM_URL", "http://localhost:3002")
ANYTHINGLLM_API_KEY = os.getenv("ANYTHINGLLM_API_KEY", "")

def _get_headers() -> dict:
    if not ANYTHINGLLM_API_KEY:
        raise ValueError("ANYTHINGLLM_API_KEY environment variable is not set. Please generate one in the AnythingLLM UI.")
    return {
        "Authorization": f"Bearer {ANYTHINGLLM_API_KEY}",
        "Content-Type": "application/json"
    }

@mcp.tool()
async def list_anythingllm_workspaces() -> list:
    """
    List all workspaces in AnythingLLM.
    """
    try:
        headers = _get_headers()
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.get(f"{ANYTHINGLLM_URL}/api/v1/workspaces", headers=headers)
            if resp.status_code != 200:
                return [{"error": f"Failed to list workspaces. Status: {resp.status_code}", "detail": resp.text}]
            data = resp.json()
            return data.get("workspaces", [])
    except Exception as e:
        return [{"error": str(e)}]

@mcp.tool()
async def create_anythingllm_workspace(name: str) -> str:
    """
    Create a new workspace in AnythingLLM.
    
    Args:
        name: The display name of the workspace.
    """
    try:
        headers = _get_headers()
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.post(
                f"{ANYTHINGLLM_URL}/api/v1/workspace/new",
                headers=headers,
                json={"name": name}
            )
            if resp.status_code != 200:
                return f"Error: Failed to create workspace. Status: {resp.status_code}, Detail: {resp.text}"
            data = resp.json()
            ws = data.get("workspace", {})
            return f"Successfully created workspace '{ws.get('name')}' with slug '{ws.get('slug')}'."
    except Exception as e:
        return f"Error: {str(e)}"

@mcp.tool()
async def query_anythingllm_workspace(workspace_slug: str, query: str) -> str:
    """
    Ask a question to a specific AnythingLLM workspace (document chat).
    
    Args:
        workspace_slug: The slug of the workspace (e.g. 'general').
        query: The prompt or question to ask.
    """
    try:
        headers = _get_headers()
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(
                f"{ANYTHINGLLM_URL}/api/v1/workspace/{workspace_slug}/chat",
                headers=headers,
                json={
                    "message": query,
                    "mode": "query"  # query mode retrieves docs and formats response, chat mode is regular chat
                }
            )
            if resp.status_code != 200:
                return f"Error: Chat failed. Status: {resp.status_code}, Detail: {resp.text}"
            data = resp.json()
            return data.get("textResponse", "No response returned.")
    except Exception as e:
        return f"Error: {str(e)}"

if __name__ == "__main__":
    mcp.run()
