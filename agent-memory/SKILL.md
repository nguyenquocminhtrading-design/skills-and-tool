# Agent Memory — SKILL.md
---
name: agent-memory
description: Templates and structure for maintaining project context, decision logs, and learned patterns across agent sessions. Load project context at the start of every session on a project.
---

## Why Agent Memory Matters
LLMs have no persistent memory across sessions. Without explicit context files, every session starts from zero — the agent re-learns your stack, conventions, and decisions repeatedly, wasting tokens and making errors.

## Memory Types

| Type | Location | Load When |
|------|----------|-----------|
| Project context | `projects/<name>/context.md` | Starting any work on that project |
| Decision log | `projects/<name>/decisions.md` | Before making architectural decisions |
| Bug log | `projects/<name>/bugs.md` | Debugging known issues |
| User preferences | `global/user-preferences.md` | Every session (auto-load) |
| Learned patterns | `global/learned-patterns.md` | When implementing recurring patterns |

## Session Start Protocol
```
1. Load global/user-preferences.md (+ user-preferences.local.md if present)
2. Resolve project: .hub-project marker -> workspace match in project-map.json -> AGENT_PROJECT_NAME
3. Load the resolved context.md
4. Load the resolved decisions.md only when making architectural decisions
5. Proceed with task
6. Update context.md if anything important changed
```
Precedence: guardrails > user profile > project profile > task instruction > learned patterns (see `agent-runtime/rules/30-personalization.md`). Machine-specific values belong in `user-preferences.local.md` (gitignored).

Project resolution is explicit:
- Pass `-ProjectName`.
- Pass `-WorkspacePath` when project-map.json contains an exact workspace match.
- Otherwise set `AGENT_PROJECT_NAME`.
- If no project can be resolved, stop and ask the user. Never guess from folder names.

## Creating a New Project Memory
```
cp -r projects/_TEMPLATE/ projects/<your-project-name>/
# Then edit context.md with your project details
```

## Update Rules
- Update `context.md` when: stack changes, new conventions established, important paths added
- Update `decisions.md` when: any architectural decision is made (ADR format)
- Update `bugs.md` when: a non-obvious bug is found and fixed
- Update `learned-patterns.md` when: a reusable pattern is discovered
