param(
  [Parameter(Mandatory = $true, ValueFromPipeline = $true)][string]$InputText,
  [string]$HubRoot
)

$ErrorActionPreference = "Stop"

if (-not $HubRoot) {
  $orchestratorDir = Split-Path -Parent $MyInvocation.MyCommand.Path
  $runtimeDir = Split-Path -Parent $orchestratorDir
  $HubRoot = Split-Path -Parent $runtimeDir
}

$routerPath = Join-Path $HubRoot "mcp-registry\hub-router.json"
if (-not (Test-Path -LiteralPath $routerPath)) {
  Write-Error "Missing router file: $routerPath"
  exit 1
}
$router = Get-Content -LiteralPath $routerPath -Raw -Encoding UTF8 | ConvertFrom-Json

function Normalize-Text([string]$Text) {
  if ($null -eq $Text) { return "" }
  $t = $Text.Replace([char]0x0111, 'd').Replace([char]0x0110, 'D')
  $decomposed = $t.Normalize([System.Text.NormalizationForm]::FormD)
  $sb = New-Object System.Text.StringBuilder
  foreach ($ch in $decomposed.ToCharArray()) {
    $cat = [System.Globalization.CharUnicodeInfo]::GetUnicodeCategory($ch)
    if ($cat -ne [System.Globalization.UnicodeCategory]::NonSpacingMark) {
      [void]$sb.Append($ch)
    }
  }
  return ($sb.ToString().ToLowerInvariant() -replace '\s+', ' ').Trim()
}

function Resolve-HubPath([string]$Ref) {
  if ([string]::IsNullOrWhiteSpace($Ref)) { return $null }
  if ($Ref -match '^https?://' -or $Ref -match '^[A-Za-z]:[\\/]' -or $Ref -match '^~/') {
    return [ordered]@{ ref = $Ref; path = $Ref; exists = (Test-Path -LiteralPath ($Ref -replace '^~/', "$env:USERPROFILE\")) }
  }
  if ($Ref -match '<') {
    return [ordered]@{ ref = $Ref; path = $null; exists = $false; dynamic = $true }
  }
  $full = Join-Path $HubRoot ($Ref -replace '/', '\')
  return [ordered]@{ ref = $Ref; path = $full; exists = (Test-Path -LiteralPath $full) }
}

$inputNorm = Normalize-Text $InputText
$routeMatches = @()
$routeIndex = 0

foreach ($prop in $router.routes.PSObject.Properties) {
  $name = $prop.Name
  $route = $prop.Value
  $routeIndex++
  $priority = 0
  if ($null -ne $route.priority) { $priority = [int]$route.priority }

  $excluded = $false
  if ($route.negative_keywords) {
    foreach ($neg in @($route.negative_keywords)) {
      $negNorm = Normalize-Text $neg
      if ($negNorm -and $inputNorm.Contains($negNorm)) { $excluded = $true; break }
    }
  }
  if ($excluded) { continue }

  $matched = @()
  $keywordScore = 0
  if ($route.trigger_keywords) {
    foreach ($kw in @($route.trigger_keywords)) {
      $kwNorm = Normalize-Text $kw
      if ([string]::IsNullOrWhiteSpace($kwNorm)) { continue }
      $pattern = "(?<![\p{L}\p{N}])" + [regex]::Escape($kwNorm) + "(?![\p{L}\p{N}])"
      if ([regex]::IsMatch($inputNorm, $pattern)) {
        $matched += $kw
        $keywordScore += $kwNorm.Length
      }
    }
  }

  if ($matched.Count -gt 0) {
    $routeMatches += [pscustomobject]@{
      name           = $name
      priority       = $priority
      keywordScore   = $keywordScore
      matchedKeywords = $matched
      order          = $routeIndex
      route          = $route
    }
  }
}

$needsClarification = $false
$candidates = @()
$selected = $null

if ($routeMatches.Count -eq 0) {
  $defaultName = $router.default_route
  if ($defaultName -and $router.routes.PSObject.Properties[$defaultName]) {
    $selected = [pscustomobject]@{
      name           = $defaultName
      priority       = [int]$router.routes.$defaultName.priority
      keywordScore   = 0
      matchedKeywords = @()
      order          = 0
      route          = $router.routes.$defaultName
    }
  } else {
    Write-Error "No route matched and no valid default_route"
    exit 2
  }
} else {
  $sorted = @($routeMatches | Sort-Object @{ Expression = { $_.priority }; Descending = $true },
                                      @{ Expression = { $_.keywordScore }; Descending = $true },
                                      @{ Expression = { $_.order }; Ascending = $true })
  $selected = $sorted[0]
  if ($sorted.Count -gt 1) {
    $second = $sorted[1]
    if ($selected.priority -eq $second.priority -and $selected.keywordScore -eq $second.keywordScore) {
      $needsClarification = $true
      $candidates = @($sorted | Where-Object { $_.priority -eq $selected.priority -and $_.keywordScore -eq $selected.keywordScore } | ForEach-Object { $_.name })
    }
  }
}

$routeObj = $selected.route
$protocol = [ordered]@{}
if ($routeObj.protocol) {
  foreach ($step in $routeObj.protocol.PSObject.Properties) {
    if ($step.Value -is [string]) {
      $protocol[$step.Name] = Resolve-HubPath $step.Value
    }
  }
}

$confidence = "low"
if ($selected.keywordScore -ge 8 -or $selected.matchedKeywords.Count -ge 2) { $confidence = "high" }
elseif ($selected.keywordScore -gt 0) { $confidence = "medium" }

$result = [ordered]@{
  input               = $InputText
  normalized_input    = $inputNorm
  hub_root            = $HubRoot
  route               = $selected.name
  priority            = $selected.priority
  confidence          = $confidence
  matched_keywords    = @($selected.matchedKeywords)
  needs_clarification = $needsClarification
  candidates          = @($candidates)
  question            = if ($needsClarification) { "Yeu cau co the khop nhieu route: $($candidates -join ', '). Ban muon route nao?" } else { $null }
  persona             = if ($routeObj.persona) { Resolve-HubPath $routeObj.persona } else { $null }
  workflow            = if ($routeObj.workflow) { Resolve-HubPath $routeObj.workflow } else { $null }
  chain               = if ($routeObj.chain) { Resolve-HubPath $routeObj.chain } else { $null }
  checklist           = if ($routeObj.checklist) { Resolve-HubPath $routeObj.checklist } else { $null }
  output_template     = if ($routeObj.output_template) { Resolve-HubPath $routeObj.output_template } else { $null }
  skills              = if ($routeObj.skills) { @($routeObj.skills) } else { @() }
  agents              = if ($routeObj.agents) { @($routeObj.agents) } else { @() }
  protocol            = $protocol
}

$result | ConvertTo-Json -Depth 8
