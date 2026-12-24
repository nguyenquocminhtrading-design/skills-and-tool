# 10 — Code Style Baseline (always on)

Applies to every language unless a project file overrides it.

## Design
- Reuse existing code first. New dependency only after Ponytail 5-step: YAGNI -> Reuse -> Stdlib/Native -> Existing dep -> New dep (and ask the user).
- Make the smallest change that solves the task; do not refactor unrelated code.
- No dead code, no speculative abstraction, no commented-out code left behind.
- One responsibility per function/module; keep functions small and readable.

## Correctness & errors
- Validate input at boundaries (null, empty, wrong type, out-of-range, duplicate).
- Handle errors explicitly; do not swallow exceptions or use broad catch with silent fallback.
- Error messages must be clear and must not leak secrets, internal paths or stack traces to end users.
- Async work is awaited; avoid floating promises.

## Types & naming
- Use strict typing where the language supports it (no `any` in TypeScript; prefer `unknown` then narrow).
- Names explain intent: `camelCase` variables/functions, `PascalCase` types/components, `UPPER_SNAKE` constants.
- Public functions/components have a short docstring/JSDoc only where the contract is not obvious.

## Security
- No hardcoded secrets; use env vars.
- Use parameterized queries for SQL.
- Escape/encode untrusted output; never `eval` user input.

## Output discipline
- For large files, show only the diff/changed block; never reprint the whole file.
- Code and comments in English; explanation to the user in Vietnamese.
