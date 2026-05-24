#!/usr/bin/env python3
import sys
import httpx
from bs4 import BeautifulSoup
import html2text
from mcp.server.fastmcp import FastMCP

# Initialize FastMCP Server
mcp = FastMCP("Crawl Server")

@mcp.tool()
async def crawl_url(url: str) -> str:
    """
    Crawl a URL and return its contents converted to clean Markdown.
    
    Args:
        url: The absolute HTTP/HTTPS URL to crawl.
    """
    headers = {
        "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8",
        "Accept-Language": "en-US,en;q=0.5",
    }
    try:
        async with httpx.AsyncClient(follow_redirects=True, headers=headers, timeout=20.0) as client:
            response = await client.get(url)
            if response.status_code != 200:
                return f"Error: Failed to fetch URL. Status code: {response.status_code}"
            
            # Parse HTML and remove scripting/style elements
            soup = BeautifulSoup(response.text, "html.parser")
            for element in soup(["script", "style", "nav", "footer", "iframe", "header"]):
                element.decompose()
                
            # Convert clean HTML to clean Markdown
            h = html2text.HTML2Text()
            h.ignore_links = False
            h.ignore_images = False
            h.body_width = 0  # No wrapping
            
            markdown = h.handle(str(soup))
            if not markdown.strip():
                return "Crawl succeeded but returned empty content."
            return markdown.strip()
    except Exception as e:
        return f"Error occurred during crawl: {str(e)}"

if __name__ == "__main__":
    mcp.run()
