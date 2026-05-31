# _tasks/ — Agent Task Detail Files

This directory contains the **full step-by-step implementation context** for each project.

Steps are referenced from `../TODO.md` using anchor links (e.g. `_tasks/healthOS.md#A-3`).

## How This Works

1. Claude Code opens `TODO.md` at the start of every session
2. Finds the first `[ ]` item
3. Follows the link to the relevant `_tasks/<project>.md` section for full context
4. Executes the step — all required code, file paths, and context is embedded in that section
5. Marks the step `[x]` in `TODO.md` when the "Done when:" condition passes

## Status Markers (used in TODO.md)

| Marker | Meaning |
|--------|---------|
| `[ ]` | Not started — ready to pick up |
| `[/]` | In progress — currently being worked on |
| `[x]` | Complete — done-when condition verified |
| `[!]` | Blocked — needs human input before continuing |

## Files in This Directory

| File | Project | Steps |
|------|---------|-------|
| `healthOS.md` | healthOS — Meal Prep, iOS App, AI Ear Coach | A-1 through C-2 |

## Adding New Projects

Create a new file `_tasks/<projectName>.md` and add its steps to `../TODO.md` under a new `## 🔵 <ProjectName>` section.
