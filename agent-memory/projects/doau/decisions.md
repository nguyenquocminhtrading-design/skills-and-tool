# Decision Log — DOAU Reporting Pipeline (ADR)

## ADR-001: 13-slide Exco deck chuẩn (bỏ Decisions & Appendix)
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: Deck reference người dùng chỉnh có 13 slide nhưng TOC/footer còn ghi `/15`; cần chốt chuẩn.
- **Options considered**: (1) giữ 15 slide và bổ sung style cho slide 14–15; (2) chốt 13 slide, bỏ 2 slide cuối + sửa TOC/footer.
- **Decision**: Chọn 13 slide. `TOTAL_SLIDES = 13`; TOC 5 nhóm + Report Basis (6 card, 3 hàng); footer `X / 13`; xóa builder Decisions/Appendix; cập nhật tests, `run.py`, visual review defaults, README/plan.
- **Consequences**: Output khớp độ dài deck người dùng đã chỉnh; giảm 2 slide tổng hợp (nội dung vẫn nằm trong slide trước); phải regenerate artifacts và dọn PNG 14/15 cũ.

## ADR-002: PPTX native editable + embedded Aptos fonts
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: Người dùng cần sửa chữ/bảng trong PowerPoint; deck reference dùng Aptos/Aptos Bold nhưng máy khác có thể không cài font.
- **Decision**: Dựng native shape/text/table bằng python-pptx từ DOM geometry (Font run-level Aptos/Aptos Bold, line-height 1.2 exact pt, margin 0, cell margin 0.04in); chart là Plotly PNG `scale=3`; logo/nền cover là ảnh; hậu xử lý OOXML để nhúng `Aptos.fntdata` + `Aptos Bold.fntdata` (`embedTrueTypeFonts`, `embeddedFontLst`, rels, Content_Types).
- **Consequences**: PPTX sửa được, render ổn định bằng LibreOffice/PDF font list thấy Aptos; chart không sửa trực tiếp trong PPTX (phải regenerate từ spec); cần bảo trì code OOXML embed.

## ADR-003: Visual quality gate với ngưỡng khóa mặc định
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: Cần "chấm điểm" slide tự động và ngăn layout xấu lọt ra Exco.
- **Decision**: `exco_visual_review.review_exco_visuals` đo fill/visual share/bottom gap/takeaway share/chart height/font size/clip/overlap/overflow; 2 tầng ngưỡng WARN/FAIL; slide 2 control, slide 4–13 check chart; FAIL raise; ghi `.md/.json`; `check_pptx_structure` kiểm tra slide/cover/embedded fonts và append vào review.
- **Consequences**: Pipeline fail-fast khi layout lệch; phải cập nhật `expected_slides` + `CONTROL_SLIDES`/`CHART_HEIGHT_SLIDES` khi đổi cấu trúc deck; ngưỡng thay đổi phải có lý do + test.

## ADR-004: AI monthly summary — manual-only, separate file, source includes DOAU_Viz workbook
- **Date**: 2026-12-24
- **Status**: Accepted (Rev 2 plan)
- **Context**: User duyệt plan automation nhưng điều chỉnh: nguồn phải gồm workbook kiểm toán; output ra file riêng trước; vẫn chạy tay.
- **Decision**: P2A agent-on-demand; nguồn gồm `03_audit_check/<P>/DOAU_Viz_<P>.xlsx` (có sheet `Cash_Flow`), `extracted_data.json`, `exco_visual_review.json/.md`, 15→ nay 13 ảnh slide; output `04_reports/<P>/exco_ai_summary.md` + `.json`; chưa thêm slide vào PPTX; không scheduler/API ngoài.
- **Consequences**: An toàn dữ liệu, dễ duyệt tay; chưa tự động hoàn toàn; khi số slide đổi thành 13, số ảnh slide cung cấp cho summary cập nhật theo.

## ADR-005: Exco không xuất PDF; verify PPTX qua LibreOffice headless
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: Deliverable Exco là PPTX; PowerPoint COM automation lỗi `0x80080005` trên Windows.
- **Decision**: `render_multi_page_report(..., exco_mode=True, export_pdf=False)`; verify bằng LibreOffice headless → PDF → PyMuPDF PNG + kiểm tra font list.
- **Consequences**: Bỏ PDF Exco khỏi artifact; cần cài LibreOffice để verify thủ công; không phụ thuộc COM.

## ADR-006: Ghi lại kỹ năng pipeline thành `reporting-hub`
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: User muốn lưu kiến thức HTML render, PPTX native/embed font, Plotly, visual gate, pipeline tháng để học và tái dùng trong `skills-and-tool`.
- **Decision**: Tạo `reporting-hub/` (umbrella + 6 module, mỗi module `SKILL.md` + `NOTES.md`), đăng ký manifest/router/skill index/README, checklist `evals/checklists/report-deliverable.md`, memory patterns + project DOAU.
- **Consequences**: Agent sau tra cứu nhanh qua router/index; tài liệu phải cập nhật khi code/số slide đổi.

## ADR-007: Siết guardrail giảm rủi ro AI code (áp dụng cho DOAU)
- **Date**: 2026-12-24
- **Status**: Accepted
- **Context**: Audit 7 nguyên tắc giảm rủi ro AI code cho thấy hub còn thiếu contract/clarify, branch/commit nhỏ, audit lần 2 độc lập, metrics học từ lỗi và enforcement DOAU/push script.
- **Decision**: Thêm always-on rules `01-task-contract`, `02-change-safety`, `14-independent-audit`, `15-learning-metrics`; cập nhật `00-guardrails`, `13-testing`; mở rộng template plan/handoff/audit-report + checklist `agent-workflow`; thêm gate contract/branch/verify/review vào 5 workflow; host `opencode.jsonc` deny edit 5 vùng DOAU protected + ask `git add .`/`git add -A`; `push_to_github.ps1` chỉ stage đường dẫn tường minh, chặn push main mặc định, quét secret/PII/dữ liệu tài chính, `-DryRun` không đổi index.
- **Consequences**: Mọi task code tuân thủ contract -> branch -> verify -> independent review -> handoff/metrics; agent không sửa tay dữ liệu DOAU, chỉ chạy pipeline kèm gate; task high-risk (tiền) cần human sign-off + model khác nếu có.
