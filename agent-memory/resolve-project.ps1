param(
  [string]$ProjectName,
  [string]$WorkspacePath
)

$ErrorActionPreference = "Stop"
$memoryRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$mapPath = Join-Path $memoryRoot "project-map.json"
$map = Get-Content -LiteralPath $mapPath -Raw -Encoding UTF8 | ConvertFrom-Json

$markerProject = $null
$workspaceMatch = $null

if ([string]::IsNullOrWhiteSpace($WorkspacePath)) {
  $WorkspacePath = (Get-Location).Path
}

if (-not [string]::IsNullOrWhiteSpace($WorkspacePath)) {
  $fullWorkspace = [System.IO.Path]::GetFullPath($WorkspacePath).TrimEnd('\')

  # 1. Marker file `.hub-project` in workspace or up to 5 ancestor directories
  $dir = $fullWorkspace
  for ($i = 0; $i -lt 6 -and -not [string]::IsNullOrWhiteSpace($dir); $i++) {
    $marker = Join-Path $dir ".hub-project"
    if (Test-Path -LiteralPath $marker -PathType Leaf) {
      $name = (Get-Content -LiteralPath $marker -TotalCount 1 -Encoding UTF8)
      if ($name) { $name = $name.Trim() }
      if ($name) { $markerProject = $name; break }
    }
    $parent = Split-Path -Parent $dir
    if ([string]::IsNullOrWhiteSpace($parent) -or $parent -eq $dir) { break }
    $dir = $parent
  }

  # 2. Workspace path match in project-map.json
  $match = $map.projects.PSObject.Properties | Where-Object {
    $_.Value.workspace -and
    [System.IO.Path]::GetFullPath($_.Value.workspace).TrimEnd('\') -eq $fullWorkspace
  } | Select-Object -First 1
  if ($match) { $workspaceMatch = $match.Name }
}

if ([string]::IsNullOrWhiteSpace($ProjectName)) {
  if ($markerProject) {
    $ProjectName = $markerProject
  } elseif ($workspaceMatch) {
    $ProjectName = $workspaceMatch
  } elseif (-not [string]::IsNullOrWhiteSpace($env:AGENT_PROJECT_NAME)) {
    $ProjectName = $env:AGENT_PROJECT_NAME
  }
}

if ([string]::IsNullOrWhiteSpace($ProjectName)) {
  Write-Error "Project cannot be resolved. Add a .hub-project marker, set workspace in project-map.json, or pass -ProjectName/-WorkspacePath."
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
