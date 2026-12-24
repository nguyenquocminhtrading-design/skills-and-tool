# Notes — Visual Quality Gate: chấm điểm slide bằng số đo

> **Ngày:** 2026-12-24 · **Skill:** [`SKILL.md`](./SKILL.md) · **Nguồn:** `src/report/exco_visual_review.py`

## 1. Tư duy: "đẹp" phải đo được

Thay vì "nhìn thấy ổn", gate đo các tín hiệu khách quan ngay trong Chromium sau khi HTML render xong:

| Nhóm | Chỉ số | Câu hỏi trả lời |
| :--- | :--- | :--- |
| Mật độ | `content_fill_pct` | Slide có bị trống trải / quá loãng không? |
| Tỷ lệ hình ảnh | `visual_share_pct` | Bảng/chart/KPI có chiếm đủ diện tích không? |
| Chân slide | `bottom_gap_pct` | Có khoảng trống thừa sát đáy không? |
| Takeaway | `takeaway_share_pct` | Khối nhận xét có lấn quá nhiều không? |
| Chart | `chart_max_height_px` | Chart chính có đủ lớn để đọc không? |
| Chữ | `min_table_font_px`, `min_bullet_font_px` | Chữ bảng/bullet có quá nhỏ không? |
| Layout lỗi | `text_clip_count`, `overlap_count`, `overflow_count` | Có cắt chữ / đè / tràn biên không? |
| Cover | `cover_svg_count` | Cover có vô tình chứa SVG text (baked text) không? |

Cách đo xấp xỉ (đủ nhạy để bắt lỗi): tính **diện tích hợp nhất** (union area) của các rect
"sáng" (ink: text/card/chart/table...) trên vùng `.exco-body`, chia cho diện tích body.
`visual_share` dùng union của `table, svg, .kpi-strip, .stat-tile, .agenda-group, .card-heading, .takeaway`.
`bottom_gap` = khoảng từ đáy rect thấp nhất tới đáy body / chiều cao body.

## 2. Ngưỡng "hai tầng" (WARN vs FAIL)

- **Target** (đạt): ví dụ fill ≥ 75%, visual ≥ 55%, bottom gap ≤ 8%, takeaway ≤ 22%.
- **Boundary** (FAIL nếu tệ hơn): fill < 65%, visual < 45%, gap > 15%, takeaway > 30%, chart < 240px,
  table font < 10.5px, bullet font < 12px.
- Giữa target và boundary → WARN (không chặn pipeline nhưng hiện trong review để cải thiện).
- Clip/overlap/overflow > 0 → FAIL ngay.

```python
# đầu module exco_visual_review.py — đây là "default" đã khóa
MIN_CONTENT_FILL = 75.0;  WARN_CONTENT_FILL = 65.0
MIN_VISUAL_SHARE = 55.0;  WARN_VISUAL_SHARE = 45.0
MAX_BOTTOM_GAP = 8.0;     WARN_BOTTOM_GAP = 15.0
MAX_TAKEAWAY_SHARE = 22.0; WARN_TAKEAWAY_SHARE = 30.0
MIN_CHART_HEIGHT = 300.0; WARN_CHART_HEIGHT = 240.0
MIN_TABLE_FONT = 11.5;    FAIL_TABLE_FONT = 10.5
MIN_BULLET_FONT = 13.0;   FAIL_BULLET_FONT = 12.0
```

## 3. Phân loại slide

- `cover` (slide 1): chỉ check `cover_svg_count == 0`.
- `control` (slide 2 – TOC): bỏ qua visual share & chart; vẫn check fill, gap, lỗi layout.
- `data`: đa số slide còn lại — đủ bộ chỉ số.
- `chart_slides = {4, 5, ..., 13}`: check thêm chiều cao chart tối thiểu ≥ 300px.
- Tất cả đi kèm `expected_slides=13` — sai số slide là raise ngay.

> Khi thiết kế deck mới, hãy xác định lại `CONTROL_SLIDES` và `CHART_HEIGHT_SLIDES` cho phù hợp.

## 4. Cách gate vận hành

```python
reviews = review_exco_visuals(html, "exco_visual_review.md", "exco_visual_review.json", expected_slides=13)
# → ghi .md (bảng + bullet từng slide + FA takeaway) và .json (gate, thresholds, slides[])
# → nếu có slide FAIL: raise RuntimeError -> pipeline dừng
```

Sau khi export PPTX:
```python
check = check_pptx_structure(pptx, expected_slides=13)
record_pptx_check(md, json, check)
if not check["ok"]:
    raise RuntimeError("PPTX structural check failed: ...")
```

## 5. Cách đặt ngưỡng mặc định cho template mới

1. Có reference deck đã được duyệt → render/đo bằng cùng gate (hoặc script tạm) để biết phân bố thực tế.
2. Chọn target thấp hơn mức reference một chút (để có biên an toàn) và boundary fail đủ xa.
3. Đưa hằng số vào đầu module; thêm test:
   - test PASS với fixture đạt chuẩn;
   - test FAIL với slide rỗng (đảm bảo gate thực sự chặn).
4. Nối vào pipeline (`run.py`) để FAIL tự raise.
5. Khi điều chỉnh ngưỡng: ghi lý do + ngày vào plan/ADR; không hạ ngưỡng chỉ để pass.

## 6. Sổ tay xử lý khi FAIL

| Fail | Nguyên nhân hay gặp | Cách sửa |
| :--- | :--- | :--- |
| `content_fill` thấp | Thiếu card/chart hoặc body bị chia khoảng trống lớn | Tăng `flex-grow` cho card chính, giảm gap, thêm thông tin hữu ích (không nhồi chữ vô nghĩa) |
| `visual_share` thấp | Quá nhiều chữ, ít bảng/chart | Chuyển bớt bullet thành bảng/chart, tăng diện tích chart/table |
| `bottom_gap` cao | Nội dung co cụm phía trên | Cho card giãn (`flex: 1`), tăng chiều cao chart/bảng |
| `takeaway_share` cao | Khối analysis/bullet quá lớn | Rút gọn bullet, giảm font takeaway (có kiểm soát theo reference) |
| `text_clip` / `overflow` | Chữ dài, box hẹp, font quá lớn | Rút gọn nội dung, chỉnh font-size CSS vars/heading-size, tăng padding |
| `overlap` | Card/bullet đè nhau do thiếu chiều cao | Kiểm tra `flex-shrink`, giảm nội dung hoặc tăng chiều cao vùng |
| Chart height nhỏ | Chart card bị ép bởi takeaway/heading | Tăng `flex` chart hoặc giảm chiều cao takeaway |

## 7. Ghi nhớ

- Gate chạy trên HTML (browser) nhanh hơn nhiều so với mở PPTX; nhưng vẫn cần render PPTX kiểm tra cuối.
- Đừng xóa `exco_visual_review.*` cũ rồi quên regenerate — luôn tạo lại sau khi sửa layout.
- `record_pptx_check` append vào file `.md`; nên regenerate review từ đầu mỗi lần chạy để tránh trùng section.
