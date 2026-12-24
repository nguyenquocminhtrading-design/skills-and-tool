# 30 — Personalization Precedence (always on)

When instructions conflict, resolve in this order (highest wins):

1. Host/platform policy and current user instruction
2. Guardrails (`guardrails/hard-stops.md`, `confirmation-required.md`, `data-safety.md`)
3. Global user profile (`agent-memory/global/user-preferences.md` + `.local.md`)
4. Project profile (`agent-memory/projects/<project>/context.md`)
5. Task/session instruction or command arguments
6. Learned patterns (`agent-memory/global/learned-patterns.md`)
7. Domain skill / persona / checklist

## Rules
- Never reinterpret a hard stop as a suggestion.
- If the selected route is ambiguous, ask the user; do not guess.
- Machine-specific paths/values live in `user-preferences.local.md` (gitignored), not the portable profile.
- No secrets or PII in any memory file.
- Update memory when: stack/convention changes (context), architectural decision (decisions ADR), non-obvious bug (bugs), reusable pattern repeated >= 2-3 times (learned-patterns).
- Promote a learned pattern to global only when valid across >= 2 projects; review stale entries periodically.
- If a referenced file is missing, report it; do not fabricate a fallback.
