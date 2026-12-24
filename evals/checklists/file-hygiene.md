# File & Artifact Hygiene Checklist

> Run before creating, moving or delivering files.
> Each PASS must reference evidence (path, command output or written reason).

## Location & naming
- [ ] Edited an existing file where one already owns the responsibility (no duplicates).
- [ ] New files placed in the correct directory (`src/`, `scripts/`, `tests/`, `output/`, `reports/`, `tmp/`).
- [ ] File names are kebab-case; components PascalCase; extension matches content language.
- [ ] No files created outside the workspace without explicit permission.

## Encoding & format
- [ ] UTF-8 (no BOM), LF line endings, final newline.
- [ ] Markdown docs start with H1 title + date (YYYY-MM-DD) + purpose + status.
- [ ] Templates used where available (`agent-runtime/templates/`).

## Safety & cleanliness
- [ ] No `.env`, `*.pem`, `*.key`, secrets or PII created/committed.
- [ ] Source data not overwritten; derived outputs go to `output/` or `reports/`.
- [ ] Temporary files created by the agent are removed before finishing.
- [ ] Created/modified/deleted paths listed in the handoff.

## Evidence
- [ ] Each PASS item has an evidence path or command result recorded.
- [ ] Any FAIL item has a finding ID and owner.
