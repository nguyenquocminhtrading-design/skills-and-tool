param(
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $root

$repoName = Split-Path -Leaf $root
$repoUrl = $repoName -replace ' ', '-'
$expectedOrigin = "https://github.com/nguyenquocminhtrading-design/$repoUrl.git"

Write-Host ""
Write-Host "== Push skills-and-tool to GitHub ==" -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath (Join-Path $root ".git"))) {
  throw "Not a git repository: $root"
}
& git rev-parse --is-inside-work-tree *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Current directory is not inside a git work tree."
}

if (-not [string]::IsNullOrWhiteSpace($env:COMMIT_MSG)) {
  $msg = $env:COMMIT_MSG
} else {
  $msg = Read-Host "Commit message (blank = 'update')"
}
if ([string]::IsNullOrWhiteSpace($msg)) { $msg = "update" }

$temp = Join-Path ([IO.Path]::GetTempPath()) ("skills-and-tool-flat-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temp -Force | Out-Null

$moved = New-Object System.Collections.ArrayList

try {
  Write-Host "[1/5] Detecting gitlinks and nested repositories..." -ForegroundColor Cyan
  $indexLines = @(& git ls-files -s)
  if ($LASTEXITCODE -ne 0) { throw "git ls-files -s failed" }

  foreach ($line in $indexLines) {
    if ($line -match '^160000\s+\S+\s+\d+\t(.+)$') {
      $rel = $Matches[1].Trim()
      Write-Host "  flatten gitlink: $rel"
      & git rm --cached -f -- $rel *> $null
      if ($LASTEXITCODE -ne 0) { throw "git rm --cached failed for $rel" }

      $relWin = $rel -replace '/', '\'
      $gitPath = Join-Path (Join-Path $root $relWin) ".git"
      if (Test-Path -LiteralPath $gitPath) {
        $safe = ($rel -replace '[\\/:*?"<>|]', '_')
        $dest = Join-Path $temp ("nested-git-" + $safe)
        Move-Item -LiteralPath $gitPath -Destination $dest -Force
        [void]$moved.Add([pscustomobject]@{ Target = $gitPath; Source = $dest; Rel = $rel })
        Write-Host "  temporarily moved metadata of: $rel"
      }
    }
  }

  Write-Host "[2/5] Staging all source files..." -ForegroundColor Cyan
  & git add -A
  if ($LASTEXITCODE -ne 0) { throw "git add -A failed" }
}
finally {
  Write-Host "[3/5] Restoring nested .git metadata..." -ForegroundColor Cyan
  foreach ($m in $moved) {
    if (Test-Path -LiteralPath $m.Source) {
      $parent = Split-Path -Parent $m.Target
      if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
      }
      Move-Item -LiteralPath $m.Source -Destination $m.Target -Force
    }
  }
  if (Test-Path -LiteralPath $temp) {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
  }
}

if ($DryRun) {
  Write-Host "[DRYRUN] Staged changes (git status):" -ForegroundColor Yellow
  & git status --short
  exit 0
}

$hasStaged = $false
& git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { $hasStaged = $true }

if ($hasStaged) {
  Write-Host "[4/5] Committing..." -ForegroundColor Cyan
  & git commit -m $msg
  if ($LASTEXITCODE -ne 0) { throw "git commit failed" }
} else {
  Write-Host "[INFO] No new changes. Using current commit." -ForegroundColor Yellow
}

Write-Host "[5/5] Syncing branch and pushing to origin..." -ForegroundColor Cyan
& git branch -M main
if ($LASTEXITCODE -ne 0) { throw "git branch -M main failed" }

$currentOrigin = $null
& git remote get-url origin *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "[INFO] No origin yet. Creating GitHub repo..." -ForegroundColor Yellow
  $gh = Get-Command gh -ErrorAction SilentlyContinue
  if ($gh) {
    & gh repo create $repoUrl --private --source=. --remote=origin
    if ($LASTEXITCODE -ne 0) { throw "gh repo create failed" }
  } else {
    & git remote add origin $expectedOrigin
    if ($LASTEXITCODE -ne 0) { throw "git remote add origin failed" }
  }
} else {
  $currentOrigin = (& git remote get-url origin).Trim()
}

if ($currentOrigin -and ($currentOrigin -ne $expectedOrigin)) {
  Write-Host "[WARN] Current origin: $currentOrigin" -ForegroundColor Yellow
  if ($env:CONFIRM_REMOTE -ne "yes") {
    throw "Origin differs from expected ($expectedOrigin). Re-run with CONFIRM_REMOTE=yes to change it."
  }
  & git remote set-url origin $expectedOrigin
  if ($LASTEXITCODE -ne 0) { throw "git remote set-url failed" }
}

if ($env:CONFIRM_PUSH -ne "yes") {
  $answer = Read-Host "Push to origin/main now? Type yes to continue"
  if ($answer -ne "yes") {
    Write-Host "Aborted (not pushed)." -ForegroundColor Yellow
    exit 1
  }
}

& git push -u origin main
if ($LASTEXITCODE -ne 0) { throw "git push failed" }

Write-Host "[PASS] Source pushed to GitHub." -ForegroundColor Green
exit 0
