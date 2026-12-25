# Bug Log — DOAU Reporting Pipeline

## BUG-001: Bảng native PPTX chỉ rộng ~50% card
- **Date found**: 2026-12-24
- **Severity**: High
- **Status**: Fixed
- **Symptoms**: Bảng trong PPTX hẹp hơn card khoảng một nửa dù HTML full width.
- **Root cause**: JS lấy `column_widths` bằng selector `tr:first-child th, tr:first-child td` — khớp cả hàng header `<thead>` lẫn hàng đầu `<tbody>` → danh sách width gấp đôi; exporter chuẩn hóa theo tổng nên mỗi cột còn ~50%.
- **Fix**: Dùng `t.querySelector('tr').querySelectorAll('th,td')` (đúng một hàng).
- **Prevention**: Test `test_exco_pptx_export.py` kiểm tra bảng native; ghi rõ trong `reporting-hub/pptx-native-export`.

## BUG-002: Embed font làm lỗi/khóa file tạm trên Windows
- **Date found**: 2026-12-24
- **Severity**: High
- **Status**: Fixed
- **Symptoms**: Sau khi thêm OOXML font embedding, file PPTX không ghi được/đọc lỗi trên Windows.
- **Root cause**: `tempfile.mkstemp()` mở file descriptor nhưng chưa đóng trước khi `zipfile.ZipFile(tmp_path, "w")` mở lại.
- **Fix**: Gọi `os.close(fd)` ngay sau `mkstemp`; ghi xong mới `os.replace`.
- **Prevention**: Giữ pattern trong `_embed_pptx_fonts`; test kiểm tra embedded fonts + ZIP đọc được.

## BUG-003: PowerPoint COM automation lỗi `0x80080005`
- **Date found**: 2026-12-24
- **Severity**: Medium
- **Status**: Mitigated (workaround)
- **Symptoms**: Tự động hóa `POWERPNT.EXE` thất bại `0x80080005 Server execution failed`.
- **Root cause**: COM server không khởi tạo được trong môi trường phiên hiện tại.
- **Fix**: Verify PPTX bằng LibreOffice headless (soffice) chuyển PDF rồi render PNG bằng PyMuPDF + kiểm tra font list.
- **Prevention**: Không đưa COM vào pipeline bắt buộc; ghi chú trong `reporting-hub/pptx-render-verify`.

## BUG-004: Đổi 15 → 13 slide để lại PNG cũ + footer/TOC lệch
- **Date found**: 2026-12-24
- **Severity**: Medium
- **Status**: Fixed
- **Symptoms**: Khi bỏ slide 14–15, `rendered_pages` vẫn còn `exco_slide_14/15.png`; TOC/footer vẫn hiển thị `/15`; tests còn expect 15.
- **Root cause**: Số slide rải rác ở `TOTAL_SLIDES`, TOC, `SLIDE_STYLE_VARS`, `run.py`, `exco_visual_review` defaults, tests; exporter đọc PNG theo thư mục nên ảnh stale có thể lọt.
- **Fix**: Cập nhật đồng bộ thành 13 ở các nơi trên; xóa builder Decisions/Appendix; TOC còn 5 nhóm + Report Basis (grid 3 hàng); xóa PNG stale trước khi regenerate; test/visual review 13/13 PASS.
- **Prevention**: Checklist "khi đổi số slide" trong `reporting-hub/pptx-native-export/NOTES.md`; luôn kiểm tra list PNG sau regenerate.

## BUG-005: Aging scope override làm buckets lệch `totals` nguồn
- **Date found**: 2026-12-25
- **Severity**: High
- **Status**: Fixed (branch `fix/workflow-pipeline-hardening`)
- **Symptoms**: `ar_aging.interco_buckets`/`third_party_buckets` khác `ar_aging.totals` sau khi áp dụng explicit scope override; reconcile cũ chỉ kiểm tra tổng bucket = reported total nên lỗi không bị chặn.
- **Root cause**: Scope intercompany hardcode trong code; `totals` vẫn giữ summary nguồn trong khi buckets đã reclassify; thiếu invariant giữa scoped totals, reported summary và override delta.
- **Fix**: Đưa scope ra `aging_scope.json`; thêm `scoped_summary`, `reported_summary`, `scope_overrides`; reconcile reported → scoped kèm override delta; tách rõ `totals` chỉ còn bucket totals.
- **Prevention**: Test invariant trong `test_aging_scope.py`/pipeline extract; checklist yêu cầu reconcile cả summary totals lẫn bucket totals khi có scope override.

## BUG-006: Dòng aging net 0 nhưng có bucket offset bị bỏ khỏi Viz
- **Date found**: 2026-12-25
- **Severity**: Medium
- **Status**: Fixed (branch `fix/workflow-pipeline-hardening`)
- **Symptoms**: Một số dòng aging có total = 0/current = 0 nhưng bucket 1–30/31–60 hoặc 61–90/>90 offset nhau bị builder bỏ qua, làm phân bổ bucket lệch dù tổng không đổi.
- **Root cause**: Điều kiện skip chỉ kiểm tra current/total/over90 thay vì toàn bộ 6 bucket.
- **Fix**: Chỉ skip khi tất cả bucket current/1–30/31–60/61–90/>90/total đều bằng 0.
- **Prevention**: Regression test layout/zero-net row qua pipeline verification; ghi nhớ khi thêm điều kiện skip dữ liệu tài chính phải xét toàn bộ bucket.
