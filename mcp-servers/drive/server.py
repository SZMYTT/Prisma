#!/usr/bin/env python3
import sys
import os
from pathlib import Path

# Add server-services to sys.path so we can import systemOS modules
sys.path.insert(0, "/home/szmyt/server-services")

# Import the Google Drive helpers we restored
try:
    from systemOS.mcp.drive import list_files, find_file, read_file, read_csv, create_file
except ImportError as e:
    print(f"Error importing Google Drive module: {e}", file=sys.stderr)
    sys.exit(1)

from mcp.server.fastmcp import FastMCP

# Initialize FastMCP Server
mcp = FastMCP("Google Drive Server")

@mcp.tool()
async def list_drive_files(folder_id: str = None, query: str = None, limit: int = 50) -> list:
    """
    List files in Google Drive, optionally filtered by folder ID and query string.
    
    Args:
        folder_id: Optional ID of the parent folder to search within.
        query: Optional Drive API search query string (e.g. "name contains 'report'").
        limit: Max number of results to return (default 50).
    """
    return await list_files(folder_id=folder_id, query=query, limit=limit)

@mcp.tool()
async def find_drive_file(name: str, folder_id: str = None) -> dict:
    """
    Find a Google Drive file by its exact name.
    
    Args:
        name: The exact name of the file to find.
        folder_id: Optional ID of the parent folder to search within.
    """
    res = await find_file(name=name, folder_id=folder_id)
    return res or {"message": "File not found"}

@mcp.tool()
async def read_drive_file(file_id: str) -> str:
    """
    Download a Google Drive file and return its text content.
    
    Args:
        file_id: The Google Drive file ID.
    """
    return await read_file(file_id=file_id)

@mcp.tool()
async def read_drive_csv(file_id: str) -> list:
    """
    Download a Google Drive spreadsheet/CSV file and parse it into a list of row dicts.
    
    Args:
        file_id: The Google Drive file ID.
    """
    return await read_csv(file_id=file_id)

@mcp.tool()
async def create_drive_file(name: str, content: str, folder_id: str = None, mime_type: str = "text/plain") -> str:
    """
    Create a new file (or overwrite an existing one with the same name) in Google Drive.
    
    Args:
        name: Name of the file.
        content: String content to write.
        folder_id: Optional parent folder ID where the file should be saved.
        mime_type: MIME type of the file (default 'text/plain').
    """
    file_id = await create_file(name=name, content=content, folder_id=folder_id, mime_type=mime_type)
    if file_id:
        return f"Successfully created/updated file. ID: {file_id}"
    return "Failed to create/update file."

if __name__ == "__main__":
    # Ensure environment variables are loaded
    # The ~/.hermes/config.yaml or the process environment will have GOOGLE_SERVICE_ACCOUNT_FILE
    mcp.run()
