# Project Context — AI CV Generator

## Project Overview
- **Name**: ATS CV Auto Generator — Nguyen Quoc Minh
- **Type**: Desktop/CLI tool + Streamlit Web UI (không phải SaaS)
- **Status**: In development (đã chạy được end-to-end, có outputs mẫu cho 3 JD test)
- **Workspace**: Not recorded; resolve with `agent-memory/resolve-project.ps1 -ProjectName ai-cv-generator`

## Tech Stack
- **Language**: Python 3.13 (không TypeScript — project thuần Python)
- **LLM**: Ollama local (`qwen3.5:2b` @ localhost:11434, timeout 45s, auto fallback 100% code khi offline)
- **UI**: Streamlit (`app.py`)
- **PDF render**: Microsoft Edge headless (auto-detect Edge x86/x64/Chrome/PATH) từ HTML template
- **Template**: `templates/cv_template.html` — chuẩn ATS 1 trang A4, tái hiện 1:1 phong cách Canva của `FA_Nguyen Quoc Minh.pdf`
- **Package manager**: chưa có requirements.txt/lockfile — chỉ dùng stdlib + streamlit; KHÔNG thêm package mới nếu chưa qua Ponytail 5 bước

## Key File Paths
- Config: `config.yaml` (Ollama host/model, paths)
- Pipeline: `src/pipeline.py` — ghép nối luồng xử lý
- JD parser: `src/jd_parser.py` — bóc tách thông tin & từ khóa JD
- Matcher: `src/matcher.py` — Fit Score, chọn Track (FA/BA/Quant), phát hiện Gaps
- Ollama client: `src/ollama_client.py` — kèm Auto Fallback
- Renderer: `src/renderer.py` — HTML → PDF qua Edge headless
- CLI: `src/cli.py` (đơn lẻ + `--batch`); batch script: `run_batch_test.bat`
- ⭐ Single source of truth dữ liệu ứng viên: `profile/master_profile.yaml`
- Inputs: `inputs/` (JD .txt/.md) · Outputs: `outputs/<Company>/` (CV PDF + MatchReport .md)
- Tests: `tests/JD_TestA/B/C` (Equity Research, Quant, BA)

## Conventions & Rules
1. Deterministic Rule-based làm nền tảng cốt lõi; Ollama chỉ tối ưu tóm tắt/từ khóa — KHÔNG phụ thuộc AI, phải chạy được khi offline.
2. Mọi chỉnh sửa dữ liệu ứng viên phải vào `profile/master_profile.yaml`, không hardcode trong code.
3. CV output bắt buộc: ATS-friendly, 1 trang A4, khớp template Canva gốc.
4. Giữ nguyên kiến trúc module hiện có (src/*) — không refactor lan man khi sửa bug (Ponytail).

## Do NOT
- [ ] Không thêm dependency mới mà không hoàn tất Ponytail 5-step check
- [ ] Không sửa `cv_template.html` làm mất chuẩn ATS / vỡ layout 1 trang
- [ ] Không gửi dữ liệu profile/JD lên service ngoài (dữ liệu cá nhân — chỉ dùng Ollama local)

## Current Focus
Hoàn thiện pipeline + kiểm thử với 3 JD test (Horizon Capital, QuantEdge, FinFlow); outputs đã có bản 2026-11-05.

## Known Issues
(chưa ghi nhận — bổ sung vào bugs.md khi phát hiện)
