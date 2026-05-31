# LOCAL_MODELS.md — Using Local LLMs with This Task System

This file is honest about what works and what doesn't when running a local model
(Ollama, LM Studio, etc.) against this task queue system instead of Claude Code.

---

## The Short Answer

| Capability | Claude Code / Antigravity | Local model (e.g. qwen2.5-coder, gemma3) |
|---|---|---|
| Reads `CLAUDE.md` automatically on session start | ✅ Yes — built into Claude Code's behaviour | ❌ No — must be told explicitly |
| Follows anchor links (`_tasks/healthOS.md#A-3`) | ✅ Yes | ⚠️ Depends on tool access |
| Handles 60-min steps (large context) | ✅ Yes — 200k context | ⚠️ Only if model context > 32k |
| Writes and marks files (`[x]`) reliably | ✅ Yes | ⚠️ Only with file write tools enabled |
| Plans new steps using PLANNING.md | ✅ Yes — reads and follows templates | ⚠️ Possible but needs explicit prompting |

---

## Why Local Models Don't Auto-Read CLAUDE.md

Claude Code is specifically designed to look for `CLAUDE.md` in the project root
at session start. This is a hardcoded Claude Code behaviour — not something
the file itself causes.

A local model running in Ollama, LM Studio, or a custom API wrapper has no such
convention. It only reads what you put in its context window at runtime.

---

## How to Use Local Models With This System

### Option A — Manual context injection (simplest)

At the start of any local model session, paste this prompt:

```
Read these files before doing anything:
1. /home/szmyt/server-services/CLAUDE.md
2. /home/szmyt/server-services/TODO.md
3. The first linked _tasks file for the first [ ] item you find

Then follow the queue rules: mark [/] before starting, [x] when done-when passes.
```

This works with any model that has file-reading tools configured.

### Option B — Wrapper script (recommended for repeated use)

Create a shell script that pre-loads the context:

```bash
#!/bin/bash
# File: /home/szmyt/server-services/bin/start_coding_session.sh
# Usage: ./bin/start_coding_session.sh
# Prints the context block to copy-paste into any local model chat

echo "=== AGENT CONTEXT — READ BEFORE ANYTHING ELSE ==="
echo ""
cat /home/szmyt/server-services/CLAUDE.md
echo ""
echo "=== ACTIVE TASK QUEUE ==="
cat /home/szmyt/server-services/TODO.md
echo ""
# Find first [ ] item and extract the linked step file + anchor
FIRST_STEP=$(grep -m1 '\[ \]' /home/szmyt/server-services/TODO.md | grep -o '_tasks/[^)]*')
if [ -n "$FIRST_STEP" ]; then
    FILE=$(echo "$FIRST_STEP" | cut -d'#' -f1)
    ANCHOR=$(echo "$FIRST_STEP" | cut -d'#' -f2)
    echo "=== NEXT STEP DETAIL (${FIRST_STEP}) ==="
    # Print just the relevant section (between this anchor and the next ##)
    awk "/^## ${ANCHOR^^}/{found=1} found; /^## [A-Z]/{if(found && !/^## ${ANCHOR^^}/)exit}" \
        /home/szmyt/server-services/"$FILE" 2>/dev/null \
        || cat /home/szmyt/server-services/"$FILE"
fi
```

### Option C — System prompt embedding (for always-on local setups)

If you run a local model as a persistent service (e.g. via AnythingLLM or Open WebUI),
inject the contents of `CLAUDE.md` and `TODO.md` as a system prompt that updates daily.

---

## Step Sizing for Local Models

Local models have smaller context windows. Adjust step sizes accordingly:

| Model context window | Max recommended step size | Suggested approach |
|---|---|---|
| 4k–8k tokens (small) | Schema-only or single function | Split all 30-min steps into two 15-min steps |
| 16k–32k tokens (medium) | Single service file | Standard step sizing works |
| 32k+ tokens (large, e.g. qwen2.5-coder:32b) | Full standard steps | Same as Claude Code |
| 128k+ (e.g. gemma3:27b, Llama 3.3:70b) | Any step in this system | Full compatibility |

The `healthOS` steps in `_tasks/healthOS.md` were written for 128k+ context.
For smaller models, break each step's "What to build" section into sub-steps.

---

## What the Local Ollama Setup (100.76.139.41) Can Handle

The Mac's Ollama instance runs:
- `gemma3:12b` — ~32k effective context. Can handle schema + single service steps
- `qwen2.5-coder:32b` — ~64k context. Can handle most steps cleanly
- `gemma4:26b` — ~128k context. Full compatibility with all steps

For coding sessions using the local Ollama, use `qwen2.5-coder:32b` where available.
For planning/authoring new steps, use `gemma4:26b` — it follows structured templates better.

---

## The Honest Trade-off

| Use case | Best tool |
|---|---|
| Executing steps (writing production code) | Claude Code (Sonnet/Opus) |
| Planning new steps, authoring task files | Antigravity or Claude Code |
| Quick schema or single-function steps | Local qwen2.5-coder:32b |
| Brainstorming / exploration | Local gemma4:26b |
| Steps requiring large file reads (e.g. app.py = 2275 lines) | Claude Code only |

The file system works with any model. The *reliability* of execution scales with model capability and context window size.
