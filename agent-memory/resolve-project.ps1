param(
  [string]$ProjectName,
  [string]$WorkspacePath
)

$ErrorActionPreference = "Stop"
$memoryRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$mapPath = Join-Path $memoryRoot "project-map.json"
$map = Get-Content -LiteralPath $mapPath -Raw | ConvertFrom-Json

if ([string]::IsNullOrWhiteSpace($ProjectName)) {
  $ProjectName = $env:AGENT_PROJECT_NAME
}

if (-not [string]::IsNullOrWhiteSpace($WorkspacePath)) {
  $match = $map.projects.PSObject.Properties | Where-Object {
    $_.Value.workspace -and
    [System.IO.Path]::GetFullPath($_.Value.workspace).TrimEnd('\') -eq
      [System.IO.Path]::GetFullPath($WorkspacePath).TrimEnd('\')
  } | Select-Object -First 1

  if ($match) {
    $ProjectName = $match.Name
  }
}

if ([string]::IsNullOrWhiteSpace($ProjectName)) {
  Write-Error "Project cannot be resolved. Set AGENT_PROJECT_NAME or pass -ProjectName/-WorkspacePath."
  exit 2
}

$project = $map.projects.PSObject.Properties[$ProjectName]
if ($null -eq $project) {
  Write-Error "Unknown project: $ProjectName"
  exit 2
}

$result = [ordered]@{
  project = $ProjectName
  context = $null
  decisions = $null
  bugs = $null
}

foreach ($field in @("context", "decisions", "bugs")) {
  $relative = $project.Value.$field
  if ($relative) {
    $fullPath = Join-Path $memoryRoot $relative
    if (-not (Test-Path -LiteralPath $fullPath)) {
      Write-Error "Project $ProjectName has missing $field file: $relative"
      exit 1
    }
    $result[$field] = $fullPath
  }
}

$result | ConvertTo-Json -Depth 4
