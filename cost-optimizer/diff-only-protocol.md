# Diff-Only Output Protocol

> **Quy Chuẩn Xuất Mã Nguồn Dạng Diff (Bắt Buộc)**
> Mục tiêu: Giảm 70% – 90% lượng Output Token, loại bỏ lỗi gián đoạn do max_tokens, tăng tốc độ phản hồi và giúp lập trình viên review thay đổi trong nháy mắt.

---

## 🚫 Lỗi Cấm Kỵ (Negative Rules)
1. **Tuyệt đối không in lại toàn bộ file** (> 40 dòng) khi chỉ chỉnh sửa một vài dòng mã hoặc thêm một hàm nhỏ.
2. **Không in lại các đoạn import, mock data hoặc boilerplate** nếu chúng không hề thay đổi.
3. Không tự ý format lại toàn bộ file (re-indentation) làm loãng nội dung thay đổi cốt lõi.

---

## ✅ 2 Định Dạng Xuất Chuẩn Được Chấp Thuận

### Định dạng 1: Git Unified Diff (Ưu tiên số 1 cho file chỉnh sửa)
Áp dụng khi sửa đổi, thêm hoặc bớt dòng trong một file hiện có.

```diff
--- a/src/components/PricingCard.tsx
+++ b/src/components/PricingCard.tsx
@@ -14,6 +14,8 @@
 export function PricingCard({ plan }: Props) {
+  const isPopular = plan.id === 'pro';
+
   return (
-    <div className="border p-4 rounded">
+    <div className={`border p-4 rounded ${isPopular ? 'border-primary ring-2' : ''}`}>
```

### Định dạng 2: Context-Anchored Code Blocks (Khối mã neo ngữ cảnh)
Áp dụng khi thêm hàm mới hoặc thay đổi một khối logic độc lập. Sử dụng comment `// ... existing code ...` để biểu thị phần giữ nguyên.

```tsx
// src/lib/api.ts

// ... existing code (imports & types) ...

export async function fetchUserData(userId: string) {
  // ... existing validation ...

  // [NEW LOGIC ADDED HERE]
  const cacheKey = `user:${userId}`;
  const cached = await redis.get(cacheKey);
  if (cached) return JSON.parse(cached);

  const data = await db.user.findUnique({ where: { id: userId } });
  await redis.setex(cacheKey, 300, JSON.stringify(data));
  return data;
}

// ... existing code (other helper functions) ...
```

---

## 📊 Bảng Đánh Giá Token Tiết Kiệm

| Loại Thay Đổi | Viết Lại Cả File (Cũ) | Diff-Only (Mới) | Mức Tiết Kiệm |
|---|---|---|---|
| Đổi 1 class Tailwind | ~1,200 tokens | ~80 tokens | **Giảm 93%** |
| Thêm 1 trường trong Zod schema | ~800 tokens | ~60 tokens | **Giảm 92%** |
| Sửa 1 điều kiện if/else trong hàm | ~2,500 tokens | ~120 tokens | **Giảm 95%** |
| Thêm 1 API route mới | Viết nguyên file | Viết nguyên file mới (Hợp lệ) | 0% |
