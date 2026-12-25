$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$runtimeDir = Split-Path -Parent $scriptDir
$hub = Split-Path -Parent $runtimeDir
$openCodeDir = Join-Path $env:USERPROFILE ".config\opencode"
$configPath = Join-Path $openCodeDir "opencode.jsonc"
$globalAgents = Join-Path $openCodeDir "AGENTS.md"
$claudeSkills = Join-Path $env:USERPROFILE ".claude\skills"

$script:failed = 0
$script:warned = 0

function Pass([string]$Message) { Write-Host "[PASS] $Message" -ForegroundColor Green }
function Warn([string]$Message) { Write-Host "[WARN] $Message" -ForegroundColor Yellow; $script:warned++ }
function Fail([string]$Message) { Write-Host "[FAIL] $Message" -ForegroundColor Red; $script:failed++ }

Write-Host "== Hub Doctor ==" -ForegroundColor Cyan

# 1. Hub graph validator
$verify = Join-Path $hub "verify-hub.ps1"
if (Test-Path -LiteralPath $verify) {
  & $verify *> $null
  if ($LASTEXITCODE -eq 0) { Pass "verify-hub.ps1" } else { Fail "verify-hub.ps1 exited $LASTEXITCODE" }
} else { Fail "Missing verify-hub.ps1" }

# 2. Runtime files
$required = @(
  "agent-runtime/README.md",
  "agent-runtime/rules/00-guardrails.md",
  "agent-runtime/rules/01-task-contract.md",
  "agent-runtime/rules/02-change-safety.md",
  "agent-runtime/rules/10-code-style.md",
  "agent-runtime/rules/11-file-creation.md",
  "agent-runtime/rules/12-artifacts.md",
  "agent-runtime/rules/13-testing.md",
  "agent-runtime/rules/14-independent-audit.md",
  "agent-runtime/rules/15-learning-metrics.md",
  "agent-runtime/rules/20-stack-nextjs.md",
  "agent-runtime/rules/21-data-python.md",
  "agent-runtime/rules/30-personalization.md",
  "agent-runtime/rules/40-untrusted-input.md",
  "agent-runtime/skills/hub-router/SKILL.md",
  "agent-runtime/skills/hub-workflow/SKILL.md",
  "agent-runtime/skills/hub-code-rules/SKILL.md",
  "agent-runtime/skills/hub-file-rules/SKILL.md",
  "agent-runtime/skills/hub-memory/SKILL.md",
  "agent-runtime/skills/hub-personalization/SKILL.md",
  "agent-runtime/workflows/feature-build.yaml",
  "agent-runtime/workflows/bug-fix.yaml",
  "agent-runtime/workflows/design-review.yaml",
  "agent-runtime/workflows/data-audit.yaml",
  "agent-runtime/workflows/research-verify.yaml",
  "evals/validate_workflows.py",
  "evals/test_audit_packet.py",
  "agent-runtime/tools/audit-packet.py",
  "agent-runtime/tools/tests/push-to-github.tests.ps1",
  "agent-runtime/orchestrator/router.ps1",
  "agent-runtime/orchestrator/fixtures/routes.json",
  "agent-runtime/templates/plan.md",
  "agent-runtime/templates/handoff.md",
  "agent-runtime/templates/adr.md",
  "agent-runtime/templates/report.md",
  "agent-runtime/templates/editorconfig.template",
  "agent-runtime/templates/gitattributes.template",
  "evals/checklists/agent-workflow.md",
  "evals/templates/handoff.md"
)
foreach ($rel in $required) {
  if (Test-Path -LiteralPath (Join-Path $hub $rel)) { Pass "runtime file: $rel" } else { Fail "missing runtime file: $rel" }
}

