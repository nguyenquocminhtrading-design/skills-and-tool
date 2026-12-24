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
  $fi = Get-Item -LiteralPath $full -Force
  if (($fi.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
    throw "Symlink/reparse point is not allowed: $Value"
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

function Get-StagedEntries([string[]]$RelativePaths) {
  $lsArgs = @('ls-files', '-s', '-z', '--') + $RelativePaths
  $raw = (& git @lsArgs | Out-String)
  if ($LASTEXITCODE -ne 0) { throw "git ls-files -s failed" }
  $entries = New-Object System.Collections.ArrayList
  foreach ($part in ($raw -split [char]0)) {
    $entry = $part
    if ($null -eq $entry) { continue }
    $entry = $entry.TrimStart("`r", "`n")
    if ($entry -match '^(\d{6}) ([0-9a-fA-F]+) (\d)\t(.+)$') {
      $p = $Matches[4].TrimEnd("`r", "`n").Replace('\', '/')
      [void]$entries.Add([pscustomobject]@{ Mode = $Matches[1]; Sha = $Matches[2]; Path = $p })
    }
  }
  return @($entries)
}

function Get-GitBlobBytes([string]$Sha) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = 'git'
  $psi.Arguments = "cat-file blob $Sha"
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $proc = [System.Diagnostics.Process]::Start($psi)
  $ms = New-Object System.IO.MemoryStream
  $proc.StandardOutput.BaseStream.CopyTo($ms)
  $proc.WaitForExit()
  if ($proc.ExitCode -ne 0) { throw "git cat-file blob failed for $Sha" }
  return $ms.ToArray()
}

$contentPatterns = @(
  @{ Cat = 'Secret'; Name = 'private-key'; Re = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
  @{ Cat = 'Secret'; Name = 'aws-access-key'; Re = 'AKIA[0-9A-Z]{16}' },
  @{ Cat = 'Secret'; Name = 'github-token'; Re = 'gh[pousr]_[A-Za-z0-9_]{20,}' },
  @{ Cat = 'Secret'; Name = 'api-key'; Re = 'sk-[A-Za-z0-9_-]{20,}' },
  @{ Cat = 'Secret'; Name = 'slack-token'; Re = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
  @{ Cat = 'Secret'; Name = 'credential-assignment'; Re = '(?i)[A-Za-z0-9_]*(password|passwd|pwd|secret|api[_-]?key|access[_-]?key|access[_-]?token|auth[_-]?token|client[_-]?secret|private[_-]?key|token)[A-Za-z0-9_]*\s*[:=]\s*["'']?[^\s"'']{8,}' },
  @{ Cat = 'PII'; Name = 'email'; Re = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' },
  @{ Cat = 'PII'; Name = 'vn-phone'; Re = '(?<!\d)(0\d{9}|\+84\d{9,10})(?!\d)' }
)
$maxScanBytes = 5MB
$protectedRe = '(^|/)(01_raw_drop|02_inputs|03_audit_check|04_reports|99_archive)(/|$)'

function Get-FindingsForPathBytes([string]$Rel, [byte[]]$Bytes, [string]$Mode) {
  $findings = New-Object System.Collections.ArrayList
  $base = Split-Path -Leaf $Rel
  $lower = $Rel.ToLowerInvariant()
  $isEnvFile = (($base -match '(?i)^\.env(\.|$)' -or $base -match '(?i)\.env$' -or $base -match '(?i)^\.envrc$') -and ($base -notmatch '(?i)(^|\.)env\.example$'))
  if ($isEnvFile -or $lower -match '\.(pem|key|p12|pfx)$' -or $lower -match '(^|/)id_rsa' -or $lower -match '(^|/)(credentials?|secrets?)(\.|$)') {
    [void]$findings.Add([pscustomobject]@{ Category = 'SensitivePath'; Path = $Rel; Detail = 'secret/credential file name' })
    return @($findings)
  }
  if ($lower -match $protectedRe -or $lower -match '(^|/)extracted_data\.json$' -or $base -match '(?i)^DOAU[_-]' -or $lower -match '\.(xlsx|xlsm)$') {
    [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $Rel; Detail = 'protected data path or spreadsheet filename' })
    return @($findings)
  }
  if ($Mode -eq '120000') {
    [void]$findings.Add([pscustomobject]@{ Category = 'Symlink'; Path = $Rel; Detail = 'symlink/reparse point is not allowed' })
    return @($findings)
  }
  if ($Mode -eq '160000') {
    [void]$findings.Add([pscustomobject]@{ Category = 'Gitlink'; Path = $Rel; Detail = 'nested repository/gitlink is not allowed' })
    return @($findings)
  }
  if ($null -eq $Bytes) { return @($findings) }
  if ($lower -match '\.csv$' -and ($Bytes.Length -gt 1MB -or $base -match '(?i)(doau|aging|ledger|revenue|sales|balance|profit|cash|inventory)')) {
    [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $Rel; Detail = 'financial-looking CSV' })
  }
  if ($Bytes.Length -gt $maxScanBytes) {
    [void]$findings.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $Rel; Detail = 'file larger than 5 MB was not content-scanned' })
    return @($findings)
  }
  $isBinary = $false
  $text = $null
  if ($Bytes.Length -ge 4 -and $Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE -and $Bytes[2] -eq 0x00 -and $Bytes[3] -eq 0x00) {
    $text = [System.Text.Encoding]::UTF32.GetString($Bytes, 4, $Bytes.Length - 4)
  } elseif ($Bytes.Length -ge 4 -and $Bytes[0] -eq 0x00 -and $Bytes[1] -eq 0x00 -and $Bytes[2] -eq 0xFE -and $Bytes[3] -eq 0xFF) {
    $be32 = New-Object System.Text.UTF32Encoding($true, $true)
    $text = $be32.GetString($Bytes, 4, $Bytes.Length - 4)
  } elseif ($Bytes.Length -ge 2 -and $Bytes[0] -eq 0xFF -and $Bytes[1] -eq 0xFE) {
    $text = [System.Text.Encoding]::Unicode.GetString($Bytes, 2, $Bytes.Length - 2)
  } elseif ($Bytes.Length -ge 2 -and $Bytes[0] -eq 0xFE -and $Bytes[1] -eq 0xFF) {
    $text = [System.Text.Encoding]::BigEndianUnicode.GetString($Bytes, 2, $Bytes.Length - 2)
  } elseif ($Bytes.Length -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF) {
    $text = [System.Text.Encoding]::UTF8.GetString($Bytes, 3, $Bytes.Length - 3)
  } else {
    $probeLen = [Math]::Min($Bytes.Length, 8192)
    $hasNul = $false
    for ($bi = 0; $bi -lt $probeLen; $bi++) { if ($Bytes[$bi] -eq 0) { $hasNul = $true; break } }
    if ($hasNul) {
      $isBinary = $true
      $latin = [System.Text.Encoding]::GetEncoding(28591).GetString($Bytes)
      $asciiStrings = ([regex]::Matches($latin, '[\x20-\x7E]{4,}') | ForEach-Object { $_.Value }) -join "`n"
      $text = ([System.Text.Encoding]::Unicode.GetString($Bytes) + "`n" + $asciiStrings)
    } else {
      $text = [System.Text.Encoding]::UTF8.GetString($Bytes)
    }
  }
  if ($isBinary) {
    [void]$findings.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $Rel; Detail = 'binary/NUL content must be reviewed (blocked)' })
  }
  if ($text) {
    foreach ($p in $contentPatterns) {
      if ([regex]::IsMatch($text, $p.Re)) {
        [void]$findings.Add([pscustomobject]@{ Category = $p.Cat; Path = $Rel; Detail = $p.Name })
      }
    }
  }
  return @($findings)
}

