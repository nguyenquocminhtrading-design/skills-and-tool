---
name: Hub Personalization
description: Merge user, project and task preferences using the hub precedence rules and keep the profile portable and privacy-safe.
---

# Hub Personalization

Precedence (highest wins): guardrails → user profile → project profile → task/session instruction → learned patterns.

## Rules

- Portable profile: `agent-memory/global/user-preferences.md`.
- Machine-specific paths/secrets-adjacent values: `agent-memory/global/user-preferences.local.md` (gitignored, never share).
- Project overrides: `agent-memory/projects/<project>/context.md`.
- Follow language rule: explain in Vietnamese, code/comments in English; output diff-only for large files.
- Ask before large decisions; hard stops always require explicit user confirmation.
- Do not write secrets or PII into any memory file.
