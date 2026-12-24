# 12 — Artifacts & Output Rules (always on)

- **Diff-only for large files:** output only the changed block/diff; never reprint a whole large file.
- **Default doc format:** Markdown, UTF-8, Vietnamese explanation, English code/comments.
- **Named deliverables:**
  - Plans: `*_PLAN.md` in the workspace root or `agent-runtime/templates/plan.md` format.
  - Assessments: `*_ASSESSMENT.md` (read before answering a "plan/assess" request if present).
  - Handoffs: `evals/templates/handoff.md`.
  - Audit reports: `evals/templates/audit-report.md`.
  - ADRs: `agent-memory/projects/<project>/decisions.md` (template `agent-runtime/templates/adr.md`).
- **Every artifact states:** purpose, date, owner/agent, status, inputs/sources, and verification evidence.
- **Evidence over claims:** for PASS results, link the file/command/output; never mark PASS without evidence.
- **Versioning:** don't delete earlier assessments; append history. Don't overwrite source data; create new output files.
- **Cleanup:** remove temporary files you created; leave the workspace clean.
