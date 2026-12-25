# ADR-0003: Rút tiết kiệm bằng cờ `isWithdrawal`

- **Trạng thái:** Chấp thuận
- **Ngày:** 2026-12-25

---

## 1. Bối cảnh (Context)
SAV-2 yêu cầu rút tiền từ mục tiêu về ví. `amount` luôn dương (quy tắc #2) nên cần cách khác để phân biệt gửi và rút.

## 2. Quyết định (Decision)
Giữ `type: 'saving'` và thêm field tùy chọn `isWithdrawal`. Thiếu field được hiểu là gửi. Rules chỉ kiểm tra kiểu bool.

## 3. Hệ quả (Consequences)
- **Tích cực:** Dữ liệu cũ dùng được ngay, không cần migrate hay tăng `schemaVersion`; lịch sử của một mục tiêu vẫn nằm trong một truy vấn.
- **Tiêu cực / Đánh đổi:** Mọi nơi tính toán trên `saving` phải để ý cờ này.
- **Giải pháp giảm thiểu:** Dấu của giao dịch chỉ được tính ở `TransactionEffect` và có unit test.
