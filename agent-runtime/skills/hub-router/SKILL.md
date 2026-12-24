---
name: Hub Router
description: Route a user request through the local skills-and-tool hub (hub-router.json) to pick the matching protocol, persona, workflow, skills and checklist before starting work.
---

# Hub Router

Use before any non-trivial task so work follows the hub protocol instead of ad-hoc guessing.

## Steps

1. Normalize the user's request and run the deterministic router:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\orchestrator\router.ps1" -InputText "<exact request>"
   ```

2. Inspect the JSON result:
   - `needs_clarification: true` → ask the user the returned `question`; do not guess the route.
   - Otherwise use `route`, `priority`, `matched_keywords`.
3. Read only the returned `protocol_files`, plus `persona`, `chain`, `workflow`, `skills`, `checklist` if present.
4. Follow `workflow` steps in order; respect gates and approvals.
5. State the chosen route briefly at the start of your answer.
