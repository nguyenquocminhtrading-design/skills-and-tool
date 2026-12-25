#!/usr/bin/env python3
"""Unit tests for agent-runtime/tools/audit-packet.py (stdlib only)."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOL = os.path.join(ROOT, "agent-runtime", "tools", "audit-packet.py")


def run(cmd, cwd=None, check=True):
    proc = subprocess.run(
        cmd, cwd=cwd, capture_output=True, text=True, encoding="utf-8", errors="replace"
    )
    if check and proc.returncode != 0:
        raise AssertionError(
            f"cmd failed ({proc.returncode}): {cmd}\nstdout={proc.stdout}\nstderr={proc.stderr}"
        )
    return proc


def git(repo, *args):
    return run(["git", "-C", repo, *args])


class AuditPacketTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="audit-packet-test-")
        self.repo = os.path.join(self.tmp, "repo")
        os.makedirs(os.path.join(self.repo, "src"))
        git(self.repo, "init", "-q")
        git(self.repo, "config", "user.email", "t@example.invalid")
        git(self.repo, "config", "user.name", "t")
        self._write("src/app.py", "print('base')\n")
        self._write("docs/readme.md", "base docs\n")
        self._write(
            "reports/guardrail-hardening-handoff.md",
            "audit history should stay excluded\n",
        )
        self._write(
            "evals/benchmarks/benchmark-log.md", "audit metrics should stay excluded\n"
        )
        self._write("AI_CODE_RISK_PLAN.md", "plan evidence excluded\n")
        self._write("agent-runtime/ledger/README.md", "ledger docs base\n")
        self._write("agent-runtime/ledger/2026-01-01-run.json", '{"a": 1}\n')
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "base")
        self._write("src/app.py", "print('head')\n" + "# extra\n")
        self._write("docs/readme.md", "head docs\n")
        self._write(
            "reports/guardrail-hardening-handoff.md",
            "audit history should stay excluded\nmore\n",
        )
        self._write(
            "evals/benchmarks/benchmark-log.md",
            "audit metrics should stay excluded\nrow\n",
        )
        self._write("AI_CODE_RISK_PLAN.md", "plan evidence excluded\nmore\n")
        self._write("agent-runtime/ledger/README.md", "ledger docs head\n")
        self._write("agent-runtime/ledger/2026-01-01-run.json", '{"a": 2}\n')
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "head")

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)

    def _write(self, rel, text):
        path = os.path.join(self.repo, rel.replace("/", os.sep))
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(text)

    def _build(self, tier="T1", out_name="packet", extra=None, check=True):
        out = os.path.join(self.tmp, out_name)
        cmd = [
            sys.executable,
            TOOL,
            "build",
            "--repo",
            self.repo,
            "--base",
            "HEAD~1",
            "--head",
            "HEAD",
            "--tier",
            tier,
            "--out",
            out,
            "--task",
            "unit-test",
        ]
        if extra:
            cmd.extend(extra)
        proc = run(cmd, check=check)
        manifest = json.load(open(os.path.join(out, "manifest.json"), encoding="utf-8"))
        return out, manifest, proc

    def test_t1_build_excludes_evidence_and_respects_budget(self):
        out, manifest, _ = self._build("T1")
        self.assertEqual(manifest["tier"], "T1")
        self.assertTrue(manifest["budget_ok"])
        self.assertLessEqual(manifest["prompt_bytes"], 100 * 1024)
        self.assertEqual(
            manifest["token_estimate"], (manifest["prompt_bytes"] + 3) // 4
        )
        diff = open(os.path.join(out, "diff.patch"), encoding="utf-8").read()
        self.assertIn("src/app.py", diff)
        self.assertIn("docs/readme.md", diff)
        self.assertIn("agent-runtime/ledger/README.md", diff)
        self.assertIn(
            "agent-runtime/ledger/2026-01-01-run.json", manifest["excluded_files"]
        )
        self.assertNotIn("2026-01-01-run.json", diff)
        for excluded in (
            "reports/guardrail-hardening-handoff.md",
            "evals/benchmarks/benchmark-log.md",
            "AI_CODE_RISK_PLAN.md",
        ):
            self.assertNotIn(excluded, diff)
            self.assertIn(excluded, manifest["excluded_files"])
        self.assertEqual(manifest["round"], 1)
        self.assertIn("2 rounds", manifest["stop_rule"])
        self.assertTrue(os.path.exists(os.path.join(out, "reviewer-prompt.md")))
        self.assertTrue(os.path.exists(os.path.join(out, "audit-state.json")))

    def test_verification_digest_summarizes_findings_and_copies_raw_evidence(self):
        raw_ver = os.path.join(self.tmp, "verification.txt")
        with open(raw_ver, "w", encoding="utf-8", newline="\n") as fh:
            fh.write("exit=0\n")
            fh.write("[PASS] one\n[PASS] two\n[PASS] three\n")
            fh.write("Summary: failed=0 warnings=2\n")
        findings = os.path.join(self.tmp, "branch-dryrun.txt")
        with open(findings, "w", encoding="utf-8", newline="\n") as fh:
            fh.write("Candidate files: 0\n")
            for i in range(40):
                fh.write(
                    f"    - [Secret] path/file{i % 5}.txt (credential-assignment)\n"
                )
            for i in range(10):
                fh.write(f"    - [PII] path/pii{i % 2}.txt (email)\n")
            fh.write("EXIT_CODE=1\n")
        out, manifest, _ = self._build(
            "T1",
            out_name="packet-ver",
            extra=["--verification", raw_ver, "--findings-input", findings],
        )
        digest = open(
            os.path.join(out, "verification.digest.md"), encoding="utf-8"
        ).read()
        self.assertIn("parse_pass=3", digest)
        self.assertIn("Secret=40", digest)
        self.assertIn("PII=10", digest)
        self.assertNotIn(
            "[Secret] path/file0.txt", digest
        )  # summarized counts/top paths, not raw bullets
        self.assertIn("top paths:", digest)
        self.assertLessEqual(
            os.path.getsize(os.path.join(out, "verification.digest.md")), 4096
        )
        self.assertEqual(len(manifest["evidence_files"]), 2)
        for ev in manifest["evidence_files"]:
            self.assertTrue(os.path.exists(os.path.join(out, ev["file"])))
            self.assertEqual(len(ev["sha256"]), 64)
        ev_idx = open(os.path.join(out, "evidence-index.md"), encoding="utf-8").read()
        self.assertIn("evidence/", ev_idx)
        self.assertLessEqual(
            os.path.getsize(os.path.join(out, "evidence-index.md")), 2048
        )

    def test_oversize_diff_splits_into_appendix_and_stays_in_budget(self):
        big = "".join(f"line_{i} = {i}\n" for i in range(6000))
        self._write("src/big.py", big)
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "big")
        out, manifest, _ = self._build("T1", out_name="packet-big")
        self.assertTrue(manifest["budget_ok"], manifest)
        self.assertLessEqual(
            os.path.getsize(os.path.join(out, "diff.patch")), 60 * 1024
        )
        self.assertTrue(manifest["appendix_files"])
        for name in manifest["appendix_files"]:
            self.assertTrue(os.path.exists(os.path.join(out, name)))
        self.assertGreater(manifest["full_diff_bytes"], 60 * 1024)

    def test_delta_round_uses_prior_state_findings_and_delta_diff(self):
        out1, man1, _ = self._build("T1", out_name="packet-r1")
        state_path = os.path.join(out1, "audit-state.json")
        state = json.load(open(state_path, encoding="utf-8"))
        state["findings"] = [
            {
                "id": "R1-H1",
                "severity": "High",
                "status": "fixed",
                "file": "src/app.py:1",
                "issue": "demo issue",
            }
        ]
        json.dump(state, open(state_path, "w", encoding="utf-8"))
        r1_head = git(self.repo, "rev-parse", "HEAD").stdout.strip()
        self._write("src/fix.py", "fixed = True\n")
        git(self.repo, "add", "-A")
        git(self.repo, "commit", "-q", "-m", "fix round")
        out2, man2, _ = self._build(
            "T1",
            out_name="packet-r2",
            extra=["--base", r1_head, "--delta-from", r1_head, "--state", state_path],
        )
        self.assertEqual(man2["round"], 2)
        self.assertEqual(man2["delta_from"], r1_head)
        prev = open(os.path.join(out2, "previous-findings.md"), encoding="utf-8").read()
        self.assertIn("R1-H1", prev)
        self.assertIn("status=fixed", prev)
        delta = open(os.path.join(out2, "diff.patch"), encoding="utf-8").read()
        self.assertIn("src/fix.py", delta)
        self.assertNotIn("docs/readme.md", delta)

    def test_missing_or_invalid_state_fails_loudly(self):
        missing = os.path.join(self.tmp, "missing-state.json")
        proc = run(
            [
                sys.executable,
                TOOL,
                "build",
                "--repo",
                self.repo,
                "--base",
                "HEAD~1",
                "--head",
                "HEAD",
                "--tier",
                "T1",
                "--out",
                os.path.join(self.tmp, "packet-missing-state"),
                "--state",
                missing,
            ],
            check=False,
        )
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("--state file not found", proc.stderr)
        bad = os.path.join(self.tmp, "bad-state.json")
        with open(bad, "w", encoding="utf-8") as fh:
            fh.write("{not json")
        proc2 = run(
            [
                sys.executable,
                TOOL,
                "build",
                "--repo",
                self.repo,
                "--base",
                "HEAD~1",
                "--head",
                "HEAD",
                "--tier",
                "T1",
                "--out",
                os.path.join(self.tmp, "packet-bad-state"),
                "--state",
                bad,
            ],
            check=False,
        )
        self.assertNotEqual(proc2.returncode, 0)
        self.assertIn("cannot parse --state", proc2.stderr)

    def test_tier_budgets_increase_and_contract_truncates(self):
        contract = os.path.join(self.tmp, "contract.md")
        with open(contract, "w", encoding="utf-8") as fh:
            fh.write("# Contract\n" + "- AC1: test\n" * 600)
        budgets = {}
        for tier in ("T0", "T1", "T2"):
            out, manifest, _ = self._build(
                tier,
                out_name=f"packet-{tier}",
                extra=["--contract", contract],
                check=False,
            )
            budgets[tier] = manifest["budget"]["prompt_bytes"]
            self.assertTrue(manifest["contract_truncated"])
            self.assertLessEqual(
                os.path.getsize(os.path.join(out, "contract.md")), 4096
            )
            self.assertTrue(
                manifest["budget_ok"],
                (tier, manifest["prompt_bytes"], manifest["budget"]),
            )
        self.assertLess(budgets["T0"], budgets["T1"])
        self.assertLess(budgets["T1"], budgets["T2"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
