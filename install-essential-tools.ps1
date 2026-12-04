<#
.SYNOPSIS
    Kiểm tra và hỗ trợ cài đặt 10 công cụ thiết yếu cho developer trên Windows.
.DESCRIPTION
    Đọc danh sách công cụ từ 10_essential_dev_repos.md và kiểm tra xem máy đã cài chưa.
    Hỗ trợ lệnh winget / npm để cài nhanh khi người dùng yêu cầu.
#>

[CmdletBinding()]
param (
    [switch]$InstallAll
)

$tools = @(
    @{ Name = "lazygit"; Command = "lazygit"; Install = "winget install jesseduffield.lazygit --accept-package-agreements --accept-source-agreements" },
    @{ Name = "jq"; Command = "jq"; Install = "winget install jqlang.jq --accept-package-agreements --accept-source-agreements" },
    @{ Name = "fzf"; Command = "fzf"; Install = "winget install junegunn.fzf --accept-package-agreements --accept-source-agreements" },
    @{ Name = "ripgrep"; Command = "rg"; Install = "winget install BurntSushi.ripgrep.MSVC --accept-package-agreements --accept-source-agreements" },
    @{ Name = "mitmproxy"; Command = "mitmproxy"; Install = "winget install mitmproxy.mitmproxy --accept-package-agreements --accept-source-agreements" },
    @{ Name = "act"; Command = "act"; Install = "winget install nektos.act --accept-package-agreements --accept-source-agreements" },
    @{ Name = "tldr"; Command = "tldr"; Install = "npm install -g tldr" },
    @{ Name = "hoppscotch-cli"; Command = "hopp"; Install = "npm install -g @hoppscotch/cli" },
    @{ Name = "commitizen"; Command = "cz"; Install = "npm install -g commitizen cz-conventional-changelog" },
    @{ Name = "biome"; Command = "biome"; Install = "npm install -g @biomejs/biome" }
)

Write-Host "=== KIỂM TRA TRẠNG THÁI 10 ESSENTIAL DEVELOPER TOOLS ===" -ForegroundColor Cyan

$missingTools = @()

foreach ($t in $tools) {
    $exists = Get-Command $t.Command -ErrorAction SilentlyContinue
    if ($exists) {
        Write-Host "  [OK] $($t.Name) ($($t.Command)): Đã cài đặt -> $($exists.Source)" -ForegroundColor Green
    } else {
        Write-Host "  [--] $($t.Name) ($($t.Command)): Chưa cài đặt" -ForegroundColor Yellow
        $missingTools += $t
    }
}

Write-Host "`nTổng kết: $(($tools.Count - $missingTools.Count))/$($tools.Count) công cụ đã có sẵn."

if ($missingTools.Count -gt 0) {
    if ($InstallAll) {
        Write-Host "`nĐang tiến hành cài đặt các công cụ còn thiếu..." -ForegroundColor Cyan
        foreach ($m in $missingTools) {
            Write-Host "Đang chạy: $($m.Install)" -ForegroundColor Yellow
            Invoke-Expression $m.Install
        }
    } else {
        Write-Host "`nĐể cài đặt các công cụ còn thiếu, bạn có thể chạy từng lệnh tương ứng:" -ForegroundColor Gray
        foreach ($m in $missingTools) {
            Write-Host "  $($m.Name): $($m.Install)" -ForegroundColor White
        }
        Write-Host "`nHoặc chạy: .\install-essential-tools.ps1 -InstallAll để cài tự động tất cả." -ForegroundColor Cyan
    }
} else {
    Write-Host "`nTuyệt vời! Toàn bộ 10 công cụ thiết yếu đã sẵn sàng trên máy của bạn!" -ForegroundColor Green
}
