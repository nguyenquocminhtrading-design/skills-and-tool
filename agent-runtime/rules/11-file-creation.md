# 11 — File Creation Rules (always on)

Use with the `hub-file-rules` skill.

## Before creating a file
1. Check whether an existing file already owns this responsibility — edit it instead of duplicating.
2. Create a new file only when there is no suitable existing file (YAGNI).
3. Never overwrite source data; derived outputs go to `output/` or `reports/`, temp files to `tmp/`.
4. Do not create files outside the workspace without explicit user permission.
5. No scratch files in the repository root; clean up your own temporary files before finishing.

## Where files go
| Content | Location |
|---------|----------|
| Application source | `src/` or the project's existing source tree |
| Scripts / tools | `scripts/` |
| Tests | next to source or `tests/` per project convention |
| Deliverables / charts / exports | `output/` |
| Reports / audits / handoffs | `reports/` |
| Temporary files | `tmp/` (or OS temp) |
| Docs / plans / assessments | workspace root `*_PLAN.md`, `*_ASSESSMENT.md`, or `docs/` |

## Naming & encoding
- File names: kebab-case with the correct extension (`audit-report.md`, `build-all-charts.py`).
- Components: PascalCase (`AccountSettings.tsx`); hooks: `use-*.ts`.
- Encoding: UTF-8 (no BOM), LF line endings, final newline (see `agent-runtime/templates/editorconfig.template`).
- Docs start with: H1 title, date `YYYY-MM-DD`, purpose, status. Use templates in `agent-runtime/templates/`.

## Safety
- Never create/commit `.env`, `*.pem`, `*.key` or any file containing secrets/PII.
- Keep generated artifacts separate from hand-written source.
- Report created/modified/deleted paths at the end of the task.
