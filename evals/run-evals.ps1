$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$verifyScript = Join-Path $root "verify-hub.ps1"

if (-not (Test-Path -LiteralPath $verifyScript)) {
  Write-Error "Missing hub validator: $verifyScript"
  exit 1
}

& $verifyScript
if ($LASTEXITCODE -ne 0) {
  Write-Error "Hub graph validation failed."
  exit $LASTEXITCODE
}

$requiredChecklists = @(
  "code-quality.md",
  "ui-design.md",
  "api-design.md",
  "performance.md",
  "financial-audit.md"
)

$checklistRoot = Join-Path $root "evals\checklists"
foreach ($checklist in $requiredChecklists) {
  $path = Join-Path $checklistRoot $checklist
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
    Write-Error "Missing eval checklist: $checklist"
    exit 1
  }
}

Write-Host "[PASS] Automated eval gate complete" -ForegroundColor Green
exit 0
