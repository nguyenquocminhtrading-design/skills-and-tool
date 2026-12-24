# Run Ledger

One JSON file per workflow run, named `<YYYY-MM-DD>-<slug>.json`:

```json
{
  "run_id": "2026-12-24-hub-orchestrator-setup",
  "date": "2026-12-24",
  "request": "<original user request>",
  "route": "feature_build_end_to_end",
  "workflow": "agent-runtime/workflows/feature-build.yaml",
  "persona": "agent-personas/fullstack-architect.md",
  "model": "<provider/model>",
  "steps": [
    { "id": "requirements", "status": "done", "gate": "pass", "artifacts": [] }
  ],
  "approvals": [],
  "result": "done"
}
```

Created by `/hub-handoff` or the `hub-workflow` skill. Do not store secrets or PII.
