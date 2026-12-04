# Decision Log — AI CV Generator

## ADR-001: Kiến trúc Deterministic Rule-based + Ollama local fallback
- **Date**: 2026-11-05
- **Status**: Accepted
- **Context**: Cần sinh CV ATS từ JD mà không phụ thuộc cloud AI (dữ liệu cá nhân, phải chạy được offline, không lo crash khi Ollama chết).
- **Options considered**:
  1. Pure LLM pipeline (cloud API) — mạnh nhưng phụ thuộc mạng/chi phí/rủi ro PII
  2. Pure rule-based — ổn định nhưng tóm tắt cứng nhắc
  3. Rule-based lõi + Ollama local tối ưu tóm tắt/từ khóa, fallback 100% code
- **Decision**: Phương án 3 — code làm nền tảng cốt lõi, Ollama chỉ enhancement, có auto fallback.
- **Consequences**: ✅ Ổn định, offline-safe, PII không rời máy · ⚠️ Chất lượng tóm tắt phụ thuộc model local (qwen3.5:2b)

## ADR-002: Render PDF qua Microsoft Edge headless từ HTML template
- **Date**: 2026-11-05
- **Status**: Accepted
- **Context**: Cần PDF 1 trang A4 tái hiện 1:1 thiết kế Canva của file mẫu, đồng thời giữ chuẩn ATS (text selectable).
- **Options considered**:
  1. WeasyPrint / reportlab — kiểm soát layout khó, khó tái hiện CSS Canva
  2. Edge headless print-to-PDF từ `templates/cv_template.html` — CSS engine đầy đủ, ATS-friendly
- **Decision**: Edge headless, auto-detect đường dẫn (Edge x86/x64/Chrome/PATH), config qua `edge_path` trong config.yaml.
- **Consequences**: ✅ Pixel-fidelity cao với CSS · ✅ Text extract tốt cho ATS · ⚠️ Phụ thuộc browser đã cài trên máy

## ADR-003: master_profile.yaml là single source of truth
- **Date**: 2026-11-05
- **Status**: Accepted
- **Context**: Dữ liệu ứng viên cần duy nhất một nguồn để tránh lệch giữa code/template/output.
- **Decision**: Mọi track (FA/BA/Quant) sinh CV từ `profile/master_profile.yaml`; matcher chọn track theo Fit Score.
- **Consequences**: ✅ Sửa 1 chỗ, toàn hệ thống đồng bộ · ⚠️ Schema YAML là hợp đồng — đổi phải kiểm tra toàn bộ src/*
