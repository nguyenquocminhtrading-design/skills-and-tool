$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$failed = 0

function Write-Failure([string]$Message) {
  Write-Host "[FAIL] $Message" -ForegroundColor Red
  $script:failed++
}

function Write-Pass([string]$Message) {
  Write-Host "[PASS] $Message" -ForegroundColor Green
}

function Get-Json([string]$RelativePath) {
  $fullPath = Join-Path $root $RelativePath
  if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
    Write-Failure "Missing JSON file: $RelativePath"
    return $null
  }

  try {
    return Get-Content -LiteralPath $fullPath -Encoding UTF8 -Raw | ConvertFrom-Json
  } catch {
    Write-Failure "Invalid JSON in $RelativePath`: $($_.Exception.Message)"
    return $null
  }
}

function Test-InternalReference([string]$Reference, [string]$Context) {
  $clean = ($Reference -split "#")[0]
  if ([string]::IsNullOrWhiteSpace($clean)) {
    return
  }
  if ($clean -match "^https?://" -or $clean -match "^~/" -or $clean -match "^[A-Za-z]:[\\/]" ) {
    return
  }

  $clean = $clean.Replace("<project>", "_TEMPLATE")
  $fullPath = Join-Path $root $clean
  if (-not (Test-Path -LiteralPath $fullPath)) {
    Write-Failure "$Context references missing path: $Reference"
  }
}

function Test-RegistryObject($Object, [string]$Context) {
  if ($Object -is [System.Array]) {
    foreach ($item in $Object) {
      Test-RegistryObject $item $Context
    }
    return
  }
  if ($null -eq $Object -or $Object -isnot [PSCustomObject]) {
    return
  }

  foreach ($property in $Object.PSObject.Properties) {
    if ($property.Name -eq "path" -and $property.Value -is [string]) {
      $target = $property.Value
      if ($target.StartsWith("../")) {
        $fullPath = Join-Path (Join-Path $root "mcp-registry") $target
      } else {
        $fullPath = Join-Path $root $target
      }
      if (-not (Test-Path -LiteralPath $fullPath)) {
        Write-Failure "$Context has missing path: $target"
      }
    } elseif ($property.Value -is [PSCustomObject] -or $property.Value -is [System.Array]) {
      Test-RegistryObject $property.Value "$Context.$($property.Name)"
    }
  }
}

$manifest = Get-Json "hub-manifest.json"
$router = Get-Json "mcp-registry/hub-router.json"
$index = Get-Json "skills-index-summary.json"
$registry = Get-Json "mcp-registry/registry.json"

if ($manifest) {
  foreach ($file in $manifest.required_root_files) {
    if (Test-Path -LiteralPath (Join-Path $root $file)) {
      Write-Pass "Required root file: $file"
    } else {
      Write-Failure "Missing required root file: $file"
    }
  }

  foreach ($layer in $manifest.layers) {
    if ($layer.status -eq "active") {
      if ([string]::IsNullOrWhiteSpace($layer.entry)) {
        Write-Failure "Active layer $($layer.id) has no entry point"
      } elseif (Test-Path -LiteralPath (Join-Path $root $layer.entry)) {
        Write-Pass "Active layer $($layer.id): $($layer.name)"
      } else {
        Write-Failure "Active layer $($layer.id) entry is missing: $($layer.entry)"
      }
    } elseif ($layer.status -eq "unavailable") {
      if ($null -ne $layer.entry) {
        Write-Failure "Unavailable layer $($layer.id) must not define an entry point"
      } else {
        Write-Pass "Unavailable layer $($layer.id): $($layer.name)"
      }
    } else {
      Write-Failure "Unknown status for layer $($layer.id): $($layer.status)"
    }
  }
}

if ($index) {
  foreach ($skillProperty in $index.skills_catalog.PSObject.Properties) {
    Test-InternalReference $skillProperty.Value.path "Skill index $($skillProperty.Name)"
  }

  if ($registry) {
    Test-RegistryObject $registry "mcp-registry/registry.json"
  }
  foreach ($toolProperty in $index.essential_dev_tools.PSObject.Properties) {
    Test-InternalReference $toolProperty.Value "Essential tool $($toolProperty.Name)"
  }
}

