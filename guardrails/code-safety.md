# Code Safety Rules

## Execution Sandbox
- Always test scripts in dev/staging before production
- Use `--dry-run` flags when available (e.g., `rsync --dry-run`, `terraform plan`)
- Never pipe untrusted input directly to shell: `eval "$INPUT"` ❌
- Validate and sanitize ALL external inputs (API, URL params, file uploads)

## Dependency Safety
- Run `npm audit` / `pip-audit` after installing new packages
- Pin dependency versions in production (`package-lock.json`, `requirements.txt`)
- Review `node_modules` size with `du -sh node_modules` after major installs
- Prefer packages with >1k stars, active maintenance, and known publishers

## Shell Script Safety
- Use `set -euo pipefail` at top of bash scripts
- Quote all variables: `"$VAR"` not `$VAR`
- Use `mktemp` for temp files, not predictable paths
- Always handle `SIGINT`/`SIGTERM` gracefully in long-running scripts

## Code Review Checklist (Security)
```
[ ] No SQL string concatenation (use parameterized queries)
[ ] No eval() / Function() on user input
[ ] XSS: all user content is escaped before rendering
[ ] CSRF: state-changing routes require CSRF token or SameSite cookie
[ ] Rate limiting on public endpoints
[ ] Auth middleware on all protected routes
[ ] Error messages don't leak internal paths or stack traces
```

## AI-Generated Code Rules
- Always review AI-generated code before running, especially shell commands
- Never run a script from an AI without understanding what each line does
- Test AI-generated regex patterns with edge cases before using in prod
