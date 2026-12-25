#!/usr/bin/env python3
"""Build compact, token-budgeted audit packets for hub-reviewer.

Usage:
  python audit-packet.py build --repo <path> --base <ref> --head <ref>
      --tier T0|T1|T2 --out <dir> [--task <slug>] [--contract <file>]
      [--verification <file> ...] [--findings-input <file>]
      [--delta-from <ref>] [--state <json>] [--exclude <glob> ...]

Design:
- Emits only prompt files with a hard byte budget: contract.md, reviewer-prompt.md,
  diff.patch, diff-index.md, verification.digest.md, evidence-index.md,
  previous-findings.md (delta only), manifest.json.
- Evidence files (handoff/audit reports, ledgers, benchmark logs, plan files, raw logs)
  are excluded from diff.patch and raw logs stay under evidence/ for on-demand reading.
- Large diffs split into diff-appendix-NN.patch so primary packet stays within budget.
- Token estimate uses bytes/4 (conservative proxy).
- Exit 0 when packet within tier budget, 1 otherwise (manifest still written).
"""

from __future__ import annotations

import argparse
import fnmatch
import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import sys
from datetime import datetime, timezone

TIERS = {
    "T0": {"label": "trivial-docs", "prompt_bytes": 40 * 1024, "diff_bytes": 16 * 1024},
    "T1": {"label": "normal-code", "prompt_bytes": 100 * 1024, "diff_bytes": 60 * 1024},
    "T2": {"label": "high-risk", "prompt_bytes": 160 * 1024, "diff_bytes": 120 * 1024},
}
MAX_CONTRACT = 4096
MAX_DIGEST = 4096
MAX_EVIDENCE_INDEX = 2048
MAX_DIFF_INDEX = 3000
MAX_PREVIOUS = 3000
MAX_REVIEWER_PROMPT = 1800
MAX_PRIOR_STATE_BYTES = 512 * 1024

DEFAULT_EXCLUDES = [
    "reports/*handoff*",
    "reports/*audit*",
    "reports/*review*",
    "evals/benchmarks/benchmark-log.md",
    "agent-runtime/ledger/*.json",
    "*_PLAN.md",
    "plans/*",
    "tmp/*",
    "*.log",
    "*.tmp",
    "**/__pycache__/*",
]

CODE_EXT_PRIORITY = {
    ".py": 0,
    ".ps1": 0,
    ".psm1": 0,
    ".sh": 0,
    ".bat": 0,
    ".cmd": 0,
    ".yaml": 0,
    ".yml": 0,
    ".json": 0,
    ".toml": 0,
    ".ini": 0,
    ".cfg": 0,
    ".ts": 0,
    ".tsx": 0,
    ".js": 0,
    ".jsx": 0,
    ".md": 1,
    ".txt": 1,
    ".rst": 1,
}

STOP_RULE = (
    "Max 2 rounds by default: R1 full compact packet, fix Critical/High (and blocking Medium) "
    "in one batch, R2 delta only. R3 only for new Critical/High or >30% scope change/new T2 "
    "surface. Low never blocks and never starts a new round; Medium blocks only if it affects "
    "acceptance criteria/security/data integrity, otherwise record residual + human sign-off."
)


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def truncate_utf8(text: str, max_bytes: int) -> tuple[str, bool]:
    """Truncate text to <= max_bytes UTF-8 without splitting a multibyte character."""
    raw = text.encode("utf-8")
    if len(raw) <= max_bytes:
        return text, False
    suffix = "\n[truncated: see raw evidence file]\n"
    limit = max(0, max_bytes - len(suffix.encode("utf-8")))
    cut = raw[:limit].decode("utf-8", errors="ignore")
    return cut + suffix, True


def write_capped(path: str, text: str, max_bytes: int) -> tuple[bool, int]:
    capped, truncated = truncate_utf8(text, max_bytes)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as fh:
        fh.write(capped.encode("utf-8"))
    return truncated, os.path.getsize(path)


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as fh:
        while True:
            chunk = fh.read(1024 * 256)
            if not chunk:
                break
            digest.update(chunk)
    return digest.hexdigest()


