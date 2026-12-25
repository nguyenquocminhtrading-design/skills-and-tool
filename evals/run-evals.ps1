$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$verifyScript = Join-Path $root "verify-hub.ps1"
$script:failed = 0

function Write-Check([bool]$Ok, [string]$Message) {
  if ($Ok) {
    Write-Host "[PASS] $Message" -ForegroundColor Green
  } else {
    Write-Host "[FAIL] $Message" -ForegroundColor Red
    $script:failed++
  }
}

function Get-HubText([string]$RelativePath) {
  $full = Join-Path $root $RelativePath
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { return $null }
  return Get-Content -LiteralPath $full -Raw -Encoding UTF8
}

if (-not (Test-Path -LiteralPath $verifyScript)) {
  Write-Error "Missing hub validator: $verifyScript"
  exit 1
}

& $verifyScript
if ($LASTEXITCODE -ne 0) {
  Write-Error "Hub graph validation failed."
  exit $LASTEXITCODE
}

# 1. Required human-readable checklists
$requiredChecklists = @(
  "code-quality.md",
  "ui-design.md",
  "api-design.md",
  "performance.md",
  "financial-audit.md",
  "file-hygiene.md",
  "report-deliverable.md",
  "agent-workflow.md"
)
$checklistRoot = Join-Path $root "evals\checklists"
foreach ($checklist in $requiredChecklists) {
  $path = Join-Path $checklistRoot $checklist
  Write-Check (Test-Path -LiteralPath $path -PathType Leaf) "eval checklist exists: $checklist"
}

# 2. Required guardrail files (rules, templates, workflows, script, gitignore)
$requiredFiles = @(
  "agent-runtime/rules/00-guardrails.md",
  "agent-runtime/rules/01-task-contract.md",
  "agent-runtime/rules/02-change-safety.md",
  "agent-runtime/rules/13-testing.md",
  "agent-runtime/rules/14-independent-audit.md",
  "agent-runtime/rules/15-learning-metrics.md",
  "agent-runtime/templates/plan.md",
  "agent-runtime/templates/handoff.md",
  "evals/templates/handoff.md",
  "evals/templates/audit-report.md",
  "agent-runtime/workflows/feature-build.yaml",
  "agent-runtime/workflows/bug-fix.yaml",
  "agent-runtime/workflows/design-review.yaml",
  "agent-runtime/workflows/data-audit.yaml",
  "agent-runtime/workflows/research-verify.yaml",
  "evals/validate_workflows.py",
  "evals/test_audit_packet.py",
  "agent-runtime/tools/audit-packet.py",
  "agent-runtime/tools/tests/push-to-github.tests.ps1",
  "evals/benchmarks/benchmark-log.md",
  ".gitignore",
  "push_to_github.ps1"
)
foreach ($rel in $requiredFiles) {
  Write-Check (Test-Path -LiteralPath (Join-Path $root $rel) -PathType Leaf) "guardrail file exists: $rel"
}

