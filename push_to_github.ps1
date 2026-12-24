param(
  [switch]$DryRun,
  [switch]$NoPush,
  [switch]$AllowMain,
  [switch]$AllowSensitive,
  [string[]]$Paths
)

$ErrorActionPreference = "Stop"
$env:GIT_OPTIONAL_LOCKS = "0"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $root
$rootFull = [System.IO.Path]::GetFullPath($root).TrimEnd('\')
$rootPrefix = $rootFull + '\'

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

function Normalize-GitPath([string]$Value) {
  $v = $Value.Trim().Replace('\', '/')
  if ($v.StartsWith('./')) { $v = $v.Substring(2) }
  if ([string]::IsNullOrWhiteSpace($v) -or $v -eq '.' -or $v -match '(^|/)\.\.(/|$)') {
    throw "Unsafe git path: $Value"
  }
  return $v
}

function Resolve-ExplicitFile([string]$Value) {
  if ([string]::IsNullOrWhiteSpace($Value)) { throw "Empty -Paths value is not allowed." }
  if ($Value -match '[\*\?\[\]]') { throw "Wildcard/pathspec is not allowed in -Paths: $Value" }
  if ($Value.Trim().StartsWith(':')) { throw "Pathspec magic is not allowed in -Paths: $Value" }
  $full = $null
  if ([System.IO.Path]::IsPathRooted($Value)) {
    $full = [System.IO.Path]::GetFullPath($Value)
  } else {
    $full = [System.IO.Path]::GetFullPath((Join-Path $rootFull ($Value.Trim().Replace('/', '\'))))
  }
  if (-not $full.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    if ($full.TrimEnd('\') -eq $rootFull) {
      throw "Path must be an existing file inside the repository (directories, '.', globs are rejected): $Value"
    }
    throw "Path is outside the repository: $Value"
  }
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
    throw "Path must be an existing file inside the repository (directories, '.', globs are rejected): $Value"
  }
  return $full.Substring($rootPrefix.Length).Replace('\', '/')
}

function Get-ChangedPaths {
  $raw = (& git -c core.quotepath=false -c core.autocrlf=false status --porcelain=v1 -z --untracked-files=all | Out-String)
  if ($LASTEXITCODE -ne 0) { throw "git status failed" }
  $parts = $raw -split [char]0
  $list = New-Object System.Collections.ArrayList
  for ($i = 0; $i -lt $parts.Count; $i++) {
    $entry = $parts[$i]
    if ($null -eq $entry) { continue }
    $entry = $entry.TrimEnd("`r", "`n")
    if ($entry.Length -lt 4) { continue }
    $xy = $entry.Substring(0, 2)
    $path = $entry.Substring(3).TrimEnd("`r", "`n")
    if ([string]::IsNullOrWhiteSpace($path)) { continue }
    $rel = Normalize-GitPath $path
    if (-not $list.Contains($rel)) { [void]$list.Add($rel) }
    if (($xy.StartsWith('R') -or $xy.StartsWith('C')) -and ($i + 1) -lt $parts.Count) {
      $i++
      $oldRel = $parts[$i]
      if ($oldRel) { $oldRel = $oldRel.TrimEnd("`r", "`n") }
      if (-not [string]::IsNullOrWhiteSpace($oldRel)) {
        $oldNorm = Normalize-GitPath $oldRel
        if ($xy.StartsWith('R') -and -not $list.Contains($oldNorm)) { [void]$list.Add($oldNorm) }
      }
    }
  }
  return @($list)
}

function Get-StagedPaths {
  $raw = (& git -c core.quotepath=false -c core.autocrlf=false diff --cached --name-only -z | Out-String)
  if ($LASTEXITCODE -ne 0) { throw "git diff --cached failed" }
  return @($raw -split [char]0 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.TrimEnd("`r", "`n").Replace('\', '/') })
}

function Get-GitlinkEntries {
  return @(& git ls-files -s | Where-Object { $_ -match '^160000\s' })
}

function Get-SensitiveFindings([string[]]$RelativePaths) {
  $findings = New-Object System.Collections.ArrayList
  $protectedRe = '(^|/)(01_raw_drop|02_inputs|03_audit_check|04_reports|99_archive)(/|$)'
  $maxScanBytes = 5MB
  $contentPatterns = @(
    @{ Cat = 'Secret'; Name = 'private-key'; Re = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
    @{ Cat = 'Secret'; Name = 'aws-access-key'; Re = 'AKIA[0-9A-Z]{16}' },
    @{ Cat = 'Secret'; Name = 'github-token'; Re = 'gh[pousr]_[A-Za-z0-9_]{20,}' },
    @{ Cat = 'Secret'; Name = 'api-key'; Re = 'sk-[A-Za-z0-9_-]{20,}' },
    @{ Cat = 'Secret'; Name = 'slack-token'; Re = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
    @{ Cat = 'Secret'; Name = 'credential-assignment'; Re = '(?i)\b(password|passwd|pwd|secret|api[_-]?key|access[_-]?token|auth[_-]?token|client[_-]?secret|token)\b\s*[:=]\s*["'']?[^\s"'']{8,}' },
    @{ Cat = 'PII'; Name = 'email'; Re = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' },
    @{ Cat = 'PII'; Name = 'vn-phone'; Re = '(?<!\d)(0\d{9}|\+84\d{9,10})(?!\d)' }
  )
  foreach ($rel in $RelativePaths) {
    $base = Split-Path -Leaf $rel
    $lower = $rel.ToLowerInvariant()
    if (($base -match '^\.env(\.|$)' -and $base -notmatch '\.env\.example$') -or $lower -match '\.(pem|key|p12|pfx)$' -or $lower -match '(^|/)id_rsa' -or $lower -match '(^|/)(credentials?|secrets?)(\.|$)') {
      [void]$findings.Add([pscustomobject]@{ Category = 'SensitivePath'; Path = $rel; Detail = 'secret/credential file name' })
      continue
    }
    if ($lower -match $protectedRe -or $lower -match '(^|/)extracted_data\.json$' -or $base -match '(?i)^DOAU[_-]' -or $lower -match '\.(xlsx|xlsm)$') {
      [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $rel; Detail = 'protected data path or spreadsheet filename' })
      continue
    }
    $full = Join-Path $root ($rel -replace '/', '\')
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    $item = Get-Item -LiteralPath $full
    if ($lower -match '\.csv$' -and ($item.Length -gt 1MB -or $base -match '(?i)(doau|aging|ledger|revenue|sales|balance|profit|cash|inventory)')) {
      [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $rel; Detail = 'financial-looking CSV' })
    }
    if ($item.Length -gt $maxScanBytes) {
      [void]$findings.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $rel; Detail = 'file larger than 5 MB was not content-scanned' })
      continue
    }
    $bytes = [System.IO.File]::ReadAllBytes($full)
    $probeLen = [Math]::Min($bytes.Length, 8192)
    $isBinary = $false
    for ($bi = 0; $bi -lt $probeLen; $bi++) { if ($bytes[$bi] -eq 0) { $isBinary = $true; break } }
    if ($isBinary) { continue }
    $text = $null
    try { $text = [System.Text.Encoding]::UTF8.GetString($bytes) } catch { $text = $null }
    if ($null -eq $text) { continue }
    foreach ($p in $contentPatterns) {
      if ([regex]::IsMatch($text, $p.Re)) {
        [void]$findings.Add([pscustomobject]@{ Category = $p.Cat; Path = $rel; Detail = $p.Name })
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

function Confirm-SensitiveOverride {
  if ($env:CONFIRM_SENSITIVE -eq "yes") { return $true }
  $ans = Read-Host "Sensitive content will be included. Type 'yes, include sensitive' to continue"
  return ($ans -eq "yes, include sensitive")
}

function Unstage-Candidates([string[]]$Candidates) {
  if ($Candidates -and $Candidates.Count -gt 0) {
    $resetArgs = @('reset', '-q', '--') + $Candidates
    & git @resetArgs *> $null
  }
}

$branch = Get-CurrentBranch
$onMain = ($branch -eq 'main' -or $branch -eq 'master')
Write-Host "Branch: $branch" -ForegroundColor Cyan

$gitlinkEntries = @(Get-GitlinkEntries)
$preStaged = @(Get-StagedPaths)

if ($Paths -and $Paths.Count -gt 0) {
  $candidates = @($Paths | ForEach-Object { Resolve-ExplicitFile $_ } | Select-Object -Unique)
} else {
  $candidates = @(Get-ChangedPaths)
}

if ($DryRun) {
  Write-Host "[DRYRUN] Tracked gitlinks: $($gitlinkEntries.Count)" -ForegroundColor Yellow
  if ($gitlinkEntries.Count -gt 0) { Write-Host "[DRYRUN] NOTE: non-dry-run would refuse while tracked gitlink entries exist." -ForegroundColor Yellow }
  if ($preStaged.Count -gt 0) {
    Write-Host "[DRYRUN] Pre-staged index entries: $($preStaged.Count) (non-dry-run would refuse a dirty index)" -ForegroundColor Yellow
    foreach ($s in $preStaged) { Write-Host "  staged: $s" -ForegroundColor Yellow }
    foreach ($s in $preStaged) { if ($candidates -notcontains $s) { $candidates += $s } }
  }
  foreach ($c in $candidates) {
    $fullC = Join-Path $root ($c -replace '/', '\')
    if (Test-Path -LiteralPath $fullC -PathType Container) { Write-Host "[DRYRUN] WARNING directory candidate (refused when staging): $c" -ForegroundColor Yellow }
  }
  Write-Host "Candidate files: $($candidates.Count)" -ForegroundColor Cyan
  foreach ($c in $candidates) { Write-Host "  - $c" }
  $findings = @(Get-SensitiveFindings $candidates)
  Show-Findings $findings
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
if ($gitlinkEntries.Count -gt 0) {
  throw "Tracked gitlink/nested-repository entries exist ($($gitlinkEntries.Count)). Automatic flattening is removed for safety; flatten/remove them manually and commit before pushing."
}
if ($preStaged.Count -gt 0) {
  throw "The index already has staged entries ($($preStaged -join ', ')). Commit or unstage them first; this script only commits explicit paths from a clean index."
}

foreach ($c in $candidates) {
  $fullC = Join-Path $root ($c -replace '/', '\')
  if (Test-Path -LiteralPath $fullC -PathType Container) {
    throw "Candidate is a directory/nested repository and will not be staged automatically: $c"
  }
}

if ($candidates.Count -eq 0) {
  Write-Host "[INFO] No changed files. Nothing to commit or push." -ForegroundColor Yellow
  exit 0
}

Write-Host "Candidate files: $($candidates.Count)" -ForegroundColor Cyan
foreach ($c in $candidates) { Write-Host "  - $c" }
$findings = @(Get-SensitiveFindings $candidates)
Show-Findings $findings
$sensitiveOverrideConfirmed = $false

if ($findings.Count -gt 0) {
  if (-not $AllowSensitive) {
    throw "Sensitive content detected; staging/commit/push blocked. Remove the sensitive files or review and re-run with -AllowSensitive."
  }
  if (-not (Confirm-SensitiveOverride)) {
    Write-Host "Aborted (nothing staged)." -ForegroundColor Yellow
    exit 1
  }
  $sensitiveOverrideConfirmed = $true
}

if ($env:CONFIRM_STAGE -ne "yes") {
  $ans = Read-Host "Stage these $($candidates.Count) explicit paths? Type yes to continue"
  if ($ans -ne "yes") {
    Write-Host "Aborted (nothing staged)." -ForegroundColor Yellow
    exit 1
  }
}

try {
  $stageArgs = @('add', '--') + $candidates
  & git @stageArgs
  if ($LASTEXITCODE -ne 0) { throw "git add failed for explicit paths." }

  $stagedNow = @(Get-StagedPaths)
  $unexpected = @($stagedNow | Where-Object { $candidates -notcontains $_ })
  if ($unexpected.Count -gt 0) {
    throw "Unexpected staged entries after add: $($unexpected -join ', ')"
  }

  $stagedGitlinks = @(& git diff --cached --raw | Where-Object { $_ -match '^:160000\s' })
  if ($stagedGitlinks.Count -gt 0) {
    throw "Staged gitlink entries detected; resolve them manually before committing."
  }

  if ($stagedNow.Count -eq 0) {
    Write-Host "[INFO] Nothing staged after add. Nothing to commit or push." -ForegroundColor Yellow
    exit 0
  }

  $postFindings = @(Get-SensitiveFindings $stagedNow)
  if ($postFindings.Count -gt 0) {
    if (-not $AllowSensitive -or (-not $sensitiveOverrideConfirmed -and -not (Confirm-SensitiveOverride))) {
      Show-Findings $postFindings
      throw "Sensitive content detected in actual staged files; staging rolled back."
    }
  }
} catch {
  Unstage-Candidates $candidates
  throw
}

& git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
  Write-Host "[INFO] Nothing staged after add. Nothing to commit or push." -ForegroundColor Yellow
  Unstage-Candidates $candidates
  exit 0
}

Write-Host "[STAGED] git diff --cached --stat:" -ForegroundColor Cyan
& git diff --cached --stat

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