def run_git(repo: str, *args: str) -> str:
    proc = subprocess.run(
        ["git", "-C", repo, *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if proc.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed: {proc.stderr.strip()}")
    return proc.stdout


def resolve_commit(repo: str, ref: str) -> str:
    return run_git(repo, "rev-parse", "--verify", f"{ref}^{{commit}}").strip()


def is_excluded(path: str, patterns: list[str]) -> bool:
    norm = path.replace("\\", "/")
    for pat in patterns:
        p = pat.replace("\\", "/")
        if fnmatch.fnmatch(norm, p):
            return True
        if p.startswith("**/") and fnmatch.fnmatch(norm, p[3:]):
            return True
    return False


def file_priority(path: str) -> tuple[int, str]:
    ext = os.path.splitext(path)[1].lower()
    return (CODE_EXT_PRIORITY.get(ext, 2), path)


def split_diff_chunks(
    file_diffs: list[tuple[str, str]], limit: int
) -> tuple[list[list[tuple[str, str]]], dict[str, list[str]]]:
    """Split per-file diffs into chunks <= limit bytes. Returns (chunks, path->chunk names)."""
    chunks: list[list[tuple[str, str]]] = []
    current: list[tuple[str, str]] = []
    current_bytes = 0
    mapping: dict[str, list[str]] = {}

    def flush() -> None:
        nonlocal current, current_bytes
        if current:
            chunks.append(current)
            current = []
            current_bytes = 0

    def record_mapping(chunk_index: int, path: str) -> None:
        name = (
            "diff.patch"
            if chunk_index == 0
            else f"diff-appendix-{chunk_index:02d}.patch"
        )
        mapping.setdefault(path, [])
        if name not in mapping[path]:
            mapping[path].append(name)

    for path, diff in file_diffs:
        raw = diff.encode("utf-8")
        if current and current_bytes + len(raw) > limit:
            flush()
        if len(raw) <= limit:
            if not current and chunks:
                # start new chunk in current after previous flush
                pass
            current.append((path, diff))
            current_bytes += len(raw)
            if current_bytes >= limit:
                flush()
            continue
        # Single file larger than limit: split by lines.
        flush()
        lines = diff.splitlines(keepends=True)
        piece: list[str] = []
        piece_bytes = 0
        part_no = 0
        for line in lines:
            line_bytes = len(line.encode("utf-8"))
            if piece and piece_bytes + line_bytes > limit:
                chunks.append([(f"{path} (part {part_no + 1})", "".join(piece))])
                part_no += 1
                piece = []
                piece_bytes = 0
            if line_bytes > limit:
                # Extremely long line: hard-split to respect budget.
                encoded = line.encode("utf-8")
                for start in range(0, len(encoded), limit):
                    seg = encoded[start : start + limit].decode(
                        "utf-8", errors="ignore"
                    )
                    chunks.append([(f"{path} (part {part_no + 1})", seg)])
                    part_no += 1
                continue
            piece.append(line)
            piece_bytes += line_bytes
        if piece:
            chunks.append([(f"{path} (part {part_no + 1})", "".join(piece))])
    flush()
    # Fill mapping after final chunk ordering.
    mapping.clear()
    for idx, chunk in enumerate(chunks):
        for p, _ in chunk:
            base_path = p.split(" (part ", 1)[0]
            record_mapping(idx, base_path)
    if not chunks:
        chunks = [[]]
    return chunks, mapping


def summarize_findings_lines(
    lines: list[str],
) -> tuple[dict[str, int], list[tuple[str, int]]]:
    cats: dict[str, int] = {}
    paths: dict[str, int] = {}
    bullet = re.compile(r"^\s*-\s+\[([^\]]+)\]\s+(\S+)")
    for line in lines:
        m = bullet.match(line)
        if m:
            cat, path = m.group(1), m.group(2)
            cats[cat] = cats.get(cat, 0) + 1
            paths[path] = paths.get(path, 0) + 1
    top_paths = sorted(paths.items(), key=lambda kv: (-kv[1], kv[0]))[:15]
    return cats, top_paths


def build_verification_digest(
    out_dir: str, verification_files: list[str], findings_input: str | None
) -> tuple[str, list[dict], bool]:
    evidence: list[dict] = []
    ev_dir = os.path.join(out_dir, "evidence")
    os.makedirs(ev_dir, exist_ok=True)
    raw_texts: list[tuple[str, str]] = []
    for idx, src in enumerate(verification_files, start=1):
        data = open(src, "rb").read()
        name = f"ev-{idx:02d}-{os.path.basename(src)}"
        dest = os.path.join(ev_dir, name)
        with open(dest, "wb") as fh:
            fh.write(data)
        evidence.append(
            {
                "file": f"evidence/{name}",
                "original": src,
                "bytes": len(data),
                "sha256": sha256_bytes(data),
                "kind": "verification",
            }
        )
        raw_texts.append((name, data.decode("utf-8", errors="replace")))
    findings_lines: list[str] = []
    if findings_input:
        data = open(findings_input, "rb").read()
        name = (
            f"ev-{len(verification_files) + 1:02d}-{os.path.basename(findings_input)}"
        )
        dest = os.path.join(ev_dir, name)
        with open(dest, "wb") as fh:
            fh.write(data)
        evidence.append(
            {
                "file": f"evidence/{name}",
                "original": findings_input,
                "bytes": len(data),
                "sha256": sha256_bytes(data),
                "kind": "findings-raw",
            }
        )
        findings_lines = data.decode("utf-8", errors="replace").splitlines()

    out: list[str] = [
        "# Verification digest (raw logs in evidence/; read on demand)",
        "",
    ]
    key_re = re.compile(
        r"(exit\s*[=:]|^COMMAND:|^BACKUP:|^SIGNOFF:|^NOTES:|^WARN_EXPLAINED:|"
        r"\[FAIL\]|\[PASS\].*(?:complete|clean|Summary)|Summary:|PASS lines=|FAIL lines=|"
        r"finding\(s\)|\[OK\]|\[BLOCK\]|Clean:|SKIP\])",
        re.IGNORECASE,
    )
    for name, text in raw_texts:
        lines = text.splitlines()
        pass_count = sum(1 for ln in lines if "[PASS]" in ln)
        fail_count = sum(1 for ln in lines if "[FAIL]" in ln)
        skip_count = sum(1 for ln in lines if "[SKIP]" in ln or "SKIP]" in ln)
        out.append(
            f"## {name}: lines={len(lines)} parse_pass={pass_count} parse_fail={fail_count} parse_skip={skip_count}"
        )
        picked = [ln.strip() for ln in lines if key_re.search(ln)]
        # Drop repetitive PASS lines once counts are shown; keep at most 18 key lines.
        picked = [ln for ln in picked if not ln.startswith("[PASS]")]
        for ln in picked[:18]:
            out.append(f"- {ln[:240]}")
        cats, top_paths = summarize_findings_lines(lines)
        if cats:
            out.append(
                "- findings summary: "
                + ", ".join(f"{k}={v}" for k, v in sorted(cats.items()))
            )
            out.append(
                "- top finding paths: "
                + ", ".join(f"{p} x{c}" for p, c in top_paths[:10])
            )
        out.append("")

    if findings_input:
        cats, top_paths = summarize_findings_lines(findings_lines)
        out.append("## findings-input summary (raw in evidence/)")
        out.append(f"- raw lines={len(findings_lines)}; bullets={sum(cats.values())}")
        if cats:
            out.append(
                "- categories: "
                + ", ".join(f"{k}={v}" for k, v in sorted(cats.items()))
            )
            out.append(
                "- top paths: " + ", ".join(f"{p} x{c}" for p, c in top_paths[:12])
            )
        out.append("")

    digest = "\n".join(out).strip() + "\n"
    truncated, _ = write_capped(
        os.path.join(out_dir, "verification.digest.md"), digest, MAX_DIGEST
    )
    return "verification.digest.md", evidence, truncated


def build_evidence_index(out_dir: str, evidence: list[dict]) -> bool:
    lines = [
        "# Evidence index (files copied under evidence/; read only when needed)",
        "",
    ]
    for item in evidence:
        lines.append(
            f"- `{item['file']}` | {item['bytes']} bytes | sha256:{item['sha256'][:16]}... | {item['kind']} | source: {item['original']}"
        )
    text = "\n".join(lines).strip() + "\n"
    truncated, _ = write_capped(
        os.path.join(out_dir, "evidence-index.md"), text, MAX_EVIDENCE_INDEX
    )
    return truncated


def build_reviewer_prompt(
    tier: str, round_no: int, base: str, head: str, label: str
) -> str:
    budget = TIERS[tier]
    prompt = f"""You are `hub-reviewer`: fresh-context, read-only independent audit. Tier: {tier} ({label}); round R{round_no}; base={base[:12]} head={head[:12]}.

Read ONLY these prompt files in this packet: manifest.json, contract.md, reviewer-prompt.md, diff.patch, diff-index.md, verification.digest.md, evidence-index.md, and previous-findings.md (delta rounds only).
Read appendix files (diff-appendix-*.patch) or evidence/ files ONLY when needed to verify a specific finding or gap; name which file you read in Evidence limits.
Do NOT read handoff/audit/ledger/benchmark history or prior audit narrative; do NOT edit files or run shell writes.

Budget/stop contract: packet prompt_bytes <= {budget["prompt_bytes"]} bytes (token estimate = bytes/4). Stop rule: max 2 rounds by default (R1 full compact, R2 delta). Low severity never blocks and never starts a new round; Medium blocks only if it affects acceptance criteria or security/data integrity, otherwise mark blocking:no residual. R3 only for new Critical/High or >30% scope/new T2 surface.

Output MUST be concise (<= 1200 tokens), schema:
Verdict: APPROVED | NEEDS_REVISION
Findings:
- [R{round_no}-C1] severity=Critical blocking=yes file:line | issue <=1 sentence | concrete fix <=1 sentence
- [R{round_no}-L1] severity=Low blocking=no file:line | backlog item (group Low items)
(omit severities with no findings)
Evidence limits:
- files read / checks not verifiable
Same-model limitation: yes/no (state if known)
Do not restate the diff, quote full raw logs, or add narrative.
"""
    return prompt


def build(args: argparse.Namespace) -> int:
    tier = args.tier.upper()
    if tier not in TIERS:
        print(f"[FAIL] unknown tier {args.tier}; use T0/T1/T2", file=sys.stderr)
        return 1
    repo = os.path.abspath(args.repo)
    base_sha = resolve_commit(repo, args.base)
    head_sha = resolve_commit(repo, args.head)
    delta_from = resolve_commit(repo, args.delta_from) if args.delta_from else None
    budget = TIERS[tier]

    os.makedirs(args.out, exist_ok=True)
    state_in = {}
    if args.state:
        if not os.path.exists(args.state):
            print(f"[FAIL] --state file not found: {args.state}", file=sys.stderr)
            return 1
        if os.path.getsize(args.state) > MAX_PRIOR_STATE_BYTES:
            print(f"[FAIL] --state file too large: {args.state}", file=sys.stderr)
            return 1
        try:
            state_in = json.load(open(args.state, "r", encoding="utf-8-sig"))
        except Exception as exc:  # noqa: BLE001 - surface invalid state as error
            print(f"[FAIL] cannot parse --state {args.state}: {exc}", file=sys.stderr)
            return 1
        if not isinstance(state_in, dict):
            print(
                f"[FAIL] --state must be a JSON object: {args.state}", file=sys.stderr
            )
            return 1
    for stale in os.listdir(args.out):
        if (
            stale.startswith("diff-appendix-")
            or stale == "evidence"
            or stale
            in {
                "manifest.json",
                "contract.md",
                "reviewer-prompt.md",
                "diff.patch",
                "diff-index.md",
                "verification.digest.md",
                "evidence-index.md",
                "previous-findings.md",
                "audit-state.json",
            }
        ):
            p = os.path.join(args.out, stale)
            if os.path.isdir(p):
                shutil.rmtree(p)
            else:
                os.remove(p)

    masks = list(DEFAULT_EXCLUDES) + list(args.exclude or [])
    changed = [
        p
        for p in run_git(
            repo,
            "-c",
            "core.quotepath=false",
            "diff",
            "--name-only",
            "--no-renames",
            base_sha,
            head_sha,
        ).splitlines()
        if p.strip()
    ]
    included = [p for p in changed if not is_excluded(p, masks)]
    excluded = [p for p in changed if is_excluded(p, masks)]
    included.sort(key=file_priority)

    numstat: dict[str, tuple[int, int]] = {}
    for line in run_git(
        repo,
        "-c",
        "core.quotepath=false",
        "diff",
        "--numstat",
        "--no-renames",
        base_sha,
        head_sha,
    ).splitlines():
        parts = line.split("\t")
        if len(parts) >= 3:
            add, dele, path = parts[0], parts[1], parts[2]
            numstat[path] = (
                -1 if add == "-" else int(add),
                -1 if dele == "-" else int(dele),
            )

    file_diffs: list[tuple[str, str]] = []
    for path in included:
        diff = run_git(
            repo,
            "diff",
            "--no-color",
            "--no-renames",
            "--unified=3",
            base_sha,
            head_sha,
            "--",
            path,
        )
        if diff.strip():
            file_diffs.append((path, diff))

    chunks, chunk_map = split_diff_chunks(file_diffs, budget["diff_bytes"])
    appendix_files: list[str] = []
    for idx, chunk in enumerate(chunks):
        name = "diff.patch" if idx == 0 else f"diff-appendix-{idx:02d}.patch"
        if idx > 0:
            appendix_files.append(name)
        text = "".join(diff for _, diff in chunk)
        if not text:
            text = "# No included diff content (all files excluded or empty)\n"
        with open(
            os.path.join(args.out, name), "w", encoding="utf-8", newline="\n"
        ) as fh:
            fh.write(text)

    # diff-index.md
    idx_lines = [
        "# Diff index (primary diff.patch; appendix files are on-demand)",
        f"- base={base_sha[:12]} head={head_sha[:12]} changed={len(changed)} included={len(included)} excluded={len(excluded)}",
        "",
    ]
    for path in included:
        add, dele = numstat.get(path, (0, 0))
        chunks_for = ", ".join(chunk_map.get(path, ["not-in-diff"]))
        idx_lines.append(f"- {path} | +{add}/-{dele} | {chunks_for}")
    if excluded:
        idx_lines.append("")
        idx_lines.append(
            "Excluded evidence/narrative files (not sent): " + ", ".join(excluded[:20])
        )
    write_capped(
        os.path.join(args.out, "diff-index.md"),
        "\n".join(idx_lines) + "\n",
        MAX_DIFF_INDEX,
    )

    # contract.md
    contract_truncated = False
    if args.contract:
        raw = open(args.contract, "rb").read().decode("utf-8", errors="replace")
        contract_truncated, _ = write_capped(
            os.path.join(args.out, "contract.md"), raw, MAX_CONTRACT
        )
    else:
        auto = (
            f"# Contract (auto placeholder — pass --contract for full compact contract)\n"
            f"- Task: {args.task or 'unnamed'}\n- Tier: {tier} ({budget['label']})\n"
            f"- Base: {base_sha}\n- Head: {head_sha}\n"
            "- Acceptance criteria: see task request/user; supply compact contract <=4KB.\n"
        )
        write_capped(os.path.join(args.out, "contract.md"), auto, MAX_CONTRACT)

    # verification digest + evidence index
    _, evidence, digest_truncated = build_verification_digest(
        args.out, args.verification or [], args.findings_input
    )
    evidence_index_truncated = build_evidence_index(args.out, evidence)

    # previous findings for delta rounds
    previous_findings_text = None
    if delta_from and state_in.get("findings"):
        lines = ["# Prior findings status (delta round input only)", ""]
        for f in state_in["findings"]:
            if not isinstance(f, dict):
                continue
            lines.append(
                f"- {f.get('id', '?')} | {f.get('severity', '?')} | status={f.get('status', 'open')} | "
                f"{f.get('file', '')} | {str(f.get('issue', ''))[:160]}"
            )
        previous_findings_text = "\n".join(lines) + "\n"
        write_capped(
            os.path.join(args.out, "previous-findings.md"),
            previous_findings_text,
            MAX_PREVIOUS,
        )

    # round/state
    prev_rounds = int(state_in.get("round", 0) or 0)
    round_no = prev_rounds + 1 if state_in else (2 if delta_from else 1)
    warnings: list[str] = []
    if round_no > 2:
        warnings.append(
            f"Round {round_no} > default max 2: allowed only for new Critical/High or >30% scope/new T2 surface ({STOP_RULE})"
        )

    reviewer_prompt = build_reviewer_prompt(
        tier, round_no, base_sha, head_sha, budget["label"]
    )
    write_capped(
        os.path.join(args.out, "reviewer-prompt.md"),
        reviewer_prompt,
        MAX_REVIEWER_PROMPT,
    )

    prompt_names = [
        "contract.md",
        "reviewer-prompt.md",
        "diff.patch",
        "diff-index.md",
        "verification.digest.md",
        "evidence-index.md",
    ]
    if previous_findings_text is not None:
        prompt_names.append("previous-findings.md")

    def compute_prompt_bytes(include_manifest_size: int = 0) -> int:
        total = include_manifest_size
        for name in prompt_names:
            total += os.path.getsize(os.path.join(args.out, name))
        return total

    # Manifest: iterate size once (manifest itself is small; recompute twice for accuracy).
    manifest = {
        "version": "1.0",
        "tool": "audit-packet.py",
        "task": args.task or "",
        "tier": tier,
        "tier_label": budget["label"],
        "budget": budget,
        "stop_rule": STOP_RULE,
        "max_rounds_default": 2,
        "round": round_no,
        "base": base_sha,
        "head": head_sha,
        "delta_from": delta_from,
        "prompt_files": [],
        "appendix_files": appendix_files,
        "evidence_files": evidence,
        "excluded_files": excluded,
        "included_files": included,
        "full_diff_bytes": sum(len(d.encode("utf-8")) for _, d in file_diffs),
        "contract_truncated": contract_truncated,
        "digest_truncated": digest_truncated,
        "evidence_index_truncated": evidence_index_truncated,
        "warnings": warnings,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    manifest_path = os.path.join(args.out, "manifest.json")
    for _ in range(2):
        manifest_bytes = len(
            json.dumps(manifest, ensure_ascii=False, indent=2).encode("utf-8")
        )
        prompt_bytes = compute_prompt_bytes(manifest_bytes)
        manifest["prompt_bytes"] = prompt_bytes
        manifest["token_estimate"] = math.ceil(prompt_bytes / 4)
        manifest["budget_ok"] = prompt_bytes <= budget["prompt_bytes"]
        manifest["prompt_files"] = [
            {
                "file": name,
                "bytes": os.path.getsize(os.path.join(args.out, name)),
                "sha256": sha256_file(os.path.join(args.out, name)),
            }
            for name in prompt_names
        ]
    with open(manifest_path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    final_prompt_bytes = compute_prompt_bytes(os.path.getsize(manifest_path))
    manifest["prompt_bytes"] = final_prompt_bytes
    manifest["token_estimate"] = math.ceil(final_prompt_bytes / 4)
    manifest["budget_ok"] = final_prompt_bytes <= budget["prompt_bytes"]
    with open(manifest_path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    packets = (
        list(state_in.get("packets", []))
        if isinstance(state_in.get("packets"), list)
        else []
    )
    packets.append(
        {
            "round": round_no,
            "out": os.path.abspath(args.out),
            "head": head_sha,
            "prompt_bytes": manifest["prompt_bytes"],
            "token_estimate": manifest["token_estimate"],
            "budget_ok": manifest["budget_ok"],
        }
    )
    state_out = {
        "task": args.task or state_in.get("task", ""),
        "tier": tier,
        "base": base_sha,
        "head": head_sha,
        "delta_from": delta_from,
        "round": round_no,
        "max_rounds_default": 2,
        "stop_rule": STOP_RULE,
        "packets": packets,
        "findings": state_in.get("findings", []),
        "residuals": state_in.get("residuals", []),
        "stop_reason": state_in.get("stop_reason", "in_progress"),
    }
    with open(
        os.path.join(args.out, "audit-state.json"), "w", encoding="utf-8", newline="\n"
    ) as fh:
        json.dump(state_out, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    for w in warnings:
        print(f"[WARN] {w}")
    print(
        f"[{'PASS' if manifest['budget_ok'] else 'FAIL'}] packet={args.out} tier={tier} "
        f"round={round_no} prompt_bytes={manifest['prompt_bytes']} "
        f"token_estimate={manifest['token_estimate']} budget={budget['prompt_bytes']} "
        f"included={len(included)} excluded={len(excluded)} appendix={len(appendix_files)}"
    )
    return 0 if manifest["budget_ok"] else 1


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Build compact token-budgeted audit packets"
    )
    sub = parser.add_subparsers(dest="cmd", required=True)
    b = sub.add_parser("build")
    b.add_argument("--repo", default=".")
    b.add_argument("--base", required=True)
    b.add_argument("--head", default="HEAD")
    b.add_argument("--tier", default="T1")
    b.add_argument("--out", required=True)
    b.add_argument("--task", default="")
    b.add_argument("--contract")
    b.add_argument("--verification", action="append", default=[])
    b.add_argument("--findings-input")
    b.add_argument("--delta-from")
    b.add_argument("--state")
    b.add_argument("--exclude", action="append", default=[])
    args = parser.parse_args()
    if args.cmd == "build":
        return build(args)
    return 1


if __name__ == "__main__":
    sys.exit(main())
