---
name: Hub Workflow
description: Execute a structured workflow from agent-runtime/workflows (feature-build, bug-fix, design-review, data-audit, research-verify) step by step with gates and approvals.
---

# Hub Workflow

Workflows live in `C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\workflows\`.

## Steps

1. Load only the workflow selected by the router (`workflow` field).
2. For each step in order: perform it with the declared agent/skill, produce the declared outputs, and evaluate the gate before moving on.
3. If a gate fails: stop, fix or report, never skip silently.
4. If `approval: true`: show exactly what will happen and wait for the user's explicit confirmation.
5. Record the run in `agent-runtime/ledger/` (JSON) with route, steps, gates, artifacts, approvals.
6. End with the handoff format from `evals/templates/handoff.md`.
