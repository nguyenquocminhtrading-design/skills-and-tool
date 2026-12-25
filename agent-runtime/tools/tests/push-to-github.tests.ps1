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

$testEmail = 'te' + 'st@' + 'exa' + 'mple.invalid'

function Assert-Check([string]$Name, [bool]$Condition, [string]$Detail = "") {
  if ($Condition) {
    $script:pass++
    Write-Host "[PASS] $Name" -ForegroundColor Green
  } else {
    $script:fail++
    Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red
  }
}

function Get-RemoteRef([string]$RemotePath, [string]$Ref) {
  $prev = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $out = (& git -C $RemotePath rev-parse --verify $Ref 2>$null | Out-String).Trim()
  $code = $LASTEXITCODE
  $ErrorActionPreference = $prev
  return $out
}

function Invoke-PushScript([string]$ScriptPath, [string]$ArgLine) {
  $ErrorActionPreference = "Continue"
  $cmd = "& '$ScriptPath' $ArgLine"
  $out = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -Command $cmd 2>&1 | ForEach-Object { "$_" }) -join "`n"
  return @{ Out = $out; Code = $LASTEXITCODE }
}

$baseTemp = [System.IO.Path]::GetTempPath()
$suffix = [Guid]::NewGuid().ToString("N").Substring(0, 8)
$temp = Join-Path $baseTemp ("hub-push-safety-tests-" + $suffix)
$remote = Join-Path $baseTemp ("hub-push-safety-remote-" + $suffix)
$outside = Join-Path $baseTemp ("hub-push-safety-outside-" + $suffix)
New-Item -ItemType Directory -Path $temp -Force | Out-Null
New-Item -ItemType Directory -Path $outside -Force | Out-Null
$scriptPath = Join-Path $temp "push_to_github.ps1"
Copy-Item -LiteralPath $pushSrc -Destination $scriptPath

# Runtime-built dummy values so this committed test file never contains literal secret patterns.
$awsKey = 'AK' + 'IA' + 'ABCDEFGHIJKLMNOP'
$credLine = ('pass' + 'word') + ' = ' + 'super' + 'secret' + '123'
$dbPassLine = 'DB_' + 'PASS=' + 'super' + 'secret' + '123'
$awsSecretLine = 'AWS_' + 'SECRET_' + 'ACCESS_KEY=' + 'abcd' + '1234' + 'efgh' + '5678'
$uriLine = 'DATABASE' + '_URL=' + 'postgres' + '://' + 'user' + ':' + 'secret' + '123' + '@' + 'db.in' + 'ternal/app'
$bearerLine = 'Authorization: ' + 'Bearer ' + ('eyJ' + 'hbGciOi' + 'JIUzI1NiJ9' + 'abcdefghijklmnopqrstuv')
$quotedPassLine = ('pass' + 'word') + ' = "' + 'correct horse battery' + '"'
$emailDummy = 'some' + 'one' + '@' + 'example' + '.com'
$sshOrigin = 'git' + '@' + 'github.com:attacker/skills-and-tool.git'
$jsonSecret = '{' + '"' + 'pass' + 'word' + '"' + ': ' + '"' + 'hun' + 'ter2' + '"' + '}'
$stripeLine = 'STR' + 'IPE_KEY=' + 'live_' + 'dummy' + '1234567890'
$repoLeaf = Split-Path -Leaf $temp
$expectedTempOrigin = 'https://github.com/nguyenquocminhtrading-design/' + ($repoLeaf -replace ' ', '-') + '.git'