# 3. Static content checks: contract / evidence / audit / metrics gates must be present
$containsChecks = @(
  @{ Path = "agent-runtime/rules/01-task-contract.md"; Text = "Ask instead of guessing"; Label = "rule 01 has ask-instead-of-guessing section" },
  @{ Path = "agent-runtime/rules/01-task-contract.md"; Text = "Files allowed to edit"; Label = "rule 01 covers files allowed/forbidden" },
  @{ Path = "agent-runtime/rules/02-change-safety.md"; Text = "feature/<slug>"; Label = "rule 02 requires task branch" },
  @{ Path = "agent-runtime/rules/02-change-safety.md"; Text = "never edit directly"; Label = "rule 02 protects DOAU data dirs" },
  @{ Path = "agent-runtime/rules/13-testing.md"; Text = "lint/typecheck/build"; Label = "rule 13 requires lint/typecheck/build evidence" },
  @{ Path = "agent-runtime/rules/14-independent-audit.md"; Text = "fresh context"; Label = "rule 14 requires fresh-context audit" },
  @{ Path = "agent-runtime/rules/14-independent-audit.md"; Text = "human sign-off"; Label = "rule 14 requires human sign-off for high-risk" },
  @{ Path = "agent-runtime/rules/15-learning-metrics.md"; Text = "regression test"; Label = "rule 15 requires regression test for escaped bugs" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Files allowed to edit"; Label = "plan template has files allowed field" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Files forbidden to edit"; Label = "plan template has files forbidden field" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Ambiguities found"; Label = "plan template records ambiguities/questions" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Commands allowed to run"; Label = "plan template has commands allowed field" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Independent review plan"; Label = "plan template has independent review plan" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Rollback"; Label = "plan template has rollback section" },
  @{ Path = "agent-runtime/templates/handoff.md"; Text = "Independent review"; Label = "handoff template has independent review section" },
  @{ Path = "agent-runtime/templates/handoff.md"; Text = "Rollback"; Label = "handoff template has rollback" },
  @{ Path = "evals/templates/handoff.md"; Text = "file:line"; Label = "evals handoff template requires file:line evidence" },
  @{ Path = "evals/templates/audit-report.md"; Text = "Audit independence"; Label = "audit report has independence section" },
  @{ Path = "evals/checklists/agent-workflow.md"; Text = "Independent second audit"; Label = "agent-workflow checklist covers independent audit" },
  @{ Path = "evals/checklists/agent-workflow.md"; Text = "Metrics"; Label = "agent-workflow checklist records metrics" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "contract_confirmed"; Label = "feature-build has contract gate" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "prepare_branch"; Label = "feature-build has branch step" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "independent_review_approved"; Label = "feature-build has independent review gate" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "human_signoff"; Label = "feature-build has human signoff step" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "lint_typecheck_build"; Label = "feature-build requires lint/typecheck/build gate" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "evals/checklists/code-quality.md"; Label = "feature-build keeps domain code-quality checklist" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "agent_checklist: evals/checklists/agent-workflow.md"; Label = "feature-build adds agent-workflow checklist" },
  @{ Path = "agent-runtime/workflows/feature-build.yaml"; Text = "no_open_questions"; Label = "feature-build contract gate requires no open questions" },
  @{ Path = "agent-runtime/skills/hub-workflow/SKILL.md"; Text = "agent_checklist"; Label = "hub-workflow skill loads agent_checklist" },
  @{ Path = "agent-runtime/ledger/README.md"; Text = "human_signoff"; Label = "ledger schema includes human_signoff" },
  @{ Path = "agent-runtime/workflows/bug-fix.yaml"; Text = "failing_test_reproduces_bug"; Label = "bug-fix reproduces with failing test first" },
  @{ Path = "agent-runtime/workflows/bug-fix.yaml"; Text = "independent_review_approved"; Label = "bug-fix has independent review gate" },
  @{ Path = "agent-runtime/workflows/bug-fix.yaml"; Text = "evals/checklists/code-quality.md"; Label = "bug-fix keeps domain code-quality checklist" },
  @{ Path = "agent-runtime/workflows/bug-fix.yaml"; Text = "agent_checklist: evals/checklists/agent-workflow.md"; Label = "bug-fix adds agent-workflow checklist" },
  @{ Path = "agent-runtime/workflows/data-audit.yaml"; Text = "protected_dirs_read_only"; Label = "data-audit keeps protected dirs read-only" },
  @{ Path = "agent-runtime/workflows/data-audit.yaml"; Text = "human_signoff_recorded"; Label = "data-audit requires human signoff" },
  @{ Path = "agent-runtime/workflows/data-audit.yaml"; Text = "evals/checklists/financial-audit.md"; Label = "data-audit keeps financial-audit checklist" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "High-risk classification"; Label = "plan template has high-risk classification field" },
  @{ Path = "agent-runtime/templates/plan.md"; Text = "Risk tier:"; Label = "plan template has risk tier field" },
  @{ Path = "agent-runtime/rules/14-independent-audit.md"; Text = "Token-budgeted audit"; Label = "rule 14 defines token-budgeted audit" },
  @{ Path = "agent-runtime/rules/14-independent-audit.md"; Text = "Stop rule"; Label = "rule 14 defines stop rule" },
  @{ Path = "evals/checklists/agent-workflow.md"; Text = "audit-packet.py"; Label = "agent-workflow checklist uses audit packet budget" },
  @{ Path = "agent-runtime/templates/handoff.md"; Text = "Audit efficiency"; Label = "handoff template records audit efficiency metrics" },
  @{ Path = "agent-runtime/templates/handoff.md"; Text = "High-risk:"; Label = "handoff template records high-risk classification" },
  @{ Path = "agent-runtime/templates/handoff.md"; Text = "Human sign-off"; Label = "handoff template records human sign-off" },
  @{ Path = "agent-runtime/workflows/design-review.yaml"; Text = "human_signoff"; Label = "design-review has human signoff step" },
  @{ Path = "agent-runtime/workflows/research-verify.yaml"; Text = "independent_review_approved"; Label = "research-verify has independent review gate" },
  @{ Path = "agent-runtime/workflows/research-verify.yaml"; Text = "human_signoff"; Label = "research-verify has human signoff step" },
  @{ Path = "agent-runtime/workflows/data-audit.yaml"; Text = "agent_checklist: evals/checklists/agent-workflow.md"; Label = "data-audit adds agent-workflow checklist" },
  @{ Path = "agent-runtime/workflows/data-audit.yaml"; Text = "materiality_defined_data_protection_confirmed_and_no_open_questions"; Label = "data-audit gate requires no open questions" },
  @{ Path = "agent-runtime/workflows/design-review.yaml"; Text = "contract_confirmed"; Label = "design-review has contract gate" },
  @{ Path = "agent-runtime/workflows/design-review.yaml"; Text = "evals/checklists/ui-design.md"; Label = "design-review keeps ui-design checklist" },
  @{ Path = "agent-runtime/workflows/design-review.yaml"; Text = "agent_checklist: evals/checklists/agent-workflow.md"; Label = "design-review adds agent-workflow checklist" },
  @{ Path = "agent-runtime/workflows/design-review.yaml"; Text = "no_open_questions"; Label = "design-review contract gate requires no open questions" },
  @{ Path = "agent-runtime/workflows/research-verify.yaml"; Text = "claims_scope_clarified"; Label = "research-verify clarifies scope" },
  @{ Path = "agent-runtime/workflows/research-verify.yaml"; Text = "no_open_questions"; Label = "research-verify scope gate requires no open questions" },
  @{ Path = "agent-runtime/workflows/research-verify.yaml"; Text = "agent_checklist: evals/checklists/agent-workflow.md"; Label = "research-verify adds agent-workflow checklist" }
)
foreach ($c in $containsChecks) {
  $text = Get-HubText $c.Path
  $ok = ($null -ne $text) -and $text.Contains($c.Text)
  Write-Check $ok ("static check: " + $c.Label)
}

