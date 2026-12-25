# Agent Runtime

Runtime layer that turns the skills & tool hub into an executable orchestrator for OpenCode V2.

## Contents

| Path | Purpose |
|------|---------|
| `rules/` | Always-on rules injected via `opencode.jsonc` -> `instructions` (`agent-runtime/rules/*.md`): guardrails, task contract & clarification, change safety, code style, file creation, artifacts, testing, independent audit, learning/metrics, stack rules, personalization, untrusted input |
| `skills/` | `SKILL.md` skills advertised to OpenCode (`skills` config) |
| `workflows/` | Structured workflow specs (contract -> branch -> implement -> verify -> independent review -> sign-off -> handoff) used by commands/agents |
| `orchestrator/router.ps1` | Deterministic route resolver reading `mcp-registry/hub-router.json` |
| `orchestrator/fixtures/routes.json` | Router regression fixtures |
| `templates/` | File/plan/handoff/ADR/report templates with contract, verification evidence, rollback and metrics fields |
| `tools/hub-doctor.ps1` | Health check for hub + host wiring (rules, permissions, agents, commands, push safety, router fixtures) |
| `tools/audit-packet.py` | Build compact token-budgeted audit packets (tier T0/T1/T2, evidence exclusion, appendix split, verification digest, delta/state); token estimate = bytes/4; default max 2 audit rounds |
| `ledger/` | Run ledger (per-run JSON records, gitignored) |

## Guardrail hardening (2026-12-24)

- New always-on rules: `01-task-contract.md` (contract + ask when ambiguous), `02-change-safety.md` (read-only default, branch/small commits, DOAU protected dirs, no blind staging), `14-independent-audit.md` (fresh-context second audit, human sign-off + different model when available for high-risk), `15-learning-metrics.md` (regression test + rule/checklist line per escaped bug, metrics + seeded-bug recall).
- Updated: `00-guardrails.md`, `13-testing.md`, templates `plan.md`/`handoff.md`/`audit-report.md`, all 5 workflow YAMLs, 4 skill guides, checklist `evals/checklists/agent-workflow.md`, benchmark log, push script and gitignore.
- Host wiring: `opencode.jsonc` denies edit on DOAU protected dirs, asks before `git add .`/`git add -A`/`git branch -M main`; agents/commands updated to clarify first, run fresh-context review and record evidence.

## Host wiring

Global config: `C:/Users/Acer/.config/opencode/opencode.jsonc`

- `instructions`: `agent-runtime/rules/*.md`
- `skills`: `agent-runtime/skills`
- `agents` / `commands`: `C:/Users/Acer/.config/opencode/agents/`, `.../commands/`
- `mcp.servers`: Playwright enabled; key-based servers `disabled: true`

Global pointer: `C:/Users/Acer/.config/opencode/AGENTS.md`

## Commands

- `/hub-route <request>` - check contract gaps, route, list files
- `/hub-plan <task>` - contract-first routed plan
- `/hub-build <feature>` - feature-build workflow with branch/verify/independent review
- `/hub-review <scope>` - fresh-context read-only reviewer subagent using compact token-budgeted audit packet (tiers T0/T1/T2, max 2 rounds, delta R2); `/hub-review-deep <scope>` for explicit deep/incident/panel audits
- `/hub-audit <target>` - read-only data-audit workflow + human sign-off
- `/hub-handoff` - handoff summary with evidence + ledger entry + metrics
- `/hub-me` - print merged profile
- `/hub-remember <note>` - append decision/pattern to memory

## Health check

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\tools\hub-doctor.ps1"
```
