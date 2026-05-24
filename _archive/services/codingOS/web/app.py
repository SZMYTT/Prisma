import asyncio
import logging
import os
import pty
import subprocess
import sys
from pathlib import Path

import httpx
from dotenv import load_dotenv
from fastapi import Depends, FastAPI, Request, WebSocket, WebSocketDisconnect
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

load_dotenv(Path(__file__).parent.parent / ".env")

sys.path.insert(0, str(Path(__file__).parent.parent.parent))

from systemOS.mcp.auth import login_required, setup_auth
from systemOS.services.queue import (
    add_task,
    approve_task,
    get_full_queue,
    get_task,
)

import db as codingdb

logger = logging.getLogger("codingOS.app")

app = FastAPI(title="CodingOS")

OLLAMA_URL = os.getenv("OLLAMA_URL", "http://100.76.139.41:11434")
MAC_SSH_HOST = os.getenv("MAC_SSH_HOST", "macbook-pro")
MAC_SSH_USER = os.getenv("MAC_SSH_USER", "")
SESSION_ID = "default"

setup_auth(app, users_from_env=True)

BASE_DIR = Path(__file__).parent
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")
templates = Jinja2Templates(directory=BASE_DIR / "templates")


@app.on_event("startup")
async def startup():
    try:
        codingdb.init_schema()
    except Exception as e:
        logger.warning("[STARTUP] DB schema init failed (first run?): %s", e)


# ── Pages ──────────────────────────────────────────────────────

@app.get("/", response_class=HTMLResponse)
async def index(request: Request, user: dict = Depends(login_required)):
    return templates.TemplateResponse("index.html", {"request": request, "user": user})


# ── Chat history ───────────────────────────────────────────────

@app.get("/api/chat/history")
async def get_history(_: dict = Depends(login_required)):
    messages = await codingdb.load_history(SESSION_ID)
    return {"messages": messages}


@app.delete("/api/chat/history")
async def delete_history(_: dict = Depends(login_required)):
    await codingdb.clear_history(SESSION_ID)
    return {"ok": True}


# ── Task queue ─────────────────────────────────────────────────

@app.get("/api/queue")
async def get_queue(_: dict = Depends(login_required)):
    tasks = await get_full_queue()
    return {"tasks": tasks}


@app.get("/api/tasks/{task_id}")
async def get_task_detail(task_id: str, _: dict = Depends(login_required)):
    task = await get_task(task_id)
    if not task:
        return JSONResponse({"error": "not found"}, status_code=404)
    return task


# ── System status ──────────────────────────────────────────────

@app.get("/api/system/status")
async def system_status():
    llm_online = False
    try:
        async with httpx.AsyncClient(timeout=2.0) as client:
            resp = await client.get(f"{OLLAMA_URL}/api/tags")
            llm_online = resp.status_code == 200
    except Exception:
        pass

    orchestrator_online = False
    try:
        proc = await asyncio.create_subprocess_shell(
            "ps aux | grep 'systemOS.services.orchestrator' | grep -v grep",
            stdout=asyncio.subprocess.PIPE,
        )
        stdout, _ = await proc.communicate()
        orchestrator_online = bool(stdout.strip())
    except Exception:
        pass

    return {
        "llm": {"online": llm_online, "url": OLLAMA_URL},
        "orchestrator": {"online": orchestrator_online},
    }


import subprocess

@app.post("/api/system/orchestrator/start")
async def start_orchestrator():
    try:
        venv_python = "/home/szmyt/server-services/.venv/bin/python"
        cwd = "/home/szmyt/server-services"
        log_file = open(f"{cwd}/orchestrator.log", "a")
        subprocess.Popen(
            [venv_python, "-m", "systemOS.services.orchestrator"],
            cwd=cwd,
            stdout=log_file,
            stderr=subprocess.STDOUT,
            start_new_session=True,
        )
        return {"status": "started"}
    except Exception as e:
        return {"status": "error", "detail": str(e)}


# ── Mac page ──────────────────────────────────────────────────

@app.get("/mac", response_class=HTMLResponse)
async def mac_page(request: Request, _: dict = Depends(login_required)):
    return templates.TemplateResponse("mac.html", {
        "request": request,
        "mac_host": f"{MAC_SSH_USER}@{MAC_SSH_HOST}" if MAC_SSH_USER else MAC_SSH_HOST,
    })


# ── Ollama proxy endpoints ─────────────────────────────────────

@app.get("/api/ollama/models")
async def ollama_models():
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.get(f"{OLLAMA_URL}/api/tags")
            return resp.json()
    except Exception as e:
        return {"error": str(e), "models": []}


@app.get("/api/ollama/ps")
async def ollama_ps():
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.get(f"{OLLAMA_URL}/api/ps")
            return resp.json()
    except Exception as e:
        return {"error": str(e), "models": []}


