$ErrorActionPreference = "Stop"

$testsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolsDir = Split-Path -Parent $testsDir
$runtimeDir = Split-Path -Parent $toolsDir
$hubRoot = Split-Path -Parent $runtimeDir
$pushSrc = Join-Path $hubRoot "push_to_github.ps1"

if (-not (Test-Path -LiteralPath $pushSrc -PathType Leaf)) {
  Write-Error "Missing push script: $pushSrc"
  exit 1
}

$script:pass = 0
$script:fail = 0
$script:skip = 0

function Assert-Check([string]$Name, [bool]$Condition, [string]$Detail = "") {
  if ($Condition) {
    $script:pass++
    Write-Host "[PASS] $Name" -ForegroundColor Green
  } else {
    $script:fail++
    Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red
  }
}

function Invoke-PushScript([string]$ScriptPath, [string]$ArgLine) {
  $ErrorActionPreference = "Continue"
  $cmd = "& '$ScriptPath' $ArgLine"
  $out = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $cmd 2>&1 | ForEach-Object { "$_" }) -join "`n"
  return @{ Out = $out; Code = $LASTEXITCODE }
}

$baseTemp = [System.IO.Path]::GetTempPath()
$temp = Join-Path $baseTemp ("hub-push-safety-tests-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Path $temp -Force | Out-Null
$scriptPath = Join-Path $temp "push_to_github.ps1"
Copy-Item -LiteralPath $pushSrc -Destination $scriptPath

Push-Location $temp
try {
  & git init -q
  & git symbolic-ref HEAD refs/heads/main
  & git config user.email "test@example.invalid"
  & git config user.name "Push Safety Test"
  New-Item -ItemType Directory -Path (Join-Path $temp "docs") -Force | Out-Null
  Set-Content -LiteralPath "normal.txt" -Value "base" -Encoding UTF8
  Set-Content -LiteralPath "normal2.txt" -Value "base2" -Encoding UTF8
  Set-Content -LiteralPath "note file.txt" -Value "base note" -Encoding UTF8
  Set-Content -LiteralPath "docs\guide.txt" -Value "guide" -Encoding UTF8
  & git add -- normal.txt normal2.txt "note file.txt" "docs/guide.txt"
  & git commit -q -m "base"

  Set-Content -LiteralPath "normal.txt" -Value "hello updated" -Encoding UTF8
  Set-Content -LiteralPath "normal2.txt" -Value "hello2 updated" -Encoding UTF8
  Set-Content -LiteralPath "note file.txt" -Value "note updated" -Encoding UTF8
  Set-Content -LiteralPath "new file.txt" -Value "brand new" -Encoding UTF8
  Set-Content -LiteralPath "docs\guide.txt" -Value "guide updated" -Encoding UTF8
  Set-Content -LiteralPath ".env" -Value "API_KEY=abc123" -Encoding UTF8
  Set-Content -LiteralPath "prod.env" -Value "DB_PASSWORD=supersecret123" -Encoding UTF8
  Set-Content -LiteralPath "DOAU_Viz_2026-11.xlsx" -Value "dummy" -Encoding UTF8
  Set-Content -LiteralPath "pii.txt" -Value "contact: someone@example.com" -Encoding UTF8
  Set-Content -LiteralPath "dump.sql" -Value "password = supersecret123" -Encoding UTF8
  Set-Content -LiteralPath "leak.json" -Value "aws = AKIAABCDEFGHIJKLMNOP" -Encoding UTF8
  Set-Content -LiteralPath "notes_cred.txt" -Value "AWS_SECRET_ACCESS_KEY=abcd1234efgh5678" -Encoding UTF8
  [System.IO.File]::WriteAllBytes((Join-Path $temp "binary_notes.txt"), ([byte[]](0, 65, 75, 73, 65, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80)))
  Set-Content -LiteralPath "utf16_notes.txt" -Value "password = supersecret123" -Encoding Unicode

  $symlinkCreated = $false
  try {
    New-Item -ItemType SymbolicLink -Path (Join-Path $temp "link_leak.txt") -Target (Join-Path $temp "normal.txt") -ErrorAction Stop | Out-Null
    New-Item -ItemType SymbolicLink -Path (Join-Path $temp "dangling_link.txt") -Target (Join-Path $temp "missing_target_sk-ABCDEFGHIJKLMNOPQRSTUVWXYZ012345") -ErrorAction Stop | Out-Null
    $symlinkCreated = $true
  } catch {
    $symlinkCreated = $false
  }

  # A. DryRun purity + detection
  $idxBefore = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $temp ".git\index")).Hash
  $statusBefore = (& git status --porcelain | Out-String)
  $dry = Invoke-PushScript $scriptPath "-DryRun"
  $idxAfter = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $temp ".git\index")).Hash
  $statusAfter = (& git status --porcelain | Out-String)
  Assert-Check "DryRun exit 0" ($dry.Code -eq 0) "exit=$($dry.Code)"
  Assert-Check "DryRun leaves index hash unchanged" ($idxBefore -eq $idxAfter)
  Assert-Check "DryRun leaves working status unchanged" ($statusBefore -eq $statusAfter)
  Assert-Check "DryRun detects .env path" ($dry.Out -match 'SensitivePath\] \.env')
  Assert-Check "DryRun detects prod.env path" ($dry.Out -match 'SensitivePath\] prod\.env')
  Assert-Check "DryRun detects DOAU spreadsheet" ($dry.Out -match 'FinancialData\] DOAU_Viz_2026-11\.xlsx')
  Assert-Check "DryRun detects PII email" ($dry.Out -match 'PII\] pii\.txt')
  Assert-Check "DryRun detects SQL password" ($dry.Out -match 'Secret\] dump\.sql')
  Assert-Check "DryRun detects AWS key" ($dry.Out -match 'Secret\] leak\.json')
  Assert-Check "DryRun detects prefixed credential env assignment" ($dry.Out -match 'Secret\] notes_cred\.txt')
  Assert-Check "DryRun detects binary/NUL file" ($dry.Out -match 'ReviewRequired\] binary_notes\.txt')
  Assert-Check "DryRun detects UTF-16LE credential" ($dry.Out -match 'Secret\] utf16_notes\.txt')

  # B. Main refusal
  $mainRun = Invoke-PushScript $scriptPath "-Paths normal.txt -NoPush"
  Assert-Check "Refuses commit/push on main without -AllowMain" ($mainRun.Code -ne 0 -and $mainRun.Out -match 'Refusing to commit/push')

  & git switch -q -c feature/guardrail-test
  $baseCommits = [int](& git rev-list --count HEAD)

  # C. Sensitive files blocked before staging
  foreach ($file in @(".env", "prod.env", "DOAU_Viz_2026-11.xlsx", "dump.sql", "leak.json", "notes_cred.txt", "binary_notes.txt", "utf16_notes.txt")) {
    $r = Invoke-PushScript $scriptPath ("-Paths '" + $file + "' -NoPush")
    Assert-Check "Blocks sensitive candidate: $file" ($r.Code -ne 0 -and $r.Out -match 'Sensitive content detected')
  }
  Assert-Check "No commit created by blocked runs" ([int](& git rev-list --count HEAD) -eq $baseCommits)

  # D. Invalid path forms
  $dotRun = Invoke-PushScript $scriptPath "-Paths . -NoPush"
  $dirRun = Invoke-PushScript $scriptPath "-Paths docs -NoPush"
  $globRun = Invoke-PushScript $scriptPath "-Paths '*.txt' -NoPush"
  $missingRun = Invoke-PushScript $scriptPath "-Paths missing.txt -NoPush"
  Assert-Check "Rejects -Paths ." ($dotRun.Code -ne 0 -and $dotRun.Out -match 'existing file inside the repository')
  Assert-Check "Rejects directory -Paths" ($dirRun.Code -ne 0 -and $dirRun.Out -match 'existing file inside the repository')
  Assert-Check "Rejects wildcard -Paths" ($globRun.Code -ne 0 -and $globRun.Out -match 'Wildcard/pathspec')
  Assert-Check "Rejects missing file -Paths" ($missingRun.Code -ne 0 -and $missingRun.Out -match 'existing file inside the repository')

  # E. Pre-staged index entry blocked
  & git add -- leak.json
  $dirtyRun = Invoke-PushScript $scriptPath "-Paths normal2.txt -NoPush"
  & git reset -q -- leak.json
  Assert-Check "Refuses pre-staged index entries" ($dirtyRun.Code -ne 0 -and $dirtyRun.Out -match 'already has staged entries')
  Assert-Check "Dirty-index refusal leaves commit count unchanged" ([int](& git rev-list --count HEAD) -eq $baseCommits)

  # F. Symlink handling (if OS permits creating symlinks)
  if ($symlinkCreated) {
    $linkRun = Invoke-PushScript $scriptPath "-Paths link_leak.txt -NoPush"
    $danglingRun = Invoke-PushScript $scriptPath "-Paths dangling_link.txt -NoPush"
    Assert-Check "Rejects symlink explicit path" ($linkRun.Code -ne 0 -and $linkRun.Out -match 'Symlink/reparse|existing file')
    Assert-Check "Rejects dangling symlink explicit path" ($danglingRun.Code -ne 0)
  } else {
    $script:skip++
    Write-Host "[SKIP] Symlink tests require Windows symlink privilege (could not create symlink)." -ForegroundColor Yellow
  }

  # G. Explicit staging + commit works and ignores other changed files
  $env:CONFIRM_STAGE = "yes"
  $env:COMMIT_MSG = "test: explicit stage only"
  $commitRun = Invoke-PushScript $scriptPath "-Paths @('normal.txt','note file.txt','new file.txt') -NoPush"
  Remove-Item Env:CONFIRM_STAGE -ErrorAction SilentlyContinue
  Remove-Item Env:COMMIT_MSG -ErrorAction SilentlyContinue
  $lastMsg = (& git log -1 --pretty=%s)
  $committed = @(& git show --name-only --pretty=format: HEAD | Where-Object { $_ -ne "" } | Sort-Object)
  $statusAfterCommit = (& git status --porcelain | Out-String)
  Assert-Check "Explicit staging commit exit 0" ($commitRun.Code -eq 0) "exit=$($commitRun.Code) out=$($commitRun.Out)"
  Assert-Check "Explicit staging commit message applied" ($lastMsg -eq "test: explicit stage only")
  Assert-Check "Only explicit files committed" (($committed -join ",") -eq "new file.txt,normal.txt,note file.txt")
  Assert-Check "Sensitive files remain untracked/uncommitted" ($statusAfterCommit -match '\.env' -and $statusAfterCommit -match 'leak\.json')

  # H. Tracked gitlink entry blocks push before staging
  $headSha = (& git rev-parse HEAD).Trim()
  & git update-index --add --cacheinfo 160000 $headSha nested_link 2>$null
  if ($LASTEXITCODE -eq 0) {
    $gitlinkRun = Invoke-PushScript $scriptPath "-Paths normal2.txt -NoPush"
    & git update-index --force-remove nested_link 2>$null
    Assert-Check "Refuses tracked gitlink entry" ($gitlinkRun.Code -ne 0 -and $gitlinkRun.Out -match 'gitlink')
  } else {
    $script:skip++
    Write-Host "[SKIP] Could not add gitlink index entry for test." -ForegroundColor Yellow
  }

  Write-Host ""
  Write-Host "Summary: PASS=$($script:pass) FAIL=$($script:fail) SKIP=$($script:skip)" -ForegroundColor Cyan
  if ($script:fail -gt 0) { exit 1 } else { exit 0 }
}
finally {
  Pop-Location
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
