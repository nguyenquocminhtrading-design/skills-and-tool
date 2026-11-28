$root = "c:\Users\Acer\Desktop\My carrer\skills and tool"
$checks = @(
  @{ Name = "1. guardrails"; Path = "$root\guardrails\AGENTS.md" },
  @{ Name = "2. ponytail"; Path = "$root\ponytail\AGENTS.md" },
  @{ Name = "3. agent-personas"; Path = "$root\agent-personas\README.md" },
  @{ Name = "4. cost-optimizer"; Path = "$root\cost-optimizer\SKILL.md" },
  @{ Name = "5. prompt-library"; Path = "$root\prompt-library\SKILL.md" },
  @{ Name = "6. orchestration-patterns"; Path = "$root\orchestration-patterns\README.md" },
  @{ Name = "7. web-design-hub"; Path = "$root\web-design-hub\SKILL.md" },
  @{ Name = "8. awesome-agent-skills"; Path = "$root\awesome-agent-skills\README.md" },
  @{ Name = "9. agent-skills"; Path = "$root\agent-skills\README.md" },
  @{ Name = "10. installed-codex-skills"; Path = "$root\installed-codex-skills\design-system-codex\SKILL.md" },
  @{ Name = "11. awesome-design-skills"; Path = "$root\awesome-design-skills\README.md" },
  @{ Name = "12. mcp-registry"; Path = "$root\mcp-registry\registry.json" },
  @{ Name = "13. awesome-mcp-servers"; Path = "$root\MCP\MCP\README.md" },
  @{ Name = "14. 100_github_repos"; Path = "$root\100_github_repos_chi_tiet_chuc_nang.md" },
  @{ Name = "15. evals"; Path = "$root\evals\README.md" },
  @{ Name = "16. agent-memory"; Path = "$root\agent-memory\SKILL.md" }
)

Write-Host "=== CHECKING ALL 16 HUB LAYERS ==="
$allPassed = $true
foreach ($c in $checks) {
  $exists = Test-Path $c.Path
  if ($exists) {
    Write-Host "[PASS] $($c.Name): Found"
  } else {
    Write-Host "[FAIL] $($c.Name): Not found ($($c.Path))"
    $allPassed = $false
  }
}

Write-Host "`n=== TESTING REGISTRY JSON VALIDITY ==="
try {
  $content = Get-Content "$root\mcp-registry\registry.json" -Raw
  $reg = $content | ConvertFrom-Json
  Write-Host "[PASS] registry.json is valid JSON with $($reg.quick_lookup.PSObject.Properties.Count) quick_lookup entries!"
} catch {
  Write-Host "[FAIL] registry.json parse error: $_"
  $allPassed = $false
}

if ($allPassed) {
  Write-Host "`n>>> ALL 16 LAYERS VERIFIED AND READY TO USE! <<<"
}