function Get-SensitiveFindings([string[]]$RelativePaths) {
  $all = New-Object System.Collections.ArrayList
  foreach ($rel in $RelativePaths) {
    $full = Join-Path $root ($rel -replace '/', '\')
    $bytes = $null
    if (Test-Path -LiteralPath $full -PathType Leaf) {
      $fi = Get-Item -LiteralPath $full -Force
      if (($fi.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        [void]$all.Add([pscustomobject]@{ Category = 'Symlink'; Path = $rel; Detail = 'symlink/reparse point is not allowed' })
        continue
      }
      $bytes = [System.IO.File]::ReadAllBytes($full)
    }
    foreach ($f in @(Get-FindingsForPathBytes $rel $bytes '')) { [void]$all.Add($f) }
  }
  return @($all)
}

function Get-StagedFindings([object[]]$Entries) {
  $all = New-Object System.Collections.ArrayList
  foreach ($e in $Entries) {
    if ($e.Mode -eq '120000') {
      [void]$all.Add([pscustomobject]@{ Category = 'Symlink'; Path = $e.Path; Detail = 'symlink staged (rejected)' })
      continue
    }
    if ($e.Mode -eq '160000') {
      [void]$all.Add([pscustomobject]@{ Category = 'Gitlink'; Path = $e.Path; Detail = 'nested repository/gitlink staged (rejected)' })
      continue
    }
    $bytes = Get-GitBlobBytes $e.Sha
    foreach ($f in @(Get-FindingsForPathBytes $e.Path $bytes $e.Mode)) { [void]$all.Add($f) }
  }
  return @($all)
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
  $symlinks = @($findings | Where-Object { $_.Category -eq 'Symlink' })
  if ($symlinks.Count -gt 0) { throw "Symlink/reparse point candidates are not allowed; replace with regular files." }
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

  $stagedEntries = @(Get-StagedEntries $stagedNow)
  $stagedGitlinks = @($stagedEntries | Where-Object { $_.Mode -eq '160000' })
  if ($stagedGitlinks.Count -gt 0) {
    throw "Staged gitlink entries detected; resolve them manually before committing."
  }
  $rawGitlinks = @(& git diff --cached --raw | Where-Object { $_ -match '^:(?:000000|160000) 160000\s' })
  if ($rawGitlinks.Count -gt 0) {
    throw "Staged gitlink entries detected in raw diff; resolve them manually before committing."
  }

  if ($stagedNow.Count -eq 0) {
    Write-Host "[INFO] Nothing staged after add. Nothing to commit or push." -ForegroundColor Yellow
    exit 0
  }

  $postFindings = @(Get-StagedFindings $stagedEntries)
  $postSymlinks = @($postFindings | Where-Object { $_.Category -eq 'Symlink' -or $_.Category -eq 'Gitlink' })
  if ($postSymlinks.Count -gt 0) {
    Show-Findings $postFindings
    throw "Symlink/gitlink entry detected in staged index; staging rolled back."
  }
  if ($postFindings.Count -gt 0) {
    if (-not $AllowSensitive -or (-not $sensitiveOverrideConfirmed -and -not (Confirm-SensitiveOverride))) {
      Show-Findings $postFindings
      throw "Sensitive content detected in actual staged blobs; staging rolled back."
    }
    Show-Findings $postFindings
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
