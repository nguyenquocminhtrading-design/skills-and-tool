"""Structural validator for agent-runtime/workflows/*.yaml.

Run from evals/run-evals.ps1 or directly: python evals/validate_workflows.py
Fails (exit 1) with clear messages when a workflow is malformed or misses a required gate.
"""

import glob
import os
import sys

import yaml

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORKFLOW_DIR = os.path.join(ROOT, "agent-runtime", "workflows")

REQUIRED_CONTRACT_OUTPUTS = {
    "contract",
    "acceptance_criteria",
    "in_scope",
    "out_of_scope",
    "files_allowed",
    "files_forbidden",
    "commands_allowed",
    "data_classification",
    "high_risk",
    "open_questions",
}

EXPECTED_CHECKLISTS = {
    "feature-build": "evals/checklists/code-quality.md",
    "bug-fix": "evals/checklists/code-quality.md",
    "design-review": "evals/checklists/ui-design.md",
    "data-audit": "evals/checklists/financial-audit.md",
    "research-verify": None,
}

CODE_WORKFLOWS = {"feature-build", "bug-fix", "design-review"}
ALL_WORKFLOWS = {
    "feature-build",
    "bug-fix",
    "design-review",
    "data-audit",
    "research-verify",
}

EXPECTED_CONTRACT_STEP = {
    "feature-build": "contract",
    "bug-fix": "contract",
    "design-review": "contract",
    "data-audit": "scope_and_materiality",
    "research-verify": "clarify",
}


def fail(errors, message):
    errors.append(message)


