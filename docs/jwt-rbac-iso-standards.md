# JWT Security, RBAC (4 vai trò) và các tiêu chuẩn ISO / lập trình

> **Ngày:** 2026-12-27
> **Mục đích:** Tài liệu tham khảo giải thích bảo mật JWT, mô hình RBAC 4 vai trò, liên hệ với các tiêu chuẩn ISO và các tiêu chuẩn lập trình khi triển khai.
> **Trạng thái:** reference (ghi chú kiến thức)
> **Phạm vi:** web/API backend, áp dụng chung cho ứng dụng có xác thực & phân quyền.
> **Nguồn:** tổng hợp từ RFC (IETF), OWASP, NIST, ISO/IEC.

---

## Mục lục

1. [JWT và "bảo mật JWT" là gì?](#1-jwt-và-bảo-mật-jwt-là-gì)
2. [RBAC và mô hình 4 vai trò](#2-rbac-và-mô-hình-4-vai-trò)
3. [Liên quan đến các tiêu chuẩn ISO nào?](#3-liên-quan-đến-các-tiêu-chuẩn-iso-nào)
4. [Tiêu chuẩn lập trình / kỹ thuật khi triển khai](#4-tiêu-chuẩn-lập-trình--kỹ-thuật-khi-triển-khai)
5. [Tóm tắt nhanh](#5-tóm-tắt-nhanh)

---

## 1. JWT và "bảo mật JWT" là gì?

**JWT (JSON Web Token, RFC 7519)** là một token dạng chuỗi gồm 3 phần, ngăn cách bằng dấu chấm:

```
header.payload.signature
```

- **header**: thuật toán ký (`alg`: HS256 / RS256 / ES256 / EdDSA…), `typ`, có thể có `kid` (key id).
- **payload**: các *claims* — thông tin như `sub` (user id), `iss` (ai phát hành), `aud` (service được dùng), `exp` (hết hạn), `nbf`, `iat`, `jti`, `role` / `scope`…
- **signature**: chữ ký số để server kiểm tra token không bị sửa.

Điểm quan trọng:

- JWT **chỉ được ký (JWS - RFC 7515), không được mã hoá** — payload chỉ là base64url nên ai có token đều đọc được. Muốn giấu nội dung phải dùng **JWE (RFC 7516)** hoặc không đặt dữ liệu nhạy cảm vào JWT.
- JWT **không phải là "bảo mật" tự thân** — nó là định dạng token. "Bảo mật JWT" là cách phát hành, kiểm tra và lưu token an toàn.

### Việc cần làm để bảo mật JWT

- Kiểm tra chữ ký với **allowlist thuật toán** (chỉ chấp nhận đúng 1–2 alg; chặn `alg: none` và "algorithm confusion" kiểu RS256 → HS256).
- Validate đủ claims: `exp`, `nbf`, `iat`, `iss`, `aud`, `sub`; kiểm tra loại token (access ≠ refresh ≠ reset password).
- Access token **ngắn hạn** (5–15 phút) + refresh token **rotation**; thu hồi được (blacklist `jti` hoặc `token_version`).
- Ký bằng **ES256/RS256/EdDSA** với khoá được bảo vệ; có `kid` + xoay khoá (JWKS); không hardcode secret trong code.
- Lưu token ở **cookie `HttpOnly; Secure; SameSite`** (hoặc trong memory), tránh `localStorage` vì dễ bị XSS; bắt buộc HTTPS; không để token trong URL/log.
- **Phân quyền vẫn phải kiểm tra ở server mỗi request** (kể cả quyền theo từng object — chống IDOR/BOLA), không tin mù quáng `role` trong token.
- Rate limit login/refresh, ghi audit log, test các ca token hết hạn / bị sửa / sai chữ ký.

### Lỗi kinh điển

| Lỗi | Hậu quả |
|---|---|
| Quên kiểm tra `exp` | Token hết hạn vẫn dùng được vĩnh viễn |
| Không kiểm tra `aud` / `iss` | Token của service khác bị dùng chéo |
| Secret yếu / HS256 đoán được | Bị brute-force, giả mạo token |
| Chấp nhận `alg: none` hoặc mọi alg | Kẻ tấn công tự ký token |
| Token sống quá lâu, không thu hồi | Không cắt được quyền khi đổi role/logout |
| Lưu `localStorage` | XSS đánh cắp token |
| Nhét PII / secret vào payload | Lộ dữ liệu vì payload chỉ được encode |
| Chỉ kiểm tra role ở client / không check object | Vượt quyền (BOLA/IDOR) |

---

## 2. RBAC và mô hình 4 vai trò

**RBAC (Role-Based Access Control)**: người dùng không được gán quyền trực tiếp mà qua **vai trò**:

```
User → Role → Permission
```

Nguyên tắc nền tảng: **least privilege** (quyền tối thiểu) và **separation of duties** (tách nhiệm vụ).

### 2.1. Mô hình 4 vai trò thường dùng

"4 vai trò" không phải con số ISO bắt buộc — tuỳ nghiệp vụ. Một mô hình 4 role phổ biến:

| Vai trò | Quyền điển hình |
|---|---|
| **Admin** | Quản lý user/role/cấu hình hệ thống, toàn quyền; nên bật MFA + audit kỹ |
| **Manager / Editor** | Tạo/sửa/xoá nội dung hoặc nghiệp vụ, xem báo cáo; không được đổi role/permission |
| **User / Member** | CRUD tài nguyên của chính mình, đọc tài nguyên được chia sẻ |
| **Viewer / Guest / Auditor** | Chỉ đọc (public/view-only); Auditor chỉ đọc log/báo cáo |

Lĩnh vực tài chính thường dùng: Admin – Accountant – Approver – Viewer để tách người lập và người duyệt.

### 2.2. Bốn thành phần của NIST RBAC (ANSI INCITS 359)

Nếu nói "4" theo **chuẩn NIST RBAC (ANSI INCITS 359)**: chuẩn định nghĩa 4 thành phần/tầng —

1. **Core RBAC** — user, role, permission, session cơ bản.
2. **Hierarchical RBAC** — vai trò kế thừa vai trò (role hierarchy).
3. **Constrained RBAC** — ràng buộc tách nhiệm vụ (SSD: static, DSD: dynamic).
4. **Symmetric RBAC** — role review theo cả user→role và role→permission.

Chuẩn này **không quy định 4 role cụ thể**; số role do tổ chức tự thiết kế theo chức năng công việc.

### 2.3. Kết hợp JWT + RBAC

- JWT thường mang `sub`, `role`/`permissions` (ngắn gọn).
- Server kiểm tra quyền theo role cho từng endpoint + từng object.
- Token stateless nên khi đổi quyền, role mới chỉ có hiệu lực khi token hết hạn/refresh → vì thế access token phải ngắn hạn.
- Trả **401** khi chưa xác thực, **403** khi đã xác thực nhưng không đủ quyền; **404** có thể dùng để tránh lộ tài nguyên khi không có quyền xem (tuỳ policy).

---

## 3. Liên quan đến các tiêu chuẩn ISO nào?

ISO **không có chuẩn riêng cho JWT** (JWT là chuẩn IETF/RFC). Nhưng khi làm hệ thống có JWT + RBAC, bạn thường phải **ánh xạ (map) kiểm soát** vào các chuẩn ISO sau:

| Chuẩn | Liên quan gì |
|---|---|
| **ISO/IEC 27001:2022** | Chuẩn ISMS — yêu cầu tổ chức có kiểm soát truy cập, xác thực, phân quyền, mã hoá, ghi log. Kiểm soát trực tiếp: A.5.15 Access control, A.5.16 Identity management, A.5.17 Authentication information, A.5.18 Access rights, A.8.2 Privileged access rights, A.8.3 Information access restriction, A.8.5 Secure authentication, A.8.24 Use of cryptography, A.8.26 Application security requirements, A.8.28 Secure coding, A.8.15 Logging |
| **ISO/IEC 27002:2022** | Hướng dẫn triển khai chi tiết các kiểm soát ở 27001 |
| **ISO/IEC 27017 / 27018 / 27701** | Kiểm soát cloud (27017), PII trên cloud (27018), quản lý quyền riêng tư (27701) — nếu app chạy cloud/có dữ liệu cá nhân |
| **ISO/IEC 27034** (application security) | Hướng dẫn bảo mật ứng dụng theo vòng đời |
| **ISO/IEC 25010** | Mô hình chất lượng phần mềm — nhóm Security (confidentiality, integrity, authenticity, accountability…) |
| **ISO/IEC 5055** | Đo chất lượng mã nguồn tự động (gắn với secure coding) |

Bổ trợ ngoài ISO:

- **NIST SP 800-63B** — xác thực danh tính (digital identity, authentication).
- **NIST SP 800-57** — quản lý khoá (key management).
- **NIST SSDF SP 800-218** — quy trình phát triển phần mềm an toàn.
- **PCI DSS 4.0** — nếu có thanh toán (req 7 access control, req 8 authentication/MFA).
- **Nghị định 13/2023/NĐ-CP** — nếu xử lý dữ liệu cá nhân tại Việt Nam.

> Ghi chú: ISO/IEC 27001 là chuẩn **quản lý** (ISMS) — chứng nhận tổ chức, không "chứng nhận JWT". Khi audit, bạn chứng minh hệ thống JWT + RBAC đáp ứng các kiểm soát ở Annex A (truy cập tối thiểu, xác thực mạnh, mã hoá, ghi log, secure coding…).

---

## 4. Tiêu chuẩn lập trình / kỹ thuật khi triển khai

### 4.1. Chuẩn giao thức (IETF)

- **RFC 7519** — JSON Web Token (JWT)
- **RFC 7515** — JWS (JSON Web Signature)
- **RFC 7516** — JWE (JSON Web Encryption)
- **RFC 7517** — JWK (JSON Web Key)
- **RFC 7518** — JWA (JSON Web Algorithms)
- **RFC 8725** — JWT Best Current Practices *(quan trọng nhất: allowlist `alg`, kiểm tra claims, không tin `jku`/`x5u`…)*
- **RFC 9700** — OAuth 2.0 Security Best Current Practice (nếu dùng OAuth2/OIDC)
- **OpenID Connect Core 1.0** — lớp danh tính trên OAuth2

### 4.2. Chuẩn đánh giá bảo mật ứng dụng

- **OWASP ASVS 5.0** — checklist xác thực/phiên/phân quyền để verify.
- **OWASP Top 10** (bản 2021): A01 Broken Access Control, A02 Cryptographic Failures, A07 Identification and Authentication Failures.
- **OWASP API Security Top 10**: API1 BOLA (object-level authorization), API2 Broken Authentication, API5 BFLA (function-level authorization).
- **OWASP Cheat Sheet Series**: JSON Web Token, Authorization, Access Control, Session Management.
- **CWE Top 25 / CERT Secure Coding**: CWE-287, CWE-862 (missing authorization), CWE-863 (incorrect authorization), CWE-306, CWE-347, CWE-798 (hardcoded credentials), CWE-639 (IDOR).

### 4.3. Checklist code thực tế

1. Dùng thư viện JWT chín muồi, cập nhật; không tự cài crypto.
2. Verify theo thứ tự: `allowlist(alg)` → chữ ký → `exp/nbf/iss/aud/typ` → lấy `sub`.
3. Access token 5–15 phút; refresh token rotation + lưu server; có thể thu hồi.
4. Cookie `HttpOnly + Secure + SameSite`; HTTPS; không log token; không trả token trong URL.
5. Authorize ở server cho **từng request** + kiểm tra chủ sở hữu object; deny-by-default; RBAC check tập trung ở 1 middleware/policy layer.
6. Tách secret khỏi code (env/vault), xoay khoá có `kid`, không dùng secret yếu.
7. Test: token bị sửa 1 byte, token hết hạn, sai `aud`, user role thấp gọi API admin (phải 403), user A đọc dữ liệu user B (phải 403/404).
8. Audit log các hành động nhạy cảm; rate limit; review code + dependency scan.

### 4.4. Ma trận kiểm thử gợi ý

| Ca test | Kỳ vọng |
|---|---|
| Không có token gọi API protected | 401 |
| Token hết hạn (`exp` quá khứ) | 401 |
| Token sửa 1 ký tự ở payload/signature | 401 |
| Token ký bằng khoá khác | 401 |
| Token đúng nhưng sai `aud`/`iss` | 401 |
| User role thấp gọi endpoint admin | 403 |
| User A gọi object của user B | 403/404 |
| Refresh token bị dùng lại sau khi rotate | 401 + thu hồi cả họ token |

---

## 5. Tóm tắt nhanh

- **JWT** = định dạng token ký số (RFC 7519); bảo mật JWT = verify chặt theo RFC 8725, TTL ngắn, lưu cookie an toàn, không nhét dữ liệu nhạy cảm, có thu hồi.
- **RBAC** = phân quyền theo vai trò (ANSI INCITS 359 — NIST); 4 role là mô hình tham khảo Admin / Manager / User / Viewer; chuẩn NIST có 4 thành phần Core, Hierarchical, Constrained, Symmetric.
- **ISO**: ISO/IEC 27001:2022 (+ 27002) là khung kiểm soát để map JWT/RBAC (A.5.15–A.5.18, A.8.2–A.8.5, A.8.26, A.8.28…); 27017/27018/27701 cho cloud/privacy; 25010/5055 cho chất lượng phần mềm.
- **Khi code**: theo OWASP ASVS 5.0 / Top 10 / API Top 10 + RFC 8725 + CWE/CERT; authorize ở server cho từng request và từng object; test đủ ca 401/403/hết hạn/giả mạo.
