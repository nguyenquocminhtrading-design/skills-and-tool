---
name: Hub Router
description: Route a user request through the local skills-and-tool hub (hub-router.json) to pick the matching protocol, persona, workflow, skills and checklist before starting work; ask the user when the request description is ambiguous.
---

# Hub Router

Use before any non-trivial task so work follows the hub protocol instead of ad-hoc guessing.

## Steps

1. Check the request for required contract inputs (`agent-runtime/rules/01-task-contract.md`): goal, testable acceptance criteria, scope/files allowed & forbidden, commands allowed, data classification. If any is missing/contradictory/ambiguous, ask the user specific questions **before** routing or editing - do not guess even if keywords match a route.
2. Normalize the user's request and run the deterministic router:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\orchestrator\router.ps1" -InputText "<exact request>"
   ```

3. Inspect the JSON result:
   - `needs_clarification: true` -> ask the user the returned `question`; do not guess the route.
   - Otherwise use `route`, `priority`, `matched_keywords`.
4. Read only the returned `protocol_files`, plus `persona`, `chain`, `workflow`, `skills`, `checklist` and `agent_checklist` (if present), `output_template` if present.
5. Follow `workflow` steps in order; respect contract/plan/branch/verify/independent-review gates and approvals.
6. State the chosen route + contract briefly at the start of your answer.
