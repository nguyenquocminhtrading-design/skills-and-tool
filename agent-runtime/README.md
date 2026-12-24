# Agent Runtime

Runtime layer that turns the skills & tool hub into an executable orchestrator for OpenCode V2.

## Contents

| Path | Purpose |
|------|---------|
| `rules/` | Always-on rules injected via `opencode.jsonc` → `instructions` (guardrails, code style, file creation, artifacts, personalization) |
| `skills/` | `SKILL.md` skills advertised to OpenCode (`skills` config) |
| `workflows/` | Structured workflow specs used by commands/agents |
| `orchestrator/router.ps1` | Deterministic route resolver reading `mcp-registry/hub-router.json` |
| `orchestrator/fixtures/routes.json` | Router regression fixtures |
| `templates/` | File/plan/handoff/ADR/report templates |
| `tools/hub-doctor.ps1` | Health check for hub + host wiring |
| `ledger/` | Run ledger (per-run JSON records) |

## Host wiring

Global config: `C:/Users/Acer/.config/opencode/opencode.jsonc`

- `instructions`: `agent-runtime/rules/*.md`
- `skills`: `agent-runtime/skills`
- `agents` / `commands`: `C:/Users/Acer/.config/opencode/agents/`, `.../commands/`
- `mcp.servers`: Playwright enabled; key-based servers `disabled: true`

Global pointer: `C:/Users/Acer/.config/opencode/AGENTS.md`

## Commands

- `/hub-route <request>` — resolve route + files
- `/hub-plan <task>` — routed plan
- `/hub-build <feature>` — feature-build workflow
- `/hub-review <scope>` — read-only reviewer subagent
- `/hub-audit <target>` — data-audit workflow
- `/hub-handoff` — produce handoff summary + ledger entry
- `/hub-me` — print merged profile
- `/hub-remember <note>` — append decision/pattern to memory

## Health check

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Acer\Desktop\My carrer\skills-and-tool\agent-runtime\tools\hub-doctor.ps1"
```