Push-Location $temp
try {
  & git init -q
  & git symbolic-ref HEAD refs/heads/main
  & git config user.email $testEmail
  & git config user.name "Push Safety Test"
  Add-Content -LiteralPath (Join-Path $temp ".git\info\exclude") -Value "push_to_github.ps1" -Encoding UTF8
  New-Item -ItemType Directory -Path (Join-Path $temp "docs") -Force | Out-Null
  Set-Content -LiteralPath "normal.txt" -Value "base" -Encoding UTF8
  Set-Content -LiteralPath "normal2.txt" -Value "base2" -Encoding UTF8
  Set-Content -LiteralPath "note file.txt" -Value "base note" -Encoding UTF8
  Set-Content -LiteralPath "report[1].txt" -Value "base bracket" -Encoding UTF8
  Set-Content -LiteralPath "docs\guide.txt" -Value "guide" -Encoding UTF8
  & git add -- normal.txt normal2.txt "note file.txt" "report[1].txt" "docs/guide.txt"
  & git commit -q -m "base"

  Set-Content -LiteralPath "normal.txt" -Value "hello updated" -Encoding UTF8
  Set-Content -LiteralPath "normal2.txt" -Value "hello2 updated" -Encoding UTF8
  Set-Content -LiteralPath "note file.txt" -Value "note updated" -Encoding UTF8
  Set-Content -LiteralPath "report[1].txt" -Value "bracket updated" -Encoding UTF8
  Set-Content -LiteralPath "new file.txt" -Value "brand new" -Encoding UTF8
  Set-Content -LiteralPath "docs\guide.txt" -Value "guide updated" -Encoding UTF8
  Set-Content -LiteralPath ".env" -Value ("API_" + "KEY=abc123") -Encoding UTF8
  Set-Content -LiteralPath "prod.env" -Value $dbPassLine -Encoding UTF8
  Set-Content -LiteralPath "prod.env.local" -Value $dbPassLine -Encoding UTF8
  Set-Content -LiteralPath "DOAU_Viz_2026-11.xlsx" -Value "dummy" -Encoding UTF8
  Set-Content -LiteralPath "pii.txt" -Value ("contact: " + $emailDummy) -Encoding UTF8
  Set-Content -LiteralPath "dump.sql" -Value $credLine -Encoding UTF8
  Set-Content -LiteralPath "leak.json" -Value ("aws = " + $awsKey) -Encoding UTF8
  Set-Content -LiteralPath "notes_cred.txt" -Value $awsSecretLine -Encoding UTF8
  Set-Content -LiteralPath "notes_pass.txt" -Value $dbPassLine -Encoding UTF8
  Set-Content -LiteralPath "notes_uri.txt" -Value $uriLine -Encoding UTF8
  Set-Content -LiteralPath "notes_bearer.txt" -Value $bearerLine -Encoding UTF8
  Set-Content -LiteralPath "notes_quote.txt" -Value $quotedPassLine -Encoding UTF8
  Set-Content -LiteralPath "dataset.tsv" -Value "id`tvalue" -Encoding UTF8
  Set-Content -LiteralPath "junction_target.cs" -Value "outside data" -Encoding UTF8
  Set-Content -LiteralPath "config.json" -Value $jsonSecret -Encoding UTF8
  Set-Content -LiteralPath "keyvars.txt" -Value $stripeLine -Encoding UTF8
  Set-Content -LiteralPath ".env-prod" -Value $dbPassLine -Encoding UTF8
  Set-Content -LiteralPath "putty.ppk" -Value "dummy-ppk-content" -Encoding UTF8
  $sshNotes = ('git' + '@' + 'github.com:org/repo.git') + "`n" + ('ssh://git' + '@' + 'github.com/org/repo')
  Set-Content -LiteralPath "ssh_notes.txt" -Value $sshNotes -Encoding UTF8
  $binBytes = [byte[]](@(0) + [System.Text.Encoding]::ASCII.GetBytes($awsKey))
  [System.IO.File]::WriteAllBytes((Join-Path $temp "binary_notes.txt"), $binBytes)
  Set-Content -LiteralPath "utf16_notes.txt" -Value $credLine -Encoding Unicode
  $largePath = Join-Path $temp "large.bin"
  $fs = [System.IO.File]::Create($largePath)
  $fs.SetLength(6MB)
  $fs.Close()

  $symlinkCreated = $false
  try {
    New-Item -ItemType SymbolicLink -Path (Join-Path $temp "link_leak.txt") -Target (Join-Path $temp "normal.txt") -ErrorAction Stop | Out-Null
    New-Item -ItemType SymbolicLink -Path (Join-Path $temp "dangling_link.txt") -Target (Join-Path $temp ("missing_target_" + ('sk-' + 'ABCDEFGHIJKLMNOPQRSTUVWXYZ012345'))) -ErrorAction Stop | Out-Null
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
  Assert-Check "DryRun exits 1 when findings are present" ($dry.Code -eq 1 -and $dry.Out -match 'dry-run exit 1') "exit=$($dry.Code)"
  Assert-Check "DryRun leaves index hash unchanged" ($idxBefore -eq $idxAfter)
  Assert-Check "DryRun leaves working status unchanged" ($statusBefore -eq $statusAfter)
  foreach ($expected in @(
    @{ Name = ".env path"; Pattern = 'SensitivePath\] \.env' },
    @{ Name = "prod.env path"; Pattern = 'SensitivePath\] prod\.env$|SensitivePath\] prod\.env ' },
    @{ Name = "prod.env.local path"; Pattern = 'SensitivePath\] prod\.env\.local' },
    @{ Name = "DOAU spreadsheet"; Pattern = 'FinancialData\] DOAU_Viz_2026-11\.xlsx' },
    @{ Name = "PII email"; Pattern = 'PII\] pii\.txt' },
    @{ Name = "SQL password"; Pattern = 'Secret\] dump\.sql' },
    @{ Name = "AWS key"; Pattern = 'Secret\] leak\.json' },
    @{ Name = "prefixed AWS secret"; Pattern = 'Secret\] notes_cred\.txt' },
    @{ Name = "bare DB_PASS"; Pattern = 'Secret\] notes_pass\.txt' },
    @{ Name = "URI credentials"; Pattern = 'Secret\] notes_uri\.txt' },
    @{ Name = "Bearer token"; Pattern = 'Secret\] notes_bearer\.txt' },
    @{ Name = "quoted passphrase"; Pattern = 'Secret\] notes_quote\.txt' },
    @{ Name = "binary/NUL file"; Pattern = 'ReviewRequired\] binary_notes\.txt' },
    @{ Name = "UTF-16LE credential"; Pattern = 'Secret\] utf16_notes\.txt' },
    @{ Name = "oversized file"; Pattern = 'ReviewRequired\] large\.bin' },
    @{ Name = "TSV data file"; Pattern = 'FinancialData\] dataset\.tsv' },
    @{ Name = "quoted JSON credential"; Pattern = 'Secret\] config\.json' },
    @{ Name = "bare STRIPE_KEY assignment"; Pattern = 'Secret\] keyvars\.txt' },
    @{ Name = "dash env filename"; Pattern = 'SensitivePath\] \.env-prod' },
    @{ Name = "PPK key filename"; Pattern = 'SensitivePath\] putty\.ppk' }
  )) {
    Assert-Check ("DryRun detects " + $expected.Name) ($dry.Out -match $expected.Pattern) "pattern=$($expected.Pattern)"
  }
  Assert-Check "Scanner does not flag SSH URLs as email PII" (-not ($dry.Out -match 'PII\] ssh_notes\.txt')) "out_matches=$($dry.Out -match 'ssh_notes')"

  # B. Main refusal
  $mainRun = Invoke-PushScript $scriptPath "-Paths normal.txt -NoPush"
  Assert-Check "Refuses commit/push on main without -AllowMain" ($mainRun.Code -ne 0 -and $mainRun.Out -match 'Refusing to commit/push')

  & git switch -q -c feature/guardrail-test
  $baseCommits = [int](& git rev-list --count HEAD)

  # C. Sensitive files blocked before staging
  foreach ($file in @(".env", "prod.env", "prod.env.local", ".env-prod", "DOAU_Viz_2026-11.xlsx", "dump.sql", "leak.json", "notes_cred.txt", "notes_pass.txt", "notes_uri.txt", "notes_bearer.txt", "notes_quote.txt", "binary_notes.txt", "utf16_notes.txt", "large.bin", "dataset.tsv", "config.json", "keyvars.txt", "putty.ppk")) {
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

  # F2. Directory junction pointing outside the repo must be rejected
  $junctionPath = Join-Path $temp "junction_dir"
  Set-Content -LiteralPath (Join-Path $outside "outside_secret.tsv") -Value "outside data" -Encoding UTF8
  $null = & cmd /c "mklink /J `"$junctionPath`" `"$outside`"" 2>&1
  $junctionCreated = (Test-Path -LiteralPath $junctionPath)
  if ($junctionCreated) {
    $junctionRun = Invoke-PushScript $scriptPath "-Paths 'junction_dir/outside_secret.tsv' -NoPush"
    Assert-Check "Rejects explicit path through directory junction" ($junctionRun.Code -ne 0 -and $junctionRun.Out -match 'Symlink/junction/reparse|reparse point|junction')
    & cmd /c "rmdir `"$junctionPath`"" 2>$null
  } else {
    $script:skip++
    Write-Host "[SKIP] Junction test skipped (could not create directory junction)." -ForegroundColor Yellow
  }

  # F3. Commit message containing credential-like text is blocked (staging rolled back)
  $env:CONFIRM_STAGE = "yes"
  $env:COMMIT_MSG = $credLine
  $msgRun = Invoke-PushScript $scriptPath "-Paths normal2.txt -NoPush"
  Remove-Item Env:CONFIRM_STAGE -ErrorAction SilentlyContinue
  Remove-Item Env:COMMIT_MSG -ErrorAction SilentlyContinue
  $stagedAfterMsg = (& git diff --cached --name-only | Out-String).Trim()
  Assert-Check "Blocks credential-like commit message" ($msgRun.Code -ne 0 -and $msgRun.Out -match 'Sensitive content detected in commit message')
  Assert-Check "Commit-message block rolls back staged index" ([string]::IsNullOrWhiteSpace($stagedAfterMsg) -and [int](& git rev-list --count HEAD) -eq $baseCommits)

  # G. Explicit staging + commit works (including bracket filename via literal pathspecs)
  $env:CONFIRM_STAGE = "yes"
  $env:COMMIT_MSG = "test: explicit stage only"
  $commitRun = Invoke-PushScript $scriptPath "-Paths @('normal.txt','note file.txt','new file.txt','report[1].txt') -NoPush"
  Remove-Item Env:CONFIRM_STAGE -ErrorAction SilentlyContinue
  Remove-Item Env:COMMIT_MSG -ErrorAction SilentlyContinue
  $lastMsg = (& git log -1 --pretty=%s)
  $committed = @(& git show --name-only --pretty=format: HEAD | Where-Object { $_ -ne "" } | Sort-Object)
  $statusAfterCommit = (& git status --porcelain | Out-String)
  Assert-Check "Explicit staging commit exit 0" ($commitRun.Code -eq 0) "exit=$($commitRun.Code) out=$($commitRun.Out)"
  Assert-Check "Explicit staging commit message applied" ($lastMsg -eq "test: explicit stage only")
  Assert-Check "Only explicit files committed (bracket filename included)" (($committed -join ",") -eq "new file.txt,normal.txt,note file.txt,report[1].txt") "committed=$($committed -join ',')"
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

  # Clean working tree fixtures before push-path tests
  foreach ($f in @(".env", "prod.env", "prod.env.local", ".env-prod", "DOAU_Viz_2026-11.xlsx", "pii.txt", "dump.sql", "leak.json", "notes_cred.txt", "notes_pass.txt", "notes_uri.txt", "notes_bearer.txt", "notes_quote.txt", "binary_notes.txt", "utf16_notes.txt", "large.bin", "dataset.tsv", "junction_target.cs", "config.json", "keyvars.txt", "putty.ppk", "ssh_notes.txt")) {
    Remove-Item -LiteralPath (Join-Path $temp $f) -Force -ErrorAction SilentlyContinue
  }
  & git checkout -q -- normal2.txt "docs/guide.txt"
  Assert-Check "Worktree clean before push-path tests" ([string]::IsNullOrWhiteSpace(((& git status --porcelain | Out-String).Trim())))

  # I. Push path with a local bare remote
  & git init --bare -q $remote
  & git remote add origin $remote
  $headBeforePush = (& git rev-parse HEAD).Trim()

  # Unexpected SSH origin must be refused without CONFIRM_REMOTE
  & git remote set-url origin $sshOrigin
  $env:CONFIRM_PUSH = "yes"
  $sshRefuse = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  Assert-Check "Refuses unexpected SSH origin without CONFIRM_REMOTE" ($sshRefuse.Code -ne 0 -and $sshRefuse.Out -match 'Origin differs from expected')
  Assert-Check "SSH origin refusal did not push" ([string]::IsNullOrWhiteSpace((Get-RemoteRef $remote "refs/heads/feature/guardrail-test")))
  & git remote set-url origin $remote

  # Unexpected local/non-HTTP origin also requires CONFIRM_REMOTE
  $env:CONFIRM_PUSH = "yes"
  $localRefuse = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  Assert-Check "Refuses unexpected local origin without CONFIRM_REMOTE" ($localRefuse.Code -ne 0 -and $localRefuse.Out -match 'Origin differs from expected')
  Assert-Check "Local origin refusal did not push" ([string]::IsNullOrWhiteSpace((Get-RemoteRef $remote "refs/heads/feature/guardrail-test")))

  # Push URL override (remote.origin.pushurl) must also require CONFIRM_REMOTE even when fetch URL matches expected
  & git remote set-url origin $expectedTempOrigin
  & git config remote.origin.pushurl $remote
  $env:CONFIRM_PUSH = "yes"
  $pushUrlRefuse = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  Assert-Check "Refuses pushurl override without CONFIRM_REMOTE" ($pushUrlRefuse.Code -ne 0 -and $pushUrlRefuse.Out -match 'Origin differs from expected')
  Assert-Check "Pushurl override refusal did not push" ([string]::IsNullOrWhiteSpace((Get-RemoteRef $remote "refs/heads/feature/guardrail-test")))
  & git config --unset remote.origin.pushurl 2>$null
  & git remote set-url origin $remote

  # url.<base>.pushInsteadOf rewrite must also require CONFIRM_REMOTE
  $insteadOk = $true
  & git config "url.$remote.pushInsteadOf" $expectedTempOrigin 2>$null
  if ($LASTEXITCODE -eq 0) {
    & git remote set-url origin $expectedTempOrigin
    $env:CONFIRM_PUSH = "yes"
    $insteadRefuse = Invoke-PushScript $scriptPath ""
    Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
    Assert-Check "Refuses pushInsteadOf rewrite without CONFIRM_REMOTE" ($insteadRefuse.Code -ne 0 -and $insteadRefuse.Out -match 'Origin differs from expected')
    Assert-Check "pushInsteadOf rewrite refusal did not push" ([string]::IsNullOrWhiteSpace((Get-RemoteRef $remote "refs/heads/feature/guardrail-test")))
    & git config --remove-section "url.$remote" 2>$null
    & git remote set-url origin $remote
  } else {
    $script:skip++
    Write-Host "[SKIP] pushInsteadOf config test skipped (could not set url subsection key)." -ForegroundColor Yellow
  }

  # HTTP origin mismatch after CONFIRM_REMOTE=yes resets fetch origin to expected URL; CONFIRM_PUSH=no still aborts
  & git remote set-url origin "http://example.invalid/other/repo.git"
  $env:CONFIRM_REMOTE = "yes"
  $env:CONFIRM_PUSH = "no"
  $httpReset = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_REMOTE -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $originAfterReset = (& git remote get-url origin).Trim()
  Assert-Check "HTTP origin mismatch confirmed resets origin to expected URL" ($originAfterReset -eq $expectedTempOrigin -and $httpReset.Out -match 'resetting fetch origin to expected URL')
  Assert-Check "HTTP origin reset still respects CONFIRM_PUSH=no abort" ($httpReset.Code -ne 0 -and $httpReset.Out -match 'CONFIRM_PUSH=no')
  & git remote set-url origin $remote

  $env:CONFIRM_REMOTE = "yes"
  $env:CONFIRM_PUSH = "yes"
  $pushClean = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_REMOTE -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $remoteHead = Get-RemoteRef $remote "refs/heads/feature/guardrail-test"
  Assert-Check "Clean branch push of existing commits exit 0 (with CONFIRM_REMOTE=yes)" ($pushClean.Code -eq 0) "exit=$($pushClean.Code) out=$($pushClean.Out)"
  Assert-Check "Clean branch push pushed HEAD to bare remote" ($remoteHead -eq $headBeforePush) "remote=$remoteHead local=$headBeforePush"
  Assert-Check "Push confirmation prints resolved origin target" ($pushClean.Out -match 'PUSH-TARGET\] branch=feature/guardrail-test origin=')

  # DryRun leaves remote untouched after a new commit exists
  Set-Content -LiteralPath "dryrun-ahead.txt" -Value "ahead" -Encoding UTF8
  & git add -- dryrun-ahead.txt
  & git commit -q -m "test: ahead commit"
  $remoteHashBefore = Get-RemoteRef $remote "refs/heads/feature/guardrail-test"
  $localAhead = (& git rev-parse HEAD).Trim()
  $dry2 = Invoke-PushScript $scriptPath "-DryRun"
  $remoteHashAfter = Get-RemoteRef $remote "refs/heads/feature/guardrail-test"
  Assert-Check "DryRun with pending commits leaves remote untouched" ($dry2.Code -eq 0 -and $remoteHashBefore -eq $remoteHashAfter -and $dry2.Out -match 'Pending commits in push range: [1-9]')
  Assert-Check "DryRun lists pending ahead commit without pushing" ($remoteHashAfter -ne $localAhead)

  # Push confirmation abort keeps remote unchanged
  $env:CONFIRM_REMOTE = "yes"
  $env:CONFIRM_PUSH = "no"
  $abortPush = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_REMOTE -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $remoteHashAbort = Get-RemoteRef $remote "refs/heads/feature/guardrail-test"
  Assert-Check "CONFIRM_PUSH=no aborts push and leaves remote unchanged" ($abortPush.Code -ne 0 -and $remoteHashAbort -eq $remoteHashBefore -and $abortPush.Out -match 'Not pushed')

  # I3. Sensitive commit in push range blocks push
  & git switch -q -c feature/leak-test
  Set-Content -LiteralPath "range_secret.txt" -Value $dbPassLine -Encoding UTF8
  & git add -- range_secret.txt
  & git commit -q -m "test: committed sensitive content"
  $env:CONFIRM_PUSH = "yes"
  $rangeBlock = Invoke-PushScript $scriptPath ""
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $remoteLeakRef = Get-RemoteRef $remote "refs/heads/feature/leak-test"
  Assert-Check "Blocks push when a pending commit contains sensitive content" ($rangeBlock.Code -ne 0 -and $rangeBlock.Out -match 'Sensitive content detected in commits to be pushed')
  Assert-Check "Blocked sensitive branch was not pushed to remote" ([string]::IsNullOrWhiteSpace($remoteLeakRef))

  # I4. Main push guard + CONFIRM_MAIN_PUSH=no abort
  & git switch -q main
  Set-Content -LiteralPath "main_only.txt" -Value "main change" -Encoding UTF8
  & git add -- main_only.txt
  & git commit -q -m "test: main ahead commit"
  $env:CONFIRM_MAIN_PUSH = "no"
  $env:CONFIRM_PUSH = "yes"
  $mainAbort = Invoke-PushScript $scriptPath "-AllowMain"
  Remove-Item Env:CONFIRM_MAIN_PUSH -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $remoteMainRef = Get-RemoteRef $remote "refs/heads/main"
  Assert-Check "AllowMain still requires CONFIRM_MAIN_PUSH / main confirmation" ($mainAbort.Code -ne 0 -and $mainAbort.Out -match 'CONFIRM_MAIN_PUSH=no')
  Assert-Check "Aborted main push leaves remote main absent" ([string]::IsNullOrWhiteSpace($remoteMainRef))

  # I4b. Successful main push only with -AllowMain + CONFIRM_MAIN_PUSH=yes + CONFIRM_REMOTE=yes + CONFIRM_PUSH=yes
  $env:CONFIRM_REMOTE = "yes"
  $env:CONFIRM_MAIN_PUSH = "yes"
  $env:CONFIRM_PUSH = "yes"
  $mainPush = Invoke-PushScript $scriptPath "-AllowMain"
  Remove-Item Env:CONFIRM_REMOTE -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_MAIN_PUSH -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  $remoteMainPushed = Get-RemoteRef $remote "refs/heads/main"
  $localMainPushed = (& git rev-parse HEAD).Trim()
  Assert-Check "AllowMain + confirmations pushes main successfully" ($mainPush.Code -eq 0 -and $remoteMainPushed -eq $localMainPushed) "exit=$($mainPush.Code) out=$($mainPush.Out)"

  # I5. Pending commit message scan blocks credential-like message in an existing commit
  & git switch -q -c feature/commit-message
  Set-Content -LiteralPath "message_test.txt" -Value "normal change" -Encoding UTF8
  & git add -- message_test.txt
  & git commit -q -m ("test commit " + $credLine)
  $msgPendingDry = Invoke-PushScript $scriptPath "-DryRun"
  Assert-Check "Detects credential-like message in pending commit" ($msgPendingDry.Code -eq 1 -and $msgPendingDry.Out -match '\[Secret\] <commit-message:[0-9a-f]+> \(credential-assignment\)')

  # I6. AllowSensitive positive path (with explicit CONFIRM_SENSITIVE=yes) commits and scans without blocking
  & git switch -q -c feature/allow-sensitive main
  Set-Content -LiteralPath "sensitive_ok.txt" -Value $dbPassLine -Encoding UTF8
  $env:CONFIRM_STAGE = "yes"
  $env:COMMIT_MSG = "test: allow sensitive override"
  $env:CONFIRM_SENSITIVE = "yes"
  $allowRun = Invoke-PushScript $scriptPath "-Paths sensitive_ok.txt -NoPush -AllowSensitive"
  Remove-Item Env:CONFIRM_STAGE -ErrorAction SilentlyContinue
  Remove-Item Env:COMMIT_MSG -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_SENSITIVE -ErrorAction SilentlyContinue
  $allowMsg = (& git log -1 --pretty=%s)
  $allowFiles = @(& git show --name-only --pretty=format: HEAD | Where-Object { $_ -ne "" })
  Assert-Check "AllowSensitive + CONFIRM_SENSITIVE=yes commits sensitive file" ($allowRun.Code -eq 0 -and $allowMsg -eq "test: allow sensitive override" -and ($allowFiles -contains "sensitive_ok.txt")) "exit=$($allowRun.Code) out=$($allowRun.Out)"

  # J. Pending commit symlink-mode (120000) detection without OS symlink privilege
  & git switch -q main
  $mainSha = (& git rev-parse HEAD).Trim()
  $linkBlob = ("target" | & git hash-object -w --stdin).Trim()
  $tmpIndex = Join-Path $temp "tmp-symlink-index"
  $env:GIT_INDEX_FILE = $tmpIndex
  & git read-tree $mainSha
  & git update-index --add --cacheinfo 120000 $linkBlob "link_entry" 2>$null
  $symTree = (& git write-tree).Trim()
  $symCommit = (& git commit-tree $symTree -p $mainSha -m "test: symlink mode entry").Trim()
  Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $tmpIndex -Force -ErrorAction SilentlyContinue
  & git update-ref refs/heads/feature/symlink-mode $symCommit
  & git symbolic-ref HEAD refs/heads/feature/symlink-mode
  & git read-tree $symCommit
  $symDry = Invoke-PushScript $scriptPath "-DryRun"
  Assert-Check "Detects mode-120000 symlink entry in pending commit" ($symDry.Code -eq 1 -and $symDry.Out -match '\[Symlink\] link_entry')

  Write-Host ""
  Write-Host "Summary: ok=$($script:pass) fail=$($script:fail) skip=$($script:skip)" -ForegroundColor Cyan
  if ($script:fail -gt 0) { exit 1 } else { exit 0 }
}
finally {
  Pop-Location
  Remove-Item Env:CONFIRM_STAGE -ErrorAction SilentlyContinue
  Remove-Item Env:COMMIT_MSG -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_PUSH -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_MAIN_PUSH -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_REMOTE -ErrorAction SilentlyContinue
  Remove-Item Env:CONFIRM_SENSITIVE -ErrorAction SilentlyContinue
  Remove-Item Env:GIT_INDEX_FILE -ErrorAction SilentlyContinue
  $junctionCleanup = Join-Path $temp "junction_dir"
  if (Test-Path -LiteralPath $junctionCleanup) { & cmd /c "rmdir `"$junctionCleanup`"" 2>$null }
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $remote -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $outside -Recurse -Force -ErrorAction SilentlyContinue
}
