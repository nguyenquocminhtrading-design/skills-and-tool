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
  "branch": "feature/<slug>",
  "base_commit": "<sha>",
  "high_risk": "yes|no",
  "contract": {
    "goal": "...",
    "acceptance_criteria": ["..."],
    "in_scope": ["..."],
    "out_of_scope": ["..."],
    "files_allowed": ["..."],
    "files_forbidden": ["..."],
    "commands_allowed": ["..."],
    "data_classification": "public|internal|confidential|financial|PII",
    "open_questions": []
  },
  "checklists": [
    "evals/checklists/code-quality.md",
    "evals/checklists/agent-workflow.md"
  ],
  "steps": [
    { "id": "contract", "status": "done", "gate": "pass", "artifacts": [] },
    { "id": "human_signoff", "status": "done|not_applicable", "gate": "pass", "artifacts": [] }
  ],
  "review": {
    "context": "fresh subagent|new chat",
    "model": "<provider/model>",
    "different_model": "yes|no",
    "verdict": "APPROVED|NEEDS_REVISION",
    "inputs": ["diff", "base_commit", "contract", "acceptance_criteria", "raw_command_results"]
  },
  "human_signoff": {
    "required": "yes|no",
    "approved": "yes|no|pending",
    "by": "<user>",
    "date": "YYYY-MM-DD",
    "evidence": "<message/reference>"
  },
  "approvals": [],
  "metrics": {
    "escaped_bugs": 0,
    "rework": "no",
    "audit_misses": 0
  },
  "result": "done"
}
```

Created by `/hub-handoff` or the `hub-workflow` skill. Do not store secrets or PII.
