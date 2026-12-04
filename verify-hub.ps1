$root = "c:\Users\Acer\Desktop\My carrer\skills and tool"
$checks = @(
  @{ Name = "1. guardrails"; Path = "$root\guardrails\AGENTS.md" },
  @{ Name = "2. ponytail"; Path = "$root\ponytail\AGENTS.md" },
  @{ Name = "3. agent-personas"; Path = "$root\agent-personas\README.md" },
  @{ Name = "3b. strategic-advisor persona"; Path = "$root\agent-personas\strategic-advisor.md" },
  @{ Name = "4. cost-optimizer"; Path = "$root\cost-optimizer\SKILL.md" },
  @{ Name = "4b. diff-only-protocol"; Path = "$root\cost-optimizer\diff-only-protocol.md" },
  @{ Name = "4c. context-pruning-rules"; Path = "$root\cost-optimizer\context-pruning-rules.md" },
  @{ Name = "5. prompt-library"; Path = "$root\prompt-library\SKILL.md" },
  @{ Name = "5b. strategic-business-advisory chain"; Path = "$root\prompt-library\chains\strategic-business-advisory.md" },
  @{ Name = "6. orchestration-patterns"; Path = "$root\orchestration-patterns\README.md" },
  @{ Name = "7. web-design-hub"; Path = "$root\web-design-hub\SKILL.md" },
  @{ Name = "7b. vision-to-code workflow"; Path = "$root\web-design-hub\vision-to-code\workflow.md" },
  @{ Name = "7c. bento-grid recipes"; Path = "$root\web-design-hub\modern-recipes\bento-grid.md" },
  @{ Name = "7d. saas-interactive-components"; Path = "$root\web-design-hub\modern-recipes\saas-interactive-components.md" },
  @{ Name = "8. awesome-agent-skills"; Path = "$root\awesome-agent-skills\README.md" },
  @{ Name = "8b. skills-index-summary"; Path = "$root\skills-index-summary.json" },
  @{ Name = "9. agent-skills"; Path = "$root\agent-skills\README.md" },
  @{ Name = "10. installed-codex-skills"; Path = "$root\installed-codex-skills\design-system-codex\SKILL.md" },
  @{ Name = "11. awesome-design-skills"; Path = "$root\awesome-design-skills\README.md" },
  @{ Name = "12. mcp-registry"; Path = "$root\mcp-registry\registry.json" },
  @{ Name = "12b. hub-router.json"; Path = "$root\mcp-registry\hub-router.json" },
  @{ Name = "13. awesome-mcp-servers"; Path = "$root\MCP\MCP\README.md" },
  @{ Name = "14. 100_github_repos"; Path = "$root\100_github_repos_chi_tiet_chuc_nang.md" },
  @{ Name = "14b. 10_essential_dev_repos"; Path = "$root\10_essential_dev_repos.md" },
  @{ Name = "14c. install-essential-tools script"; Path = "$root\install-essential-tools.ps1" },
  @{ Name = "15. evals"; Path = "$root\evals\README.md" },
  @{ Name = "15b. executive-artifact-template"; Path = "$root\evals\templates\executive-artifact-template.md" },
  @{ Name = "16. agent-memory"; Path = "$root\agent-memory\SKILL.md" }
)

Write-Host "=== CHECKING ALL EXPANDED OMNI-HUB LAYERS ===" -ForegroundColor Cyan
$allPassed = $true
foreach ($c in $checks) {
  $exists = Test-Path $c.Path
  if ($exists) {
    Write-Host "[PASS] $($c.Name): Found" -ForegroundColor Green
  } else {
    Write-Host "[FAIL] $($c.Name): Not found ($($c.Path))" -ForegroundColor Red
    $allPassed = $false
  }
}

Write-Host "`n=== TESTING JSON VALIDITY ===" -ForegroundColor Cyan
$jsonFiles = @(
  "$root\mcp-registry\registry.json",
  "$root\mcp-registry\hub-router.json",
  "$root\skills-index-summary.json"
)

foreach ($jf in $jsonFiles) {
  try {
    $content = Get-Content $jf -Raw
    $parsed = $content | ConvertFrom-Json
    Write-Host "[PASS] $(Split-Path $jf -Leaf): Valid JSON" -ForegroundColor Green
  } catch {
    Write-Host "[FAIL] $(Split-Path $jf -Leaf): Parse error: $_" -ForegroundColor Red
    $allPassed = $false
  }
}

if ($allPassed) {
  Write-Host "`n>>> ALL 28 CORE & EXPANDED ASSETS VERIFIED! ESSENTIAL DEV TOOLS READY! <<<" -ForegroundColor Green
}