def validate_file(path, errors):
    name = os.path.basename(path)
    try:
        with open(path, "r", encoding="utf-8") as fh:
            wf = yaml.safe_load(fh)
    except Exception as exc:  # noqa: BLE001 - surface parse error with file name
        fail(errors, f"{name}: YAML parse error: {exc}")
        return
    if not isinstance(wf, dict):
        fail(errors, f"{name}: top-level must be a mapping")
        return
    wf_id = wf.get("id")
    if not wf_id:
        fail(errors, f"{name}: missing id")
        return
    steps = wf.get("steps")
    if not isinstance(steps, list) or not steps:
        fail(errors, f"{wf_id}: steps must be a non-empty list")
        return
    for idx, step in enumerate(steps):
        if not isinstance(step, dict) or not step.get("id"):
            fail(errors, f"{wf_id}: step #{idx} is not a mapping with id")
            return
    # Dataflow: each input must be external or produced by an earlier step
    external_inputs = {
        "user_request",
        "design_brief_or_screenshot",
        "audit_request",
        "bug_report",
        "request",
        "source_files",
    }
    produced = set()
    for step in steps:
        step_id = step.get("id")
        step_inputs = set(step.get("inputs") or [])
        missing = sorted(
            i for i in step_inputs if i not in produced and i not in external_inputs
        )
        if missing:
            fail(
                errors,
                f"{wf_id}: step {step_id!r} inputs not produced by earlier steps: {', '.join(missing)}",
            )
        produced.update(step.get("outputs") or [])
    by_id = {s["id"]: s for s in steps}
    ids_order = [s.get("id") for s in steps]

    # Contract step: must be first and emit the full contract + require no open questions
    first = steps[0]
    expected_first_id = EXPECTED_CONTRACT_STEP.get(wf_id)
    if expected_first_id and first.get("id") != expected_first_id:
        fail(
            errors,
            f"{wf_id}: first step must be {expected_first_id!r} (got {first.get('id')!r})",
        )
    outputs = set(first.get("outputs") or [])
    missing_outputs = sorted(REQUIRED_CONTRACT_OUTPUTS - outputs)
    if missing_outputs:
        fail(
            errors,
            f"{wf_id}: contract step '{first.get('id')}' missing outputs: {', '.join(missing_outputs)}",
        )
    gate = str(first.get("gate", ""))
    if "no_open_questions" not in gate:
        fail(
            errors,
            f"{wf_id}: contract gate must require no_open_questions (got '{gate}')",
        )
    if first.get("approval") is not True:
        fail(errors, f"{wf_id}: contract step must have approval: true")

    # Checklists: domain checklist + agent-workflow checklist
    expected_domain = EXPECTED_CHECKLISTS.get(wf_id, "UNKNOWN")
    if expected_domain != "UNKNOWN":
        if wf.get("checklist") != expected_domain:
            fail(
                errors,
                f"{wf_id}: checklist must be {expected_domain!r} (got {wf.get('checklist')!r})",
            )
    if wf.get("agent_checklist") != "evals/checklists/agent-workflow.md":
        fail(
            errors,
            f"{wf_id}: agent_checklist must be evals/checklists/agent-workflow.md",
        )
    for field in ("checklist", "agent_checklist"):
        ref = wf.get(field)
        if isinstance(ref, str) and not os.path.exists(os.path.join(ROOT, ref)):
            fail(errors, f"{wf_id}: {field} file does not exist: {ref}")

    # Independent review gate is mandatory for all workflows: hub-reviewer agent, ordered before sign-off/handoff
    review_steps = [
        (i, s)
        for i, s in enumerate(steps)
        if "independent_review_approved" in str(s.get("gate", ""))
    ]
    if not review_steps:
        fail(errors, f"{wf_id}: missing step with gate independent_review_approved")
    else:
        review_idx, review_step = review_steps[0]
        if "hub-reviewer" not in str(review_step.get("agent", "")):
            fail(
                errors,
                f"{wf_id}: independent review step must use agent hub-reviewer (got {review_step.get('agent')!r})",
            )

    # Human sign-off step: high-risk conditional for code/research, mandatory for finance
    signoff = by_id.get("human_signoff")
    if signoff is None:
        fail(errors, f"{wf_id}: missing human_signoff step")
    else:
        if signoff.get("approval") is not True:
            fail(errors, f"{wf_id}: human_signoff must have approval: true")
        signoff_gate = str(signoff.get("gate", ""))
        if wf_id == "data-audit":
            if signoff_gate != "human_signoff_recorded":
                fail(
                    errors,
                    f"{wf_id}: human_signoff gate must be human_signoff_recorded",
                )
        else:
            if signoff_gate != "human_signoff_recorded_if_high_risk":
                fail(
                    errors,
                    f"{wf_id}: human_signoff gate must be human_signoff_recorded_if_high_risk",
                )
            if signoff.get("when") != "high_risk":
                fail(
                    errors,
                    f"{wf_id}: human_signoff must be conditional with when: high_risk",
                )

    # Ordering: review before human_signoff before final handoff
    if "human_signoff" in ids_order and "handoff" in ids_order:
        if ids_order[-1] != "handoff":
            fail(
                errors,
                f"{wf_id}: handoff must be the last step (got {ids_order[-1]!r})",
            )
        signoff_idx = ids_order.index("human_signoff")
        handoff_idx = ids_order.index("handoff")
        if review_steps and not (review_steps[0][0] < signoff_idx < handoff_idx):
            fail(
                errors,
                f"{wf_id}: step order must be independent review < human_signoff < handoff",
            )
    else:
        fail(errors, f"{wf_id}: missing human_signoff or handoff step in ordering")

    # Code workflows require task branch step and verification gate
    if wf_id in CODE_WORKFLOWS:
        if "prepare_branch" not in by_id:
            fail(errors, f"{wf_id}: missing prepare_branch step")
        if not any(
            (
                "test" in str(s.get("gate", "")).lower()
                and "pass" in str(s.get("gate", "")).lower()
            )
            for s in steps
        ):
            fail(errors, f"{wf_id}: missing test-pass gate")
        if wf_id == "design-review":
            if "contract_confirmed" not in gate or "no_open_questions" not in gate:
                fail(
                    errors,
                    f"{wf_id}: contract gate must include contract_confirmed and no_open_questions",
                )
            if not any("accessibility" in str(s.get("gate", "")) for s in steps):
                fail(errors, f"{wf_id}: missing accessibility/design gate")

    # Data audit keeps protected data read-only
    if wf_id == "data-audit":
        if not any("protected_dirs_read_only" in str(s.get("gate", "")) for s in steps):
            fail(errors, f"{wf_id}: missing protected_dirs_read_only gate")
        if (
            not str(gate).startswith("materiality_defined")
            or "no_open_questions" not in gate
        ):
            fail(
                errors,
                f"{wf_id}: scope gate must require materiality + data protection + no_open_questions",
            )

    # Ensure every workflow id is known
    if wf_id not in ALL_WORKFLOWS:
        fail(
            errors,
            f"{name}: unexpected workflow id {wf_id!r} (update validator expectations)",
        )


def main():
    errors = []
    files = sorted(glob.glob(os.path.join(WORKFLOW_DIR, "*.yaml")))
    if len(files) != len(ALL_WORKFLOWS):
        errors.append(
            f"expected {len(ALL_WORKFLOWS)} workflow files, found {len(files)}"
        )
    found_ids = set()
    for path in files:
        validate_file(path, errors)
        try:
            with open(path, "r", encoding="utf-8") as fh:
                data = yaml.safe_load(fh) or {}
            if isinstance(data, dict) and data.get("id"):
                found_ids.add(data["id"])
        except Exception:  # noqa: BLE001 - already reported by validate_file
            pass
    missing = sorted(ALL_WORKFLOWS - found_ids)
    if missing:
        errors.append(f"missing workflow ids: {', '.join(missing)}")
    if errors:
        for err in errors:
            print(f"[FAIL] {err}")
        print(f"Workflow validation failed: {len(errors)} error(s)")
        return 1
    print(f"[PASS] Workflow structural validation OK ({len(files)} files)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
