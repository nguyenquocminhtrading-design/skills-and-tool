---
name: Hub Workflow
description: Execute a structured workflow from agent-runtime/workflows (feature-build, bug-fix, design-review, data-audit, research-verify) step by step with contract gates, branch discipline, verified evidence, independent audit and approvals.
---

# Hub Workflow

Workflows live in `C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\workflows\`.

## Steps

1. Read `agent-runtime/rules/01-task-contract.md` and `02-change-safety.md` first. If the request lacks goal, testable acceptance criteria, file scope, allowed commands or data classification - or is ambiguous - ask the user before choosing/executing a workflow.
2. Load only the workflow selected by the router (`workflow` field). Load BOTH `checklist` (domain checklist) and `agent_checklist` (`evals/checklists/agent-workflow.md`) when present; do not drop the domain checklist.
3. For each step in order: perform it with the declared agent/skill, produce the declared outputs (including full contract fields + `high_risk`), and evaluate the gate before moving on. A contract/plan gate with open questions must stop and ask.
4. Create/confirm a task branch (`feature/...` or `fix/...`), keep commits small and reversible; never stage with blind `git add .`/`git add -A`.
5. Verify by execution: run tests, lint/typecheck/build and the app/pipeline when applicable; record exact commands + actual outputs + `file:line` evidence. Do not accept "looks fine".
6. If a gate fails: stop, fix or report, never skip silently. Never hide a failed gate.
7. If `approval: true`: show exactly what will happen and wait for the user's explicit confirmation.
8. Review runs in a fresh context (new chat or fresh read-only subagent) with only diff, base commit, contract, acceptance criteria and raw command results - never prior audit conclusions; steps marked `when: high_risk` run only when `high_risk: yes` (record skipped steps as "not applicable" in the ledger); high-risk requires human sign-off + different model when available (`14-independent-audit.md`).
9. Record the run in `agent-runtime/ledger/` (JSON) with route, workflow, branch, base commit, contract, high_risk, checklists loaded, steps, gates, commands/evidence, review context/model, human_signoff, approvals, metrics, result.
10. End with the handoff format from `agent-runtime/templates/handoff.md` (branch/commits, verification evidence, independent review, high-risk + human sign-off, rollback, metrics, memory updates).
