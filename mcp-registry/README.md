# MCP Registry — Skill & MCP Hub

**Mục đích**: Index nhanh để tra cứu MCP server phù hợp theo task type, không cần đọc toàn bộ Awesome MCP Servers catalog.

## Cách dùng

1. **Tra nhanh**: Xem `quick_lookup` trong `registry.json` → tìm key task của bạn
2. **Chi tiết**: Mở entry tương ứng trong `registry.json` → xem `config_template`
3. **Full catalog**: [`../MCP/MCP/README.md`](../MCP/MCP/README.md)

## Thêm MCP Server mới

```json
// Thêm vào registry.json, đúng category:
"ten_server": {
  "package": "npm-package-name",
  "install": "npx -y npm-package-name",
  "env": ["ENV_VAR_1"],
  "use_when": "Mô tả khi nào dùng",
  "config_template": "configs/ten_server.json"
}
```

## Cấu hình vào Antigravity

Sau khi chọn server từ registry, thêm vào:
`C:\Users\Acer\.gemini\config\mcp_config.json`

```json
{
  "mcpServers": {
    "ten_server": {
      "command": "npx",
      "args": ["-y", "npm-package-name"],
      "env": { "ENV_VAR_1": "value" }
    }
  }
}
```

## Nguồn gốc
- MCP catalog: `../MCP/MCP/README.md` (Awesome MCP Servers)  
- 100 repos phân tích: `../100_github_repos_chi_tiet_chuc_nang.md`
- Ponytail (anti-bloat): `../ponytail/`
