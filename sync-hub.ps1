# Sync Hub Script — Cập nhật tất cả repos trong Skill & MCP Hub

# ============================================================
# sync-hub.ps1
# Chạy: powershell -ExecutionPolicy Bypass -File sync-hub.ps1
# Hoặc: .\sync-hub.ps1
# ============================================================

$hubRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

Write-Host ""
Write-Host "🔄 Skill & MCP Hub Sync — $timestamp" -ForegroundColor Cyan
Write-Host "=" * 55 -ForegroundColor DarkGray

# Repos to sync (folder name + display name)
$repos = @(
    @{ Path = "agent-skills\agent-skills";          Name = "Agent Skills (React/Vercel)" },
    @{ Path = "awesome-agent-skills\awesome-agent-skills";  Name = "Awesome Agent Skills (VoltAgent)" },
    @{ Path = "ponytail\ponytail";              Name = "Ponytail (anti-bloat v5+)" }
)

$success = 0
$failed  = 0

foreach ($repo in $repos) {
    $fullPath = Join-Path $hubRoot $repo.Path
    if (Test-Path (Join-Path $fullPath ".git")) {
        Write-Host "`n📦 $($repo.Name)..." -ForegroundColor Yellow -NoNewline
        Push-Location $fullPath
        $result = git pull origin main 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✅" -ForegroundColor Green
            $success++
        } else {
            # Try master branch fallback
            $result2 = git pull origin master 2>&1
            if ($LASTEXITCODE -eq 0) {
                Write-Host " ✅ (master)" -ForegroundColor Green
                $success++
            } else {
                Write-Host " ⚠️  (up-to-date or error)" -ForegroundColor DarkYellow
                $failed++
            }
        }
        Pop-Location
    } else {
        Write-Host "`n⏭️  $($repo.Name) — not a git repo, skipping" -ForegroundColor DarkGray
    }
}

Write-Host ""
Write-Host "=" * 55 -ForegroundColor DarkGray
Write-Host "✅ Synced: $success  |  ⚠️  Issues: $failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })
Write-Host "📁 Hub root: $hubRoot" -ForegroundColor DarkGray
Write-Host "🕐 Done at: $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor DarkGray
Write-Host ""