@app.post("/api/ollama/load")
async def ollama_load(body: dict):
    model = body.get("model", "")
    if not model:
        return JSONResponse({"error": "No model specified"}, status_code=400)
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            await client.post(f"{OLLAMA_URL}/api/generate", json={
                "model": model,
                "prompt": "",
                "keep_alive": "30m",
            })
        return {"ok": True, "model": model}
    except Exception as e:
        return {"error": str(e)}


@app.post("/api/ollama/unload")
async def ollama_unload(body: dict):
    model = body.get("model", "")
    if not model:
        return JSONResponse({"error": "No model specified"}, status_code=400)
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            await client.post(f"{OLLAMA_URL}/api/generate", json={
                "model": model,
                "prompt": "",
                "keep_alive": 0,
            })
        return {"ok": True, "model": model}
    except Exception as e:
        return {"error": str(e)}


# ── SSH terminal WebSocket ─────────────────────────────────────

@app.websocket("/ws/mac-terminal")
async def mac_terminal(websocket: WebSocket):
    await websocket.accept()

    target = f"{MAC_SSH_USER}@{MAC_SSH_HOST}" if MAC_SSH_USER else MAC_SSH_HOST
    master_fd, slave_fd = pty.openpty()

    proc = subprocess.Popen(
        ["ssh", "-t", "-o", "StrictHostKeyChecking=no", "-o", "ConnectTimeout=10", target],
        stdin=slave_fd, stdout=slave_fd, stderr=slave_fd,
        close_fds=True,
        preexec_fn=os.setsid,
    )
    os.close(slave_fd)

    loop = asyncio.get_event_loop()

    async def read_from_ssh():
        while True:
            try:
                data = await loop.run_in_executor(None, lambda: os.read(master_fd, 4096))
                if not data:
                    break
                await websocket.send_json({"type": "output", "data": data.decode(errors="replace")})
            except OSError:
                break
        await websocket.send_json({"type": "closed", "data": ""})

    reader = asyncio.create_task(read_from_ssh())

    try:
        while True:
            msg = await websocket.receive_json()
            if msg.get("type") == "input":
                os.write(master_fd, msg["data"].encode())
            elif msg.get("type") == "resize":
                import fcntl, termios, struct
                cols, rows = msg.get("cols", 80), msg.get("rows", 24)
                winsize = struct.pack("HHHH", rows, cols, 0, 0)
                fcntl.ioctl(master_fd, termios.TIOCSWINSZ, winsize)
    except (WebSocketDisconnect, Exception):
        pass
    finally:
        reader.cancel()
        try:
            os.close(master_fd)
        except OSError:
            pass
        proc.terminate()


# ── WebSocket chat ─────────────────────────────────────────────

_ARCHITECT_KEYWORDS = {"build", "create", "make", "scaffold", "add", "implement", "write", "generate"}


@app.websocket("/ws/chat")
async def chat_endpoint(websocket: WebSocket):
    await websocket.accept()

    # Replay history to the reconnecting client
    try:
        history = await codingdb.load_history(SESSION_ID)
        for msg in history:
            await websocket.send_json({
                "type": "history",
                "role": msg["role"],
                "content": msg["content"],
                "task_id": msg.get("task_id"),
            })
    except Exception as e:
        logger.warning("[WS] History load failed: %s", e)

    # Greeting only if history is empty
    if not history:
        greeting = "SystemOS Intelligence online. What are we building today?"
        await websocket.send_json({"type": "message", "role": "assistant", "content": greeting})
        await codingdb.save_message(SESSION_ID, "assistant", greeting)

    try:
        while True:
            data = await websocket.receive_json()
            user_msg = data.get("content", "").strip()
            if not user_msg:
                continue

            await codingdb.save_message(SESSION_ID, "user", user_msg)

            words = set(user_msg.lower().split())
            if words & _ARCHITECT_KEYWORDS:
                # Route to Architect agent
                task_id = await add_task(
                    workspace="codingOS",
                    user="daniel",
                    task_type="architect",
                    risk_level="internal",
                    module="codingOS",
                    input=user_msg,
                    trigger_type="web_chat",
                )
                await approve_task(task_id, approved_by="daniel")

                reply = (
                    f"Routing to **Architect Agent** — decomposing into sub-tasks. "
                    f"Task `{task_id[:8]}` is in the queue →"
                )
                await websocket.send_json({
                    "type": "message",
                    "role": "assistant",
                    "content": reply,
                    "task_id": task_id,
                })
                await codingdb.save_message(SESSION_ID, "assistant", reply, task_id=task_id)

            else:
                reply = (
                    "I route project requests to the Architect agent. "
                    "Try: *'Build a stock alert system'* or *'Create a bakery MRP'*."
                )
                await websocket.send_json({"type": "message", "role": "assistant", "content": reply})
                await codingdb.save_message(SESSION_ID, "assistant", reply)

    except WebSocketDisconnect:
        pass
    except Exception as e:
        logger.error("[WS] error: %s", e)
        try:
            await websocket.send_json({"type": "error", "content": str(e)})
        except Exception:
            pass
