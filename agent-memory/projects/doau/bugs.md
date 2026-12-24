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
