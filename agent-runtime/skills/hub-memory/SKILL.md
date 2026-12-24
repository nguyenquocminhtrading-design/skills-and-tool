---
name: Hub Memory
description: Load and update project memory (context, decisions, bugs, learned patterns) so sessions resume with the right personal and project context.
---

# Hub Memory

Memory root: `C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-memory\`.

## Start of task

1. Read `global/user-preferences.md` (and `global/user-preferences.local.md` if present).
2. Resolve project: marker `.hub-project` in workspace, else `project-map.json` workspace match, else `-ProjectName` / `AGENT_PROJECT_NAME`.
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-memory\resolve-project.ps1" -WorkspacePath "<workspace>"
   ```
3. Load the resolved `context.md` (and `decisions.md` when making architectural choices).
4. If unresolved, ask the user — never guess from folder names.

## Update rules

- `context.md`: stack/convention/path changes.
- `decisions.md`: architectural decision in ADR format.
- `bugs.md`: non-obvious bug found and fixed.
- `learned-patterns.md`: reusable pattern (promote after repeated use, see `rules/30-personalization.md`).