# 3. Host config
if (-not (Test-Path -LiteralPath $configPath)) {
  Fail "missing OpenCode config: $configPath"
} else {
  try {
    $cfg = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
    Pass "opencode.jsonc parses as JSON"
    if ($cfg.instructions) {
      foreach ($entry in @($cfg.instructions)) {
        $clean = ($entry -split "\*")[0].TrimEnd("/", "\")
        if (Test-Path -LiteralPath $clean) { Pass "instructions path: $entry" } else { Fail "instructions path missing: $entry" }
      }
    } else { Fail "config has no instructions[]" }

    if ($cfg.skills) {
      foreach ($entry in @($cfg.skills)) {
        if (Test-Path -LiteralPath $entry) { Pass "skills path: $entry" } else { Fail "skills path missing: $entry" }
      }
    } else { Fail "config has no skills[]" }

    if ($cfg.mcp -and $cfg.mcp.servers) {
      Pass "mcp.servers present (V2 shape)"
      $enabled = @($cfg.mcp.servers.PSObject.Properties | Where-Object { -not $_.Value.disabled })
      if ($enabled.Count -ge 1) { Pass "enabled MCP servers: $($enabled.Name -join ', ')" } else { Warn "no enabled MCP servers" }
    } else { Fail "mcp.servers missing (must be V2 shape)" }

    if ($cfg.formatter) { Pass "formatter enabled" } else { Warn "formatter not enabled" }
    if ($cfg.permissions) {
      Pass "permissions configured ($(@($cfg.permissions).Count) rules)"
      $perms = @($cfg.permissions)
      $hasEditAllow = @($perms | Where-Object { $_.action -eq "edit" -and $_.resource -eq "*" -and $_.effect -eq "allow" }).Count -gt 0
      if ($hasEditAllow) { Warn "wildcard edit allow present; static deny rules checked but OpenCode matcher precedence needs a runtime permission test" } else { Pass "no wildcard edit allow rule in host config" }
      $doauDirs = @("01_raw_drop", "02_inputs", "03_audit_check", "04_reports", "99_archive")
      foreach ($d in $doauDirs) {
        $denied = @($perms | Where-Object { $_.action -eq "edit" -and $_.effect -eq "deny" -and $_.resource -like ("*/DOAU/" + $d + "/**") }).Count -gt 0
        if ($denied) { Pass "permission deny edit (anchored /**): DOAU/$d" } else { Fail "missing permission deny edit with /** for DOAU/$d" }
        $genericDenied = @($perms | Where-Object { $_.action -eq "edit" -and $_.effect -eq "deny" -and ($_.resource -like ("*/" + $d + "/**") -or $_.resource -like ($d + "/**")) }).Count -gt 0
        if ($genericDenied) { Pass "permission deny edit generic segment fallback: $d" } else { Fail "missing generic edit deny fallback for $d" }
        $shellAsked = @($perms | Where-Object { $_.action -eq "shell" -and $_.effect -eq "ask" -and ($_.resource -like ("*DOAU/" + $d + "*") -or $_.resource -like ("*" + $d + "*")) }).Count -gt 0
        if ($shellAsked) { Pass "permission ask shell touching DOAU/$d" } else { Fail "missing permission ask shell touching DOAU/$d" }
      }
      $requiredAsks = @("git add .", "git add ./", "git add -A", "git add --all", "git add -u", "git add *", "git add -- *", "git add -- .", "git add :*", "git add :/*", "git add -f *", "git add --force *", "git stage *", "git -C * add *", "git branch -M main", "git branch -m main")
      foreach ($cmd in $requiredAsks) {
        $asked = @($perms | Where-Object { $_.action -eq "shell" -and $_.effect -eq "ask" -and $_.resource -eq $cmd }).Count -gt 0
        if ($asked) { Pass "permission ask shell: $cmd" } else { Fail "missing permission ask shell: $cmd" }
      }
      $pushDenied = @($perms | Where-Object { $_.action -eq "shell" -and $_.effect -eq "deny" -and $_.resource -eq "git push *" }).Count -gt 0
      if ($pushDenied) { Pass "permission deny shell: git push *" } else { Fail "missing permission deny shell: git push *" }
    } else { Warn "no permissions configured" }
  } catch {
    Fail "cannot parse ${configPath}: $($_.Exception.Message)"
  }
}

if (Test-Path -LiteralPath $globalAgents) { Pass "global AGENTS.md pointer exists" } else { Fail "missing global AGENTS.md pointer" }

$agentDir = Join-Path $openCodeDir "agents"
$commandDir = Join-Path $openCodeDir "commands"
$hostTextChecks = @(
  @{ Path = (Join-Path $openCodeDir "AGENTS.md"); Text = "ask the user and wait"; Label = "global AGENTS.md requires clarification before edits" },
  @{ Path = (Join-Path $openCodeDir "AGENTS.md"); Text = "14-independent-audit.md"; Label = "global AGENTS.md references independent audit rule" },
  @{ Path = (Join-Path $agentDir "hub-reviewer.md"); Text = "fresh context"; Label = "hub-reviewer runs in fresh context" },
  @{ Path = (Join-Path $agentDir "hub-reviewer.md"); Text = "human sign-off"; Label = "hub-reviewer enforces human sign-off for high-risk" },
  @{ Path = (Join-Path $agentDir "hub-orchestrator.md"); Text = "ask the user"; Label = "hub-orchestrator clarifies ambiguities" },
  @{ Path = (Join-Path $agentDir "hub-implementer.md"); Text = "task branch"; Label = "hub-implementer works on task branch" },
  @{ Path = (Join-Path $agentDir "hub-data-auditor.md"); Text = "human sign-off"; Label = "hub-data-auditor requires human sign-off" },
  @{ Path = (Join-Path $agentDir "hub-frontend.md"); Text = "clarify"; Label = "hub-frontend clarifies ambiguous briefs" },
  @{ Path = (Join-Path $agentDir "hub-researcher.md"); Text = "ask the user"; Label = "hub-researcher asks when claims/scope are ambiguous" },
  @{ Path = (Join-Path $commandDir "hub-plan.md"); Text = "STOP"; Label = "hub-plan stops on missing contract info" },
  @{ Path = (Join-Path $commandDir "hub-build.md"); Text = "fresh context"; Label = "hub-build requires fresh-context review" },
  @{ Path = (Join-Path $commandDir "hub-review.md"); Text = "fresh"; Label = "hub-review requests fresh-context audit" },
  @{ Path = (Join-Path $commandDir "hub-review.md"); Text = "audit-packet.py"; Label = "hub-review uses token-budgeted audit-packet.py" },
  @{ Path = (Join-Path $commandDir "hub-review.md"); Text = "1200 tokens"; Label = "hub-review caps reviewer output" },
  @{ Path = (Join-Path $commandDir "hub-review-deep.md"); Text = "deep"; Label = "hub-review-deep command exists for deep audits" },
  @{ Path = (Join-Path $agentDir "hub-reviewer.md"); Text = "1200 tokens"; Label = "hub-reviewer enforces compact output cap" },
  @{ Path = (Join-Path $commandDir "hub-audit.md"); Text = "human sign-off"; Label = "hub-audit requires human sign-off" },
  @{ Path = (Join-Path $commandDir "hub-handoff.md"); Text = "file:line"; Label = "hub-handoff requires file:line evidence" },
  @{ Path = (Join-Path $commandDir "hub-route.md"); Text = "ask the user"; Label = "hub-route asks when contract is ambiguous" }
)
foreach ($c in $hostTextChecks) {
  if (-not (Test-Path -LiteralPath $c.Path)) { Fail "missing host file: $($c.Path)"; continue }
  if (Select-String -LiteralPath $c.Path -Pattern $c.Text -SimpleMatch -Quiet -Encoding UTF8) { Pass $c.Label } else { Fail "host check: $($c.Label) [$($c.Path)]" }
}

# 4. Agents and commands
$agents = @("hub-orchestrator.md", "hub-reviewer.md", "hub-data-auditor.md", "hub-researcher.md", "hub-frontend.md", "hub-implementer.md")
$commands = @("hub-route.md", "hub-plan.md", "hub-build.md", "hub-review.md", "hub-review-deep.md", "hub-audit.md", "hub-handoff.md", "hub-me.md", "hub-remember.md")
foreach ($a in $agents) {
  if (Test-Path -LiteralPath (Join-Path $agentDir $a)) { Pass "agent: $a" } else { Fail "missing agent: $a" }
}
foreach ($c in $commands) {
  if (Test-Path -LiteralPath (Join-Path $commandDir $c)) { Pass "command: $c" } else { Fail "missing command: $c" }
}

# 5. Stale path check
$staleFiles = @(
  (Join-Path $hub "AGENTS.md"),
  (Join-Path $hub "agent-memory\global\user-preferences.md"),
  (Join-Path $env:USERPROFILE ".claude\CLAUDE.md")
)
foreach ($f in $staleFiles) {
  if (Test-Path -LiteralPath $f) {
    $hits = Select-String -LiteralPath $f -Pattern "minhnq", "skills and tool" -SimpleMatch -ErrorAction SilentlyContinue
    if ($hits) { Fail "stale path in $($f): $($hits[0].Line.Trim())" } else { Pass "no stale path in $f" }
  }
}

# 5b. Push script / gitignore guardrail invariants
$pushScript = Join-Path $hub "push_to_github.ps1"
if (Test-Path -LiteralPath $pushScript) {
  $pushText = Get-Content -LiteralPath $pushScript -Raw -Encoding UTF8
  if ([regex]::IsMatch($pushText, 'git\s+add\s+(-A|--all|\.(\s|$))')) { Fail "push script still has blind staging (git add -A / git add .)" } else { Pass "push script has no blind git add -A / git add ." }
  if ([regex]::IsMatch($pushText, 'git\s+branch\s+-M\s+main')) { Fail "push script still renames branch to main" } else { Pass "push script never renames branch to main" }
  if ($pushText.Contains("AllowMain") -and $pushText.Contains("DryRun") -and $pushText.Contains("AllowSensitive")) { Pass "push script supports DryRun/AllowMain/AllowSensitive" } else { Fail "push script missing safety switches" }
  if ($pushText.Contains("CONFIRM_PUSH") -and $pushText.Contains("CONFIRM_STAGE") -and $pushText.Contains("GIT_OPTIONAL_LOCKS")) { Pass "push script requires confirmations and disables optional index locks" } else { Fail "push script missing confirmations/GIT_OPTIONAL_LOCKS" }
  if ($pushText.Contains("Resolve-ExplicitFile") -and $pushText.Contains("PathType Leaf") -and $pushText.Contains("already has staged entries") -and $pushText.Contains("Get-StagedPaths")) { Pass "push script rejects non-leaf paths, dirty index and re-scans staged set" } else { Fail "push script missing explicit-file/dirty-index/staged-rescan guards" }
  if ($pushText.Contains("Get-StagedEntries") -and $pushText.Contains("Get-GitBlobBytes") -and $pushText.Contains("ReparsePoint") -and $pushText.Contains("ReviewRequired")) { Pass "push script scans staged blobs, rejects symlinks and flags binary content" } else { Fail "push script missing staged-blob/symlink/binary guards" }
  if ($pushText.Contains("gitlink")) { Pass "push script documents gitlink block policy" } else { Fail "push script missing gitlink block policy" }
} else { Fail "missing push_to_github.ps1" }
$gitignorePath = Join-Path $hub ".gitignore"
if (Test-Path -LiteralPath $gitignorePath) {
  $giText = Get-Content -LiteralPath $gitignorePath -Raw -Encoding UTF8
  if ($giText.Contains(".env") -and $giText.Contains("*.env") -and $giText.Contains("DOAU_*") -and $giText.Contains("01_raw_drop/") -and $giText.Contains("*.ppk")) { Pass "root .gitignore covers secrets and DOAU data" } else { Fail "root .gitignore missing secret/DOAU patterns" }
  $giOk = $true
  foreach ($sample in @(".env", ".env-prod", "prod.env", "putty.ppk", "config.pem", "DOAU_Viz_2026-11.xlsx", "01_raw_drop/x")) {
    & git -C $hub check-ignore -q -- $sample
    if ($LASTEXITCODE -ne 0) { $giOk = $false }
  }
  & git -C $hub check-ignore -q -- "ponytail/ponytail/benchmarks/.env.example"
  if ($LASTEXITCODE -eq 0) { $giOk = $false }
  if ($giOk) { Pass "gitignore behavior verified with git check-ignore samples" } else { Fail "gitignore behavior check failed for secret/DOAU samples" }
} else { Fail "missing root .gitignore" }

# 6. Router fixtures
$router = Join-Path $hub "agent-runtime\orchestrator\router.ps1"
$fixtures = Join-Path $hub "agent-runtime\orchestrator\fixtures\routes.json"
if ((Test-Path -LiteralPath $router) -and (Test-Path -LiteralPath $fixtures)) {
  try {
    $cases = Get-Content -LiteralPath $fixtures -Raw -Encoding UTF8 | ConvertFrom-Json
    $bad = 0
    foreach ($case in $cases) {
      $raw = & $router -InputText $case.input 2>$null | Out-String
      $res = $raw | ConvertFrom-Json
      if ($case.ambiguous) {
        if (-not $res.needs_clarification) { $bad++; Write-Host "  fixture expected clarification: $($case.input)" }
      } elseif ($case.expected -and ($res.route -ne $case.expected)) {
        $bad++
        Write-Host "  fixture mismatch: '$($case.input)' expected=$($case.expected) got=$($res.route)"
      }
    }
    if ($bad -eq 0) { Pass "router fixtures: $($cases.Count) cases" } else { Fail "router fixtures: $bad/$($cases.Count) failed" }
  } catch { Fail "router fixtures error: $($_.Exception.Message)" }
} else { Warn "router or fixtures missing; skipped router tests" }

# 7. Broken junctions in ~/.claude/skills (informational)
if (Test-Path -LiteralPath $claudeSkills) {
  $broken = 0; $total = 0
  Get-ChildItem -LiteralPath $claudeSkills -Force -ErrorAction SilentlyContinue | ForEach-Object {
    $total++
    try { $null = Get-ChildItem -LiteralPath $_.FullName -Force -ErrorAction Stop } catch { $broken++ }
  }
  if ($broken -eq 0) { Pass "no broken entries in ~/.claude/skills ($total entries)" }
  else { Warn "$broken/$total broken entries in ~/.claude/skills (see O0.3 cleanup)" }
}

# 8. Project map workspace hints
$map = Join-Path $hub "agent-memory\project-map.json"
if (Test-Path -LiteralPath $map) {
  try {
    $m = Get-Content -LiteralPath $map -Raw -Encoding UTF8 | ConvertFrom-Json
    $without = @($m.projects.PSObject.Properties | Where-Object { -not $_.Value.workspace })
    if ($without.Count -eq 0) { Pass "project-map: every project has workspace" } else { Warn "project-map: $($without.Count) project(s) lack workspace" }
  } catch { Warn "project-map.json parse failed: $($_.Exception.Message)" }
}

Write-Host ""
Write-Host "Summary: failed=$($script:failed) warnings=$($script:warned)" -ForegroundColor Cyan
if ($script:failed -gt 0) { exit 1 } else { exit 0 }