if ($router) {
  if ($null -eq $router.default_route -or $null -eq $router.routes.$($router.default_route)) {
    Write-Failure "default_route does not exist"
  } else {
    Write-Pass "Default route: $($router.default_route)"
  }

  if ($null -eq $router.ambiguity_policy -or $null -eq $router.multi_intent) {
    Write-Failure "Router is missing ambiguity_policy or multi_intent"
  } else {
    Write-Pass "Router schema: ambiguity and multi-intent"
  }

  foreach ($routeProperty in $router.routes.PSObject.Properties) {
    $route = $routeProperty.Value
    if ($null -eq $route.priority -or $route.priority -isnot [int]) {
      Write-Failure "Route $($routeProperty.Name) has no integer priority"
    }
    if ($null -eq $route.protocol -or $route.protocol.PSObject.Properties.Count -eq 0) {
      Write-Failure "Route $($routeProperty.Name) has no protocol"
      continue
    }

    foreach ($step in $route.protocol.PSObject.Properties) {
      if ($step.Value -isnot [string]) {
        Write-Failure "Route $($routeProperty.Name) step $($step.Name) is not a string"
        continue
      }
      Test-InternalReference $step.Value "Route $($routeProperty.Name) step $($step.Name)"
    }
  }
}

$coreFiles = @(
  "AGENTS.md",
  "README.md",
  ".gitignore",
  "sync-hub.ps1",
  "verify-hub.ps1",
  "push_to_github.ps1",
  "mcp-registry/README.md",
  "mcp-registry/hub-router.json",
  "mcp-registry/registry.json",
  "agent-memory/projects/ai-cv-generator/context.md",
  "agent-memory/projects/vjc-corporate-fin/context.md",
  "agent-runtime/rules/01-task-contract.md",
  "agent-runtime/rules/02-change-safety.md",
  "agent-runtime/rules/14-independent-audit.md",
  "agent-runtime/rules/15-learning-metrics.md",
  "agent-runtime/templates/plan.md",
  "agent-runtime/templates/handoff.md",
  "evals/templates/handoff.md",
  "evals/templates/audit-report.md",
  "evals/checklists/agent-workflow.md",
  "evals/benchmarks/benchmark-log.md",
  "evals/test_audit_packet.py",
  "agent-runtime/tools/audit-packet.py",
  "web-design-hub/chart-design-standard/SKILL.md"
)

foreach ($file in $coreFiles) {
  $fullPath = Join-Path $root $file
  if (-not (Test-Path -LiteralPath $fullPath)) {
    Write-Failure "Missing core file: $file"
    continue
  }
  if (Select-String -LiteralPath $fullPath -Pattern "Users[\\/]+Acer" -Quiet) {
    Write-Failure "Hardcoded Acer path remains in $file"
  }
}

$referenceFiles = @(
  "AGENTS.md",
  "README.md",
  "prompt-library/SKILL.md",
  "orchestration-patterns/README.md",
  "agent-personas/README.md",
  "mcp-registry/README.md"
)

foreach ($file in $referenceFiles) {
  $fullPath = Join-Path $root $file
  if (-not (Test-Path -LiteralPath $fullPath)) {
    Write-Failure "Missing reference file: $file"
    continue
  }

  $content = Get-Content -LiteralPath $fullPath -Encoding UTF8 -Raw
  foreach ($match in [regex]::Matches($content, "(?<=\]\()[^)]+")) {
    $target = $match.Value.Trim().Trim("<", ">")
    if ($target.StartsWith("#") -or $target -match "^https?://" -or $target -match "^mailto:") {
      continue
    }
    if ($target.StartsWith("file:///")) {
      $target = [Uri]::UnescapeDataString($target.Substring(8))
    } elseif (-not [System.IO.Path]::IsPathRooted($target)) {
      $target = Join-Path (Split-Path -Parent $fullPath) $target
    }
    if (-not (Test-Path -LiteralPath $target)) {
      Write-Failure "$file has broken reference: $($match.Value)"
    }
  }
}

if ($failed -eq 0) {
  Write-Pass "Hub graph validation complete"
  exit 0
}

Write-Host "Hub validation failed with $failed error(s)." -ForegroundColor Red
exit 1