# 3b. Real structural validation of workflows (YAML parse + gate semantics)
$workflowValidator = Join-Path $root "evals\validate_workflows.py"
$pythonCmd = Get-Command python -ErrorAction SilentlyContinue
if ($null -ne $pythonCmd -and (Test-Path -LiteralPath $workflowValidator -PathType Leaf)) {
  $wfOut = (& python $workflowValidator 2>&1 | Out-String)
  $wfOk = ($LASTEXITCODE -eq 0)
  Write-Check $wfOk "workflow structural validation (YAML parse + required gates)"
  if (-not $wfOk) { Write-Host $wfOut.Trim() -ForegroundColor Red }
} else {
  Write-Check $false "workflow structural validation requires python + PyYAML + evals/validate_workflows.py (install: python -m pip install pyyaml)"
}

# 3b2. Compact audit-packet tool unit tests (stdlib only, fast)
$packetTests = Join-Path $root "evals\test_audit_packet.py"
if ($null -ne $pythonCmd -and (Test-Path -LiteralPath $packetTests -PathType Leaf)) {
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $ptOut = (& $pythonCmd.Source -W ignore $packetTests 2>&1 | Out-String)
  $ptCode = $LASTEXITCODE
  $ErrorActionPreference = $prevEap
  $ptOk = ($ptCode -eq 0)
  Write-Check $ptOk "audit-packet unit tests (exclusions, budgets, appendices, delta/state)"
  if (-not $ptOk) { Write-Host (($ptOut -split "`r?`n" | Select-Object -Last 12) -join "`n") -ForegroundColor Red }
} else {
  Write-Check $false "audit-packet unit tests require python + evals/test_audit_packet.py"
}

