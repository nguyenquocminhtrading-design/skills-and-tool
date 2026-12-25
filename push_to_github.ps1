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

function Test-ReparseInPath([string]$FullPath) {
  if (-not $FullPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
  $rel = $FullPath.Substring($rootPrefix.Length)
  $current = $rootFull
  foreach ($seg in ($rel -split '[\\/]')) {
    if ([string]::IsNullOrEmpty($seg) -or $seg -eq '.') { continue }
    $current = Join-Path $current $seg
    if (Test-Path -LiteralPath $current) {
      $item = Get-Item -LiteralPath $current -Force
      if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { return $true }
    }
  }
  return $false
}

function Resolve-ExplicitFile([string]$Value) {
  if ([string]::IsNullOrWhiteSpace($Value)) { throw "Empty -Paths value is not allowed." }
  if ($Value -match '[\*\?]') { throw "Wildcard/pathspec is not allowed in -Paths: $Value" }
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
  if (Test-ReparseInPath $full) {
    throw "Symlink/junction/reparse point is not allowed in path: $Value"
  }
  return $full.Substring($rootPrefix.Length).Replace('\', '/')
}

function Get-ChangedPaths {
  $raw = (& git -c core.quotepath=false status --porcelain=v1 -z --untracked-files=all | Out-String)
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
  $raw = (& git -c core.quotepath=false diff --cached --name-only -z | Out-String)
  if ($LASTEXITCODE -ne 0) { throw "git diff --cached failed" }
  return @($raw -split [char]0 | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.TrimEnd("`r", "`n").Replace('\', '/') })
}

function Get-OriginPushUrls {
  $raw = @(& git remote get-url --push --all origin 2>$null)
  if ($LASTEXITCODE -ne 0 -or $raw.Count -eq 0) { return @() }
  return @($raw | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function Get-GitlinkEntries {
  return @(& git ls-files -s | Where-Object { $_ -match '^160000\s' })
}

function Get-StagedEntries([string[]]$RelativePaths) {
  $lsArgs = @('--literal-pathspecs', 'ls-files', '-s', '-z', '--') + $RelativePaths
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

function Get-BlobSize([string]$Sha) {
  $raw = (& git cat-file -s $Sha).Trim()
  if ($LASTEXITCODE -ne 0) { throw "git cat-file -s failed for $Sha" }
  return [int64]$raw
}

function Get-PushRangeExcludes([string]$Branch) {
  $candidates = @("refs/remotes/origin/$Branch", "refs/remotes/origin/main", "refs/remotes/origin/master")
  foreach ($ref in $candidates) {
    & git rev-parse --verify --quiet $ref *> $null
    if ($LASTEXITCODE -eq 0) { return @($ref) }
  }
  return @()
}

function Get-PendingCommits([string]$Branch) {
  $excl = @(Get-PushRangeExcludes $Branch)
  $rvArgs = @('rev-list', 'HEAD')
  if ($excl.Count -gt 0) { $rvArgs += '--not'; $rvArgs += $excl }
  $commits = @(& git @rvArgs)
  if ($LASTEXITCODE -ne 0) { throw "git rev-list failed" }
  return $commits
}

$contentPatterns = @(
  @{ Cat = 'Secret'; Name = 'private-key'; Re = '-----BEGIN [A-Z ]*PRIVATE KEY-----' },
  @{ Cat = 'Secret'; Name = 'aws-access-key'; Re = 'AKIA[0-9A-Z]{16}' },
  @{ Cat = 'Secret'; Name = 'github-token'; Re = 'gh[pousr]_[A-Za-z0-9_]{20,}' },
  @{ Cat = 'Secret'; Name = 'api-key'; Re = 'sk-[A-Za-z0-9_-]{20,}' },
  @{ Cat = 'Secret'; Name = 'slack-token'; Re = 'xox[baprs]-[A-Za-z0-9-]{10,}' },
  @{ Cat = 'Secret'; Name = 'bearer-token'; Re = '(?i)\bbearer\s+[A-Za-z0-9._~+/=-]{20,}' },
  @{ Cat = 'Secret'; Name = 'uri-credentials'; Re = '://[^/\s:@]+:[^/\s@]+@' },
  @{ Cat = 'Secret'; Name = 'credential-assignment'; Re = '(?i)(?<![A-Za-z0-9])(?:pass(?:word|wd)?|pwd|secret|api[_-]?key|access[_-]?key|access[_-]?token|auth[_-]?token|client[_-]?secret|private[_-]?key|token|[A-Za-z0-9]+[_-]key)[A-Za-z0-9_.-]*["'']?\s*[:=]\s*(?:"[^"\r\n]{4,}"|''[^''\r\n]{4,}''|[^\s"''#;]{4,})' },
  @{ Cat = 'PII'; Name = 'email'; Re = '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}(?![A-Za-z0-9_-])(?![:/])' },
  @{ Cat = 'PII'; Name = 'vn-phone'; Re = '(?<!\d)(0\d{9}|\+84\d{9,10})(?!\d)' }
)
$maxScanBytes = 5MB
$protectedRe = '(^|/)(01_raw_drop|02_inputs|03_audit_check|04_reports|99_archive)(/|$)'

function Get-FindingsForPathBytes([string]$Rel, [byte[]]$Bytes, [string]$Mode, [bool]$Oversized = $false) {
  $findings = New-Object System.Collections.ArrayList
  $base = Split-Path -Leaf $Rel
  $lower = $Rel.ToLowerInvariant()
  $isEnvFile = (($base -match '(?i)(^\.env([-.]|$)|\.env$|\.env[.-]|^\.envrc$)') -and ($base -notmatch '(?i)(^|\.)env[.-]example$'))
  if ($isEnvFile -or $lower -match '\.(pem|key|p12|pfx|jks|keystore|ppk)$' -or $lower -match '(^|/)id_rsa' -or $lower -match '(^|/)(credentials?|secrets?)(\.|$)') {
    [void]$findings.Add([pscustomobject]@{ Category = 'SensitivePath'; Path = $Rel; Detail = 'secret/credential file name' })
    return @($findings)
  }
  if ($lower -match $protectedRe -or $lower -match '(^|/)extracted_data\.json$' -or $base -match '(?i)^DOAU[_-]' -or $lower -match '\.(xlsx|xlsm|xls|ods|tsv)$') {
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
  if ($Oversized -or ($null -ne $Bytes -and $Bytes.Length -gt $maxScanBytes)) {
    [void]$findings.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $Rel; Detail = 'file larger than 5 MB was not content-scanned' })
    return @($findings)
  }
  if ($null -eq $Bytes) { return @($findings) }
  if ($lower -match '\.csv$' -and ($Bytes.Length -gt 1MB -or $base -match '(?i)(doau|aging|ledger|revenue|sales|balance|profit|cash|inventory)')) {
    [void]$findings.Add([pscustomobject]@{ Category = 'FinancialData'; Path = $Rel; Detail = 'financial-looking CSV' })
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
      $probeBytes = $Bytes
      if ($Bytes.Length -gt 1MB) {
        $probeBytes = New-Object byte[] 1MB
        [Array]::Copy($Bytes, $probeBytes, 1MB)
      }
      $latin = [System.Text.Encoding]::GetEncoding(28591).GetString($probeBytes)
      $asciiStrings = ([regex]::Matches($latin, '[\x20-\x7E]{4,}') | ForEach-Object { $_.Value }) -join "`n"
      $decoded = $null
      if ($probeBytes.Length -ge 2) { $decoded = [System.Text.Encoding]::Unicode.GetString($probeBytes, 0, $probeBytes.Length - ($probeBytes.Length % 2)) }
      $text = (($decoded + "`n") + $asciiStrings)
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
    if (Test-ReparseInPath $full) {
      [void]$all.Add([pscustomobject]@{ Category = 'Symlink'; Path = $rel; Detail = 'symlink/junction/reparse point is not allowed' })
      continue
    }
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    $fi = Get-Item -LiteralPath $full -Force
    if ($fi.Length -gt $maxScanBytes) {
      foreach ($f in @(Get-FindingsForPathBytes $rel $null '' $true)) { [void]$all.Add($f) }
      continue
    }
    $bytes = [System.IO.File]::ReadAllBytes($full)
    foreach ($f in @(Get-FindingsForPathBytes $rel $bytes '' $false)) { [void]$all.Add($f) }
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
    $size = Get-BlobSize $e.Sha
    if ($size -gt $maxScanBytes) {
      foreach ($f in @(Get-FindingsForPathBytes $e.Path $null $e.Mode $true)) { [void]$all.Add($f) }
      continue
    }
    $bytes = Get-GitBlobBytes $e.Sha
    foreach ($f in @(Get-FindingsForPathBytes $e.Path $bytes $e.Mode $false)) { [void]$all.Add($f) }
  }
  return @($all)
}

function Get-PendingEntries([string]$Branch) {
  $commits = @(Get-PendingCommits $Branch)
  $seen = @{}
  $entries = New-Object System.Collections.ArrayList
  foreach ($commit in $commits) {
    $raw = (& git diff-tree --root --no-commit-id --raw -z -r -m $commit | Out-String)
    if ($LASTEXITCODE -ne 0) { throw "git diff-tree failed for $commit" }
    $parts = $raw -split [char]0
    $i = 0
    while ($i -lt $parts.Count) {
      $meta = $parts[$i]
      $i++
      if ($null -eq $meta) { continue }
      $meta = $meta.TrimStart("`r", "`n").TrimEnd("`r", "`n")
      if ($meta -notmatch '^:(\d{6}) (\d{6}) ([0-9a-fA-F]+) ([0-9a-fA-F]+) ([A-Z][0-9]*)$') { continue }
      $newMode = $Matches[2]
      $newSha = $Matches[4]
      $status = $Matches[5]
      if ($i -ge $parts.Count) { break }
      $path1 = $parts[$i].TrimEnd("`r", "`n")
      $i++
      $paths = @($path1)
      if (($status.StartsWith('R') -or $status.StartsWith('C')) -and $i -lt $parts.Count) {
        $path2 = $parts[$i].TrimEnd("`r", "`n")
        $i++
        if (-not [string]::IsNullOrWhiteSpace($path2)) { $paths += $path2 }
      }
      if ($newMode -eq '000000') { continue }
      foreach ($p in $paths) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        $norm = $p.Replace('\', '/')
        $shortCommit = $commit.Substring(0, 7)
        $key = "$newMode|$newSha|$norm|$shortCommit"
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true
        [void]$entries.Add([pscustomobject]@{ Mode = $newMode; Sha = $newSha; Path = $norm; Commit = $shortCommit })
      }
    }
  }
  return @($entries)
}

function Read-AsciiLine([System.IO.Stream]$Stream) {
  $buf = New-Object System.Collections.Generic.List[byte]
  while ($true) {
    $b = $Stream.ReadByte()
    if ($b -lt 0) { break }
    if ($b -eq 10) { break }
    if ($b -ne 13) { [void]$buf.Add([byte]$b) }
  }
  return [System.Text.Encoding]::ASCII.GetString($buf.ToArray())
}

function Get-PendingFindings([string]$Branch) {
  $entries = @(Get-PendingEntries $Branch)
  $all = New-Object System.Collections.ArrayList
  foreach ($commit in @(Get-PendingCommits $Branch)) {
    $msgRaw = (& git log -1 --format=%B $commit | Out-String)
    if ($LASTEXITCODE -ne 0) { throw "git log failed for $commit" }
    foreach ($p in $contentPatterns) {
      if ([regex]::IsMatch($msgRaw, $p.Re)) {
        [void]$all.Add([pscustomobject]@{ Category = $p.Cat; Path = ("<commit-message:" + $commit.Substring(0, 7) + ">"); Detail = $p.Name; Commit = $commit.Substring(0, 7); Blob = '' })
      }
    }
  }
  $blobEntries = New-Object System.Collections.ArrayList
  foreach ($e in $entries) {
    $blobShort = if ($e.Sha.Length -ge 7) { $e.Sha.Substring(0, 7) } else { $e.Sha }
    if ($e.Mode -eq '120000') {
      [void]$all.Add([pscustomobject]@{ Category = 'Symlink'; Path = $e.Path; Detail = 'symlink in pending commit'; Commit = $e.Commit; Blob = $blobShort })
      continue
    }
    if ($e.Mode -eq '160000') {
      [void]$all.Add([pscustomobject]@{ Category = 'Gitlink'; Path = $e.Path; Detail = 'gitlink in pending commit'; Commit = $e.Commit; Blob = $blobShort })
      continue
    }
    if (($e.Mode -eq '100644' -or $e.Mode -eq '100755') -and ($e.Sha -notmatch '^0+$')) {
      [void]$blobEntries.Add($e)
    }
  }
  if ($blobEntries.Count -eq 0) { return @($all) }

  $uniqueShas = @($blobEntries | ForEach-Object { $_.Sha } | Select-Object -Unique)
  $sizeLines = @($uniqueShas | & git cat-file --batch-check='%(objectname) %(objectsize)')
  if ($LASTEXITCODE -ne 0) { throw "git cat-file --batch-check failed" }
  $sizes = @{}
  foreach ($line in $sizeLines) {
    if ($line -match '^([0-9a-fA-F]+) (\d+)$') { $sizes[$Matches[1].ToLowerInvariant()] = [int64]$Matches[2] }
  }

  $bySha = @{}
  $orderedShas = New-Object System.Collections.ArrayList
  foreach ($e in $blobEntries) {
    $shaKey = $e.Sha.ToLowerInvariant()
    if (-not $sizes.ContainsKey($shaKey)) {
      $blobShort = if ($shaKey.Length -ge 7) { $shaKey.Substring(0, 7) } else { $shaKey }
      [void]$all.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $e.Path; Detail = 'staged/pending blob metadata unavailable'; Commit = $e.Commit; Blob = $blobShort })
      continue
    }
    $size = [int64]$sizes[$shaKey]
    if ($size -gt $maxScanBytes) {
      $blobShort = if ($shaKey.Length -ge 7) { $shaKey.Substring(0, 7) } else { $shaKey }
      foreach ($f in @(Get-FindingsForPathBytes $e.Path $null $e.Mode $true)) {
        [void]$all.Add([pscustomobject]@{ Category = $f.Category; Path = $f.Path; Detail = $f.Detail; Commit = $e.Commit; Blob = $blobShort })
      }
      continue
    }
    if (-not $bySha.ContainsKey($shaKey)) {
      $bySha[$shaKey] = New-Object System.Collections.ArrayList
      [void]$orderedShas.Add($shaKey)
    }
    [void]$bySha[$shaKey].Add($e)
  }
  if ($orderedShas.Count -eq 0) { return @($all) }

  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $psi.FileName = 'git'
  $psi.Arguments = 'cat-file --batch'
  $psi.RedirectStandardInput = $true
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.UseShellExecute = $false
  $psi.CreateNoWindow = $true
  $proc = [System.Diagnostics.Process]::Start($psi)
  try {
    $stream = $proc.StandardOutput.BaseStream
    foreach ($sha in $orderedShas) {
      $proc.StandardInput.WriteLine($sha)
      $proc.StandardInput.Flush()
      $header = Read-AsciiLine $stream
      if ($header -notmatch '^([0-9a-fA-F]+) (\w+) (\d+)$') {
        $blobShort = if ($sha.Length -ge 7) { $sha.Substring(0, 7) } else { $sha }
        foreach ($e in $bySha[$sha]) {
          [void]$all.Add([pscustomobject]@{ Category = 'ReviewRequired'; Path = $e.Path; Detail = 'pending blob read failed'; Commit = $e.Commit; Blob = $blobShort })
        }
        continue
      }
      $objType = $Matches[2]
      $objSize = [int64]$Matches[3]
      if ($objSize -gt $maxScanBytes) { throw "Unexpected oversized blob in pending scan: $sha" }
      $ms = New-Object System.IO.MemoryStream
      $buf = New-Object byte[] 65536
      $remaining = $objSize
      while ($remaining -gt 0) {
        $want = [int][Math]::Min($buf.Length, $remaining)
        $read = $stream.Read($buf, 0, $want)
        if ($read -le 0) { throw "Unexpected EOF reading blob $sha" }
        $ms.Write($buf, 0, $read)
        $remaining -= $read
      }
      [void]$stream.ReadByte()
      $bytes = $ms.ToArray()
      if ($objType -eq 'blob') {
        foreach ($e in $bySha[$sha]) {
          $blobShort = if ($sha.Length -ge 7) { $sha.Substring(0, 7) } else { $sha }
          foreach ($f in @(Get-FindingsForPathBytes $e.Path $bytes $e.Mode $false)) {
            [void]$all.Add([pscustomobject]@{ Category = $f.Category; Path = $f.Path; Detail = $f.Detail; Commit = $e.Commit; Blob = $blobShort })
          }
        }
      }
    }
  } finally {
    try { $proc.StandardInput.Close() } catch { }
    try { $proc.WaitForExit(5000) | Out-Null } catch { }
    try { $proc.Dispose() } catch { }
  }
  return @($all)
}

function Show-Findings([object[]]$Findings) {
  if ($null -eq $Findings -or $Findings.Count -eq 0) {
    Write-Host "  [OK] No sensitive content found." -ForegroundColor Green
    return
  }
  Write-Host "  [BLOCK] Sensitive findings: $($Findings.Count)" -ForegroundColor Red
  foreach ($f in $Findings) {
    $extra = ""
    if ($f.PSObject.Properties.Name -contains 'Commit' -and $f.Commit) {
      $extra = " (commit=$($f.Commit)" + $(if ($f.PSObject.Properties.Name -contains 'Blob' -and $f.Blob) { ", blob=$($f.Blob)" } else { "" }) + ")"
    }
    Write-Host "    - [$($f.Category)] $($f.Path) ($($f.Detail))$extra" -ForegroundColor Yellow
  }
}

function Confirm-SensitiveOverride {
  if ($env:CONFIRM_SENSITIVE -eq "yes") { return $true }
  if ($env:CONFIRM_SENSITIVE -eq "no") { return $false }
  $ans = Read-Host "Sensitive content will be included. Type 'yes, include sensitive' to continue"
  return ($ans -eq "yes, include sensitive")
}

function Unstage-Candidates([string[]]$Candidates) {
  if ($Candidates -and $Candidates.Count -gt 0) {
    $resetArgs = @('--literal-pathspecs', 'reset', '-q', '--') + $Candidates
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
  $dryFindingsCount = 0
  if ($candidates.Count -gt 0) {
    $findings = @(Get-SensitiveFindings $candidates)
    $dryFindingsCount += $findings.Count
    Show-Findings $findings
  }
  $pendingCommits = @(Get-PendingCommits $branch)
  Write-Host "[DRYRUN] Pending commits in push range: $($pendingCommits.Count)" -ForegroundColor Yellow
  if ($pendingCommits.Count -gt 0) {
    $pendFindings = @(Get-PendingFindings $branch)
    $dryFindingsCount += $pendFindings.Count
    Show-Findings $pendFindings
  }
  Write-Host "[DRYRUN] git status:" -ForegroundColor Yellow
  & git status --short
  $dryBlockers = 0
  if ($gitlinkEntries.Count -gt 0) { $dryBlockers++ }
  if ($preStaged.Count -gt 0) { $dryBlockers++ }
  if ($onMain -and -not $AllowMain) { $dryBlockers++ }
  if ($onMain) { Write-Host "[DRYRUN] NOTE: non-dry-run would refuse to operate on '$branch' without -AllowMain." -ForegroundColor Yellow }
  if (($dryFindingsCount + $dryBlockers) -gt 0) {
    Write-Host "[DRYRUN] $dryFindingsCount finding(s), $dryBlockers blocker(s): a real run would be blocked (dry-run exit 1). No index/working-tree/remote changes were made." -ForegroundColor Yellow
    exit 1
  }
  Write-Host "[DRYRUN] Clean: a real run would not be blocked. No stage, no commit, no push, and no index/working-tree changes were made." -ForegroundColor Yellow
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
  if (Test-Path -LiteralPath $fullC -PathType Leaf) {
    if (Test-ReparseInPath $fullC) { throw "Candidate path contains symlink/junction/reparse point: $c" }
  }
}

$sensitiveOverrideConfirmed = $false
$committedNew = $false

if ($candidates.Count -eq 0) {
  Write-Host "[INFO] No working-tree changes to commit." -ForegroundColor Yellow
} else {
  Write-Host "Candidate files: $($candidates.Count)" -ForegroundColor Cyan
  foreach ($c in $candidates) { Write-Host "  - $c" }
  $findings = @(Get-SensitiveFindings $candidates)
  Show-Findings $findings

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
    $stageArgs = @('--literal-pathspecs', 'add', '--') + $candidates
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
      Write-Host "[INFO] Nothing staged after add." -ForegroundColor Yellow
      Unstage-Candidates $candidates
    } else {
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

      & git diff --cached --quiet
      if ($LASTEXITCODE -eq 0) {
        Write-Host "[INFO] Nothing staged after add." -ForegroundColor Yellow
        Unstage-Candidates $candidates
      } else {
        Write-Host "[STAGED] git diff --cached --stat:" -ForegroundColor Cyan
        & git diff --cached --stat

        if (-not [string]::IsNullOrWhiteSpace($env:COMMIT_MSG)) {
          $msg = $env:COMMIT_MSG
        } else {
          $msg = Read-Host "Commit message (blank = 'update')"
        }
        if ([string]::IsNullOrWhiteSpace($msg)) { $msg = "update" }

        $msgFindings = New-Object System.Collections.ArrayList
        foreach ($p in $contentPatterns) {
          if ([regex]::IsMatch($msg, $p.Re)) {
            [void]$msgFindings.Add([pscustomobject]@{ Category = $p.Cat; Path = '<commit-message>'; Detail = $p.Name })
          }
        }
        if ($msgFindings.Count -gt 0) {
          Show-Findings $msgFindings
          if (-not $AllowSensitive) { throw "Sensitive content detected in commit message; commit blocked." }
          if (-not $sensitiveOverrideConfirmed -and -not (Confirm-SensitiveOverride)) { throw "Sensitive commit message not approved; commit aborted." }
        }

        Write-Host "[COMMIT] Creating commit..." -ForegroundColor Cyan
        & git commit -m $msg
        if ($LASTEXITCODE -ne 0) { throw "git commit failed" }
        $committedNew = $true
      }
    }
  } catch {
    Unstage-Candidates $candidates
    throw
  }
}

$pendingCommits = @(Get-PendingCommits $branch)
if ($pendingCommits.Count -eq 0) {
  if ($committedNew) {
    Write-Host "[INFO] Commit created but no pending commits ahead of tracked base." -ForegroundColor Yellow
  } else {
    Write-Host "[INFO] Nothing to commit or push." -ForegroundColor Yellow
  }
  exit 0
}

Write-Host "[SCAN] Pending commits in push range: $($pendingCommits.Count)" -ForegroundColor Cyan
$pendingFindings = @(Get-PendingFindings $branch)
if ($pendingFindings.Count -gt 0) {
  Show-Findings $pendingFindings
  $blockedKinds = @($pendingFindings | Where-Object { $_.Category -eq 'Symlink' -or $_.Category -eq 'Gitlink' })
  if ($blockedKinds.Count -gt 0) {
    throw "Symlink/gitlink entry found in commits to be pushed; rewrite/remove before pushing."
  }
  if (-not $AllowSensitive) {
    throw "Sensitive content detected in commits to be pushed; push blocked."
  }
  if (-not $sensitiveOverrideConfirmed -and -not (Confirm-SensitiveOverride)) {
    Write-Host "Push aborted (sensitive commits not approved)." -ForegroundColor Yellow
    exit 1
  }
} else {
  Write-Host "  [OK] Pending commits scan clean." -ForegroundColor Green
}

if ($NoPush) {
  if ($committedNew) {
    Write-Host "[NO-PUSH] Committed locally on '$branch'; not pushed." -ForegroundColor Yellow
  } else {
    Write-Host "[NO-PUSH] Pending commits scanned; not pushed." -ForegroundColor Yellow
  }
  exit 0
}

if ($onMain) {
  if ($env:CONFIRM_MAIN_PUSH -ne "yes") {
    if ($env:CONFIRM_MAIN_PUSH -eq "no") {
      Write-Host "Main push aborted (CONFIRM_MAIN_PUSH=no)." -ForegroundColor Yellow
      exit 1
    }
    $ans = Read-Host "Push directly to '$branch'? Type yes to confirm this explicit main push"
    if ($ans -ne "yes") {
      Write-Host "Not pushed (main confirmation declined)." -ForegroundColor Yellow
      exit 1
    }
  }
}

$currentOrigin = $null
$pushUrls = @()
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

if ($currentOrigin) {
  $pushUrls = @(Get-OriginPushUrls)
  if ($pushUrls.Count -eq 0) { $pushUrls = @($currentOrigin) }
  $originMismatch = ($currentOrigin -ne $expectedOrigin) -or ($pushUrls.Count -ne 1) -or ($pushUrls[0] -ne $expectedOrigin)
  if ($originMismatch) {
    Write-Host "[WARN] Fetch origin: $currentOrigin | Effective push URL(s): $($pushUrls -join ', ') | Expected: $expectedOrigin" -ForegroundColor Yellow
    if ($env:CONFIRM_REMOTE -ne "yes") {
      throw "Origin differs from expected ($expectedOrigin). Re-run with CONFIRM_REMOTE=yes to explicitly allow/change it."
    }
    if (($currentOrigin -match '^(?i)(https?)://') -and ($currentOrigin -ne $expectedOrigin)) {
      Write-Host "[WARN] Confirmed HTTP origin mismatch; resetting fetch origin to expected URL." -ForegroundColor Yellow
      & git remote set-url origin $expectedOrigin
      if ($LASTEXITCODE -ne 0) { throw "git remote set-url failed" }
      $currentOrigin = $expectedOrigin
      $pushUrls = @(Get-OriginPushUrls)
      if ($pushUrls.Count -eq 0) { $pushUrls = @($currentOrigin) }
      if ($pushUrls.Count -ne 1 -or $pushUrls[0] -ne $expectedOrigin) {
        Write-Host "[WARN] Explicitly confirmed push URL override remains effective: $($pushUrls -join ', ')" -ForegroundColor Yellow
      }
    } else {
      Write-Host "[WARN] Explicitly confirmed origin/push URL mismatch accepted: fetch=$currentOrigin push=$($pushUrls -join ', ')" -ForegroundColor Yellow
    }
  }
} else {
  $currentOrigin = (& git remote get-url origin).Trim()
  $pushUrls = @(Get-OriginPushUrls)
  if ($pushUrls.Count -eq 0) { $pushUrls = @($currentOrigin) }
}
Write-Host "[PUSH-TARGET] branch=$branch origin=$currentOrigin push=$($pushUrls -join ',')" -ForegroundColor Cyan

if ($env:CONFIRM_PUSH -ne "yes") {
  if ($env:CONFIRM_PUSH -eq "no") {
    Write-Host "Not pushed (CONFIRM_PUSH=no)." -ForegroundColor Yellow
    exit 1
  }
  $ans = Read-Host "Push branch '$branch' to $currentOrigin now? Type yes to continue"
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
