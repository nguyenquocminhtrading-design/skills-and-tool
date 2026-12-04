# Checklist: Financial Accounting & Model Audit

Mọi phân tích BCTC, đối chiếu số liệu kế toán, hoặc mô hình định giá phải pass toàn bộ checklist này trước khi bàn giao.
**Ngưỡng trọng yếu (Materiality Threshold)**: Sai số tối đa cho phép `<= 0.01%`. Vượt ngưỡng -> **FAIL**.

---

## 1. Accounting Standard & Data Traceability
- [ ] Đã xác định rõ chuẩn mực áp dụng (**VAS** hay **IFRS / US GAAP**) và ghi chú các điểm khác biệt trọng yếu (nếu có, vd: IFRS 16, tỷ giá, đánh giá lại tài sản).
- [ ] **100% Traceability**: Mọi số liệu đầu vào đều có nguồn gốc rõ ràng (file BCTC, sheet/cell Excel), không hardcode.
- [ ] **Unit Consistency**: Đơn vị tính (VND, triệu VND, tỷ VND, USD) đồng nhất 100% xuyên suốt bảng tính và biểu đồ.

## 2. 3-Statement Reconciliation (Đối chiếu 3 báo cáo)
- [ ] **Balance Sheet Equation**: `Total Assets == Total Liabilities + Total Equity` cho mọi kỳ (sai số `<= 0.01%`).
- [ ] **Cash Flow Tie-out**: `Ending Cash (CFS) == Cash & Cash Equivalents (BS)` và `CFO + CFI + CFF (+ FX effect) == Net Change in Cash`.
- [ ] **Retained Earnings Roll-forward**: `Ending RE == Beginning RE + Net Income - Dividends` (hoặc giải trình đầy đủ phần điều chỉnh khác).
- [ ] **D&A Consistency**: Khấu hao trên IS/Thuyết minh khớp với phần cộng lại (add-back) trên CFO.

## 3. Debt, Working Capital & Tax Audit
- [ ] **Debt & Lease**: Tổng nợ vay ngắn/dài hạn (và nợ thuê tài chính theo IFRS 16 nếu có) khớp với thuyết minh; chi phí lãi vay phù hợp với dư nợ bình quân.
- [ ] **Working Capital ($\Delta NWC$)**: Kiểm tra đúng dấu (`+` khi tăng tài sản ngắn hạn làm giảm tiền, `-` khi tăng nợ ngắn hạn làm tăng tiền).
- [ ] **Effective Tax Rate**: Kiểm tra `Tax Expense / EBT` hợp lý so với thuế suất luật định (Statutory Tax Rate).

## 4. Financial Formulas & Valuation Audit
- [ ] **FCFF / FCFE**: Kiểm tra công thức chuẩn (`FCFF = EBIT*(1-t) + D&A - CapEx - ΔNWC`), không tính trùng hoặc bỏ sót hạng mục phi tiền mặt.
- [ ] **WACC & Terminal Value**: Kiểm tra trọng số `E/(D+E)` và `D/(D+E)` theo giá trị thị trường (hoặc mục tiêu), `g < WACC`, và `After-tax Cost of Debt = Kd * (1 - t)`.