# 3c. Real gitignore behavior via git check-ignore
$ignoreSamples = @(".env", "prod.env", "config.pem", "DOAU_Viz_2026-11.xlsx", "01_raw_drop/x")
$ignoreOk = $true
foreach ($sample in $ignoreSamples) {
  & git -C $root check-ignore -q -- $sample
  if ($LASTEXITCODE -ne 0) { $ignoreOk = $false; Write-Host "  gitignore does not ignore: $sample" -ForegroundColor Yellow }
}
& git -C $root check-ignore -q -- "ponytail/ponytail/benchmarks/.env.example"
if ($LASTEXITCODE -eq 0) { $ignoreOk = $false; Write-Host "  gitignore wrongly ignores .env.example" -ForegroundColor Yellow }
Write-Check $ignoreOk "gitignore effectively ignores secret/DOAU samples and keeps .env.example"

# 4. Push script and gitignore safety invariants
$pushText = Get-HubText "push_to_github.ps1"
if ($null -ne $pushText) {
  Write-Check (-not [regex]::IsMatch($pushText, 'git\s+add\s+(-A|--all|\.(\s|$))')) "push script has no blind git add -A / git add ."
  Write-Check (-not [regex]::IsMatch($pushText, 'git\s+branch\s+-M\s+main')) "push script never renames branch to main"
  Write-Check ($pushText.Contains('DryRun') -and $pushText.Contains('AllowMain') -and $pushText.Contains('AllowSensitive')) "push script supports DryRun / AllowMain / AllowSensitive"
  Write-Check ($pushText.Contains('CONFIRM_PUSH') -and $pushText.Contains('CONFIRM_STAGE') -and $pushText.Contains('GIT_OPTIONAL_LOCKS')) "push script requires confirmations and disables optional index locks"
  Write-Check ($pushText.Contains('Resolve-ExplicitFile') -and $pushText.Contains('PathType Leaf') -and $pushText.Contains('already has staged entries') -and $pushText.Contains('Get-StagedPaths') -and $pushText.Contains('postFindings')) "static check: push script mentions explicit-file/dirty-index/staged-rescan guards"
  Write-Check ($pushText.Contains('Get-StagedEntries') -and $pushText.Contains('Get-GitBlobBytes') -and $pushText.Contains('ReparsePoint') -and $pushText.Contains('ReviewRequired')) "static check: push script scans staged blobs, rejects symlinks and flags binary content"
}
$ignoreText = Get-HubText ".gitignore"
if ($null -ne $ignoreText) {
  Write-Check ($ignoreText.Contains('.env') -and $ignoreText.Contains('DOAU_*') -and $ignoreText.Contains('01_raw_drop/')) "static check: gitignore contains secret and DOAU patterns"
}

# 5. Push script behavior regression tests (temp repo; does not touch hub working tree)
$pushTests = Join-Path $root "agent-runtime\tools\tests\push-to-github.tests.ps1"
if (Test-Path -LiteralPath $pushTests -PathType Leaf) {
  $testOut = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $pushTests 2>&1 | Out-String)
  $testsOk = ($LASTEXITCODE -eq 0)
  Write-Check $testsOk "push script regression tests (temp repo: dry-run, blocks, symlink/gitlink, explicit commit)"
  if (-not $testsOk) { Write-Host (($testOut -split "`r?`n" | Where-Object { $_ -match 'FAIL|Summary' }) -join "`n") -ForegroundColor Red }
} else {
  Write-Check $false "push script regression test file exists"
}

Write-Host ""
if ($script:failed -eq 0) {
  Write-Host "[PASS] Automated eval gate complete (static checks only; project tests must still run separately)" -ForegroundColor Green
  exit 0
}
Write-Host "[FAIL] Eval gate found $($script:failed) problem(s)." -ForegroundColor Red
exit 1
