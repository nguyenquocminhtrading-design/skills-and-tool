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
  "agent-runtime/rules/10-code-style.md",
  "agent-runtime/rules/11-file-creation.md",
  "agent-runtime/rules/12-artifacts.md",
  "agent-runtime/rules/13-testing.md",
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
  "agent-runtime/orchestrator/router.ps1",
  "agent-runtime/orchestrator/fixtures/routes.json",
  "agent-runtime/templates/plan.md",
  "agent-runtime/templates/handoff.md",
  "agent-runtime/templates/adr.md",
  "agent-runtime/templates/report.md",
  "agent-runtime/templates/editorconfig.template",
  "agent-runtime/templates/gitattributes.template",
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
    if ($cfg.permissions) { Pass "permissions configured ($(@($cfg.permissions).Count) rules)" } else { Warn "no permissions configured" }
  } catch {
    Fail "cannot parse ${configPath}: $($_.Exception.Message)"
  }
}

if (Test-Path -LiteralPath $globalAgents) { Pass "global AGENTS.md pointer exists" } else { Fail "missing global AGENTS.md pointer" }

# 4. Agents and commands
$agentDir = Join-Path $openCodeDir "agents"
$commandDir = Join-Path $openCodeDir "commands"
$agents = @("hub-orchestrator.md", "hub-reviewer.md", "hub-data-auditor.md", "hub-researcher.md", "hub-frontend.md", "hub-implementer.md")
$commands = @("hub-route.md", "hub-plan.md", "hub-build.md", "hub-review.md", "hub-audit.md", "hub-handoff.md", "hub-me.md", "hub-remember.md")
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
