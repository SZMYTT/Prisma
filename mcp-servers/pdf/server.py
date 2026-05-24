#!/usr/bin/env python3
import sys
from pathlib import Path

# Add server-services to sys.path
sys.path.insert(0, "/home/szmyt/server-services")

try:
    from systemOS.mcp.pdf import generate_pdf, invoice_pdf
except ImportError as e:
    print(f"Error importing PDF module: {e}", file=sys.stderr)
    sys.exit(1)

from mcp.server.fastmcp import FastMCP

# Initialize FastMCP Server
mcp = FastMCP("PDF Server")

@mcp.tool()
async def create_pdf_from_html(html: str, output_path: str) -> str:
    """
    Generate a PDF from HTML string and save it to the specified local path.
    
    Args:
        html: The HTML markup string to render.
        output_path: Absolute or relative local path where the PDF should be written.
    """
    try:
        path = Path(output_path).expanduser().resolve()
        # Create parent directories if they don't exist
        path.parent.mkdir(parents=True, exist_ok=True)
        
        pdf_bytes = await generate_pdf(html)
        if not pdf_bytes:
            return "Error: Failed to generate PDF bytes (check libraries)."
            
        path.write_bytes(pdf_bytes)
        return f"Successfully generated PDF and saved to: {path}"
    except Exception as e:
        return f"Error: {str(e)}"

@mcp.tool()
async def create_invoice_pdf(invoice_data: dict, output_path: str) -> str:
    """
    Generate a beautifully styled modern invoice PDF from invoice metadata and save it locally.
    
    Args:
        invoice_data: Dict with keys: business_name, business_email, customer_name,
                      customer_email, invoice_number, date, notes, currency (default '£'),
                      items (list of dicts with: name, qty, unit_price).
        output_path: Absolute or relative local path to write the PDF.
    """
    try:
        path = Path(output_path).expanduser().resolve()
        path.parent.mkdir(parents=True, exist_ok=True)
        
        pdf_bytes = await invoice_pdf(invoice_data)
        if not pdf_bytes:
            return "Error: Failed to generate invoice PDF bytes."
            
        path.write_bytes(pdf_bytes)
        return f"Successfully generated invoice PDF and saved to: {path}"
    except Exception as e:
        return f"Error: {str(e)}"

if __name__ == "__main__":
    mcp.run()
