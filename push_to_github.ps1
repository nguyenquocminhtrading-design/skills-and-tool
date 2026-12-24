param(
  [switch]$DryRun,
  [switch]$NoPush,
  [switch]$AllowMain,
  [switch]$AllowSensitive,
  [string[]]$Paths
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $root
$rootFull = [System.IO.Path]::GetFullPath($root).TrimEnd('\')

$repoName = Split-Path -Leaf $root
$repoUrl = $repoName -replace ' ', '-'
$expectedOrigin = "https://github.com/nguyenquocminhtrading-design/$repoUrl.git"

Write-Host ""
Write-Host "== Push skills-and-tool to GitHub (safe mode) ==" -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath (Join-Path $root ".git"))) {
  throw "Not a git repository: $root"
}
& git rev-parse --is-inside-work-tree *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Current directory is not inside a git work tree."
}

function Get-CurrentBranch {
  $name = (& git rev-parse --abbrev-ref HEAD).Trim()
  if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($name)) { throw "Cannot determine current branch." }
  return $name
}

function ConvertTo-RepoRelative([string]$Value) {
  $v = $Value.Trim().Replace('\', '/')
  if ($v.StartsWith('./')) { $v = $v.Substring(2) }
  if ([System.IO.Path]::IsPathRooted($Value)) {
    $full = [System.IO.Path]::GetFullPath($Value)
    $prefix = $rootFull + '\'
    if (-not $full.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
      throw "Path is outside the repository: $Value"
    }
    $v = $full.Substring($prefix.Length).Replace('\', '/')
  }
  if ([string]::IsNullOrWhiteSpace($v)) { throw "Empty path is not allowed." }
  if ($v -match '(^|/)\.\.(/|$)') { throw "Parent traversal is not allowed: $Value" }
  return $v
}

function Get-ChangedPaths {
  $lines = @(& git -c core.quotepath=false status --porcelain --untracked-files=all)
  if ($LASTEXITCODE -ne 0) { throw "git status failed" }
  $list = New-Object System.Collections.ArrayList
  foreach ($line in $lines) {
    if ($line.Length -lt 4) { continue }
    $raw = $line.Substring(3).Trim()
    if ($raw -match ' -> ') { $raw = @($raw -split ' -> ')[-1].Trim() }
    if ($raw.StartsWith('"') -and $raw.EndsWith('"') -and $raw.Length -ge 2) {
      $raw = $raw.Substring(1, $raw.Length - 2).Replace('\"', '"').Replace('\\', '\')
    }
    if ([string]::IsNullOrWhiteSpace($raw)) { continue }
    $rel = ConvertTo-RepoRelative $raw
    if (-not $list.Contains($rel)) { [void]$list.Add($rel) }
  }
  return @($list)
}

function Get-SensitiveFindings([string[]]$RelativePaths) {
  $findings = New-Object System.Collections.ArrayList
  $protectedRe = '(^|/)(01_raw_drop|02_inputs|03_audit_check|04_reports|99_archive)(/|$)'
  $textExt = '\.(txt|md|json|jsonc|ya?ml|ps1|psm1|bat|cmd|py|js|jsx|ts|tsx|html?|css|scss|csv|ini|toml|xml|cfg|conf|env|example)$'
  $contentPatterns = @(
    @{ Cat = 'Secret'; Name = 'private-key'; Re = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
    @{ Cat = 'Secret'; Name = 'aws-access-key'; Re = 'AKIA[0-9A-Z]{16}' },
    @{ Cat = 'Secret'; Name = 'github-token'; Re = 'gh[pousr]_[A-Za-z0-9_]{20,}' },
    @{ Cat = 'Secret'; Name = 'api-key'; Re = 'sk-[A-Za-z0-9_-]{20,}' },
    @{ Cat = 'Secret'; Name = 'slack-token'; Re = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
    @{ Cat = 'Secret'; Name = 'credential-assignment'; Re = '(?i)(password|passwd|secret|api[_-]?key|token)\s*[:=]\s*["''][^"'']{8,}["'']' },
    @{ Cat = 'PII'; Name = 'email'; Re = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' },
    @{ Cat = 'PII'; Name = 'vn-phone'; Re = '(?<!\d)(0\d{9}|\+84\d{9,10})(?!\d)' }
  )
  foreach ($rel in $RelativePaths) {
    $base = Split-Path -Leaf $rel
    $lower = $rel.ToLowerInvariant()
    $cat = $null
    if (($base -match '^\.env(\.|$)' -and $base -notmatch '\.env\.example$') -or $lower -match '\.(pem|key|p12|pfx)$' -or $lower -match '(^|/)id_rsa' -or $lower -match '(^|/)(credentials?|secrets?)(\.|$)') {
      [void]$findings.Add([pscustomobject]@{ Category = 'SensitivePath'; Path = $rel; Detail = 'secret/credential file name' })
      continue
    }
    if ($lower -match $protectedRe -or $lower -match '(^|/)extracted_data\.json$' -or $base -match '(?i)^DOAU[_-]' -or $lower -match '\.(xlsx|xlsm)$') {
      [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $rel; Detail = 'protected data path or spreadsheet filename' })
      continue
    }
    $full = Join-Path $root ($rel -replace '/', '\')
    if (Test-Path -LiteralPath $full -PathType Leaf) {
      $item = Get-Item -LiteralPath $full
      if ($lower -match '\.csv$' -and ($item.Length -gt 1MB -or $base -match '(?i)(doau|aging|ledger|revenue|sales|balance|profit|cash|inventory)')) {
        [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $rel; Detail = 'financial-looking CSV' })
      }
      if ($item.Length -le 2MB -and ($lower -match $textExt)) {
        $text = [System.IO.File]::ReadAllText($full)
        foreach ($p in $contentPatterns) {
          if ([regex]::IsMatch($text, $p.Re)) {
            [void]$findings.Add([pscustomobject]@{ Category = $p.Cat; Path = $rel; Detail = $p.Name })
          }
        }
      }
    }
  }
  return @($findings)
}

function Show-Findings([object[]]$Findings) {
  if ($null -eq $Findings -or $Findings.Count -eq 0) {
    Write-Host "  [OK] No sensitive content found in candidate files." -ForegroundColor Green
    return
  }
  Write-Host "  [BLOCK] Sensitive findings: $($Findings.Count)" -ForegroundColor Red
  foreach ($f in $Findings) {
    Write-Host "    - [$($f.Category)] $($f.Path) ($($f.Detail))" -ForegroundColor Yellow
  }
}

$branch = Get-CurrentBranch
$onMain = ($branch -eq 'main' -or $branch -eq 'master')
Write-Host "Branch: $branch" -ForegroundColor Cyan

$candidates = @()
if ($Paths -and $Paths.Count -gt 0) {
  $candidates = @($Paths | ForEach-Object { ConvertTo-RepoRelative $_ } | Select-Object -Unique)
} else {
  $candidates = @(Get-ChangedPaths)
}

$gitlinkLines = @(& git ls-files -s | Where-Object { $_ -match '^160000\s' })
if ($gitlinkLines.Count -gt 0) {
  Write-Host "[WARN] $($gitlinkLines.Count) gitlink entries exist; they are not flattened automatically." -ForegroundColor Yellow
}

Write-Host "Candidate files: $($candidates.Count)" -ForegroundColor Cyan
foreach ($c in $candidates) { Write-Host "  - $c" }

$findings = @(Get-SensitiveFindings $candidates)
Show-Findings $findings

if ($DryRun) {
  Write-Host "[DRYRUN] git status:" -ForegroundColor Yellow
  & git status --short
  Write-Host "[DRYRUN] No stage, no commit, no push, and no index/working-tree changes were made." -ForegroundColor Yellow
  if ($onMain) { Write-Host "[DRYRUN] NOTE: non-dry-run would refuse to operate on '$branch' without -AllowMain." -ForegroundColor Yellow }
  exit 0
}

if ($onMain -and -not $AllowMain) {
  throw "Refusing to commit/push on '$branch'. Create a task branch (for example: git switch -c feature/<slug>) or pass -AllowMain with explicit confirmation."
}
if ($branch -eq 'HEAD') {
  throw "Detached HEAD is not allowed. Checkout a task branch first."
}

if ($candidates.Count -eq 0) {
  Write-Host "[INFO] No changed files. Nothing to commit or push." -ForegroundColor Yellow
  exit 0
}

if ($findings.Count -gt 0) {
  if (-not $AllowSensitive) {
    throw "Sensitive content detected; staging/commit/push blocked. Remove the sensitive files or review and re-run with -AllowSensitive."
  }
  if ($env:CONFIRM_SENSITIVE -ne "yes") {
    $ans = Read-Host "Sensitive content will be included. Type 'yes, include sensitive' to continue"
    if ($ans -ne "yes, include sensitive") {
      Write-Host "Aborted (nothing staged)." -ForegroundColor Yellow
      exit 1
    }
  }
}

if ($env:CONFIRM_STAGE -ne "yes") {
  $ans = Read-Host "Stage these $($candidates.Count) explicit paths? Type yes to continue"
  if ($ans -ne "yes") {
    Write-Host "Aborted (nothing staged)." -ForegroundColor Yellow
    exit 1
  }
}

$stageArgs = @('add', '--') + $candidates
& git @stageArgs
if ($LASTEXITCODE -ne 0) { throw "git add failed for explicit paths." }

& git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
  Write-Host "[INFO] Nothing staged after add. Nothing to commit or push." -ForegroundColor Yellow
  exit 0
}

Write-Host "[STAGED] git diff --cached --stat:" -ForegroundColor Cyan
& git diff --cached --stat

$stagedGitlinks = @(& git diff --cached --raw | Where-Object { $_ -match '^:160000\s' })
if ($stagedGitlinks.Count -gt 0) {
  throw "Staged gitlink entries detected; resolve them manually before committing."
}

if (-not [string]::IsNullOrWhiteSpace($env:COMMIT_MSG)) {
  $msg = $env:COMMIT_MSG
} else {
  $msg = Read-Host "Commit message (blank = 'update')"
}
if ([string]::IsNullOrWhiteSpace($msg)) { $msg = "update" }

Write-Host "[COMMIT] Creating commit..." -ForegroundColor Cyan
& git commit -m $msg
if ($LASTEXITCODE -ne 0) { throw "git commit failed" }

if ($NoPush) {
  Write-Host "[NO-PUSH] Committed locally on '$branch'; not pushed." -ForegroundColor Yellow
  exit 0
}

if ($onMain) {
  if ($env:CONFIRM_MAIN_PUSH -ne "yes") {
    $ans = Read-Host "Push directly to '$branch'? Type yes to confirm this explicit main push"
    if ($ans -ne "yes") {
      Write-Host "Committed locally, NOT pushed." -ForegroundColor Yellow
      exit 1
    }
  }
}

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
  $ans = Read-Host "Push branch '$branch' to origin now? Type yes to continue"
  if ($ans -ne "yes") {
    Write-Host "Committed locally, NOT pushed." -ForegroundColor Yellow
    exit 1
  }
}

Write-Host "[PUSH] git push -u origin $branch" -ForegroundColor Cyan
& git push -u origin $branch
if ($LASTEXITCODE -ne 0) { throw "git push failed" }

Write-Host "[PASS] Branch '$branch' pushed to origin." -ForegroundColor Green
exit 0
