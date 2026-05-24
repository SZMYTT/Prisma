#!/usr/bin/env python3
import sys
import os

# Add server-services to sys.path
sys.path.insert(0, "/home/szmyt/server-services")

try:
    from systemOS.mcp.email import send_email, alert
except ImportError as e:
    print(f"Error importing Email module: {e}", file=sys.stderr)
    sys.exit(1)

from mcp.server.fastmcp import FastMCP

# Initialize FastMCP Server
mcp = FastMCP("Email Server")

@mcp.tool()
async def send_transactional_email(to: str, subject: str, html_body: str, from_name: str = None) -> str:
    """
    Send an email via Resend transactional email API.
    
    Args:
        to: Recipient email address.
        subject: Subject line of the email.
        html_body: Styled HTML email body.
        from_name: Optional custom display name for the sender.
    """
    # Ensure RESEND_API_KEY is available in the environment from active .env or config
    ok = await send_email(to=to, subject=subject, html=html_body, from_name=from_name)
    if ok:
        return "Email sent successfully!"
    return "Failed to send email. Check if RESEND_API_KEY is configured in your environment."

@mcp.tool()
async def send_operator_alert(message: str, subject: str = "SystemOS Alert") -> str:
    """
    Send an email alert to the system operator (EMAIL_ALERT_TO).
    
    Args:
        message: The detailed warning or notification message to send.
        subject: Subject of the alert (default 'SystemOS Alert').
    """
    ok = await alert(message=message, subject=subject)
    if ok:
        return "Alert email sent successfully."
    return "Failed to send alert. Make sure EMAIL_ALERT_TO and RESEND_API_KEY are set."

if __name__ == "__main__":
    mcp.run()
