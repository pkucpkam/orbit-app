# ADR-0004: Giao dịch định kỳ không sinh trùng

- **Trạng thái:** Chấp thuận
- **Ngày:** 2026-12-25

---

## 1. Bối cảnh (Context)
TXN-5 tự sinh giao dịch khi mở app. Người dùng có thể mở app trên hai máy, một máy đang offline, nên cùng một kỳ có thể bị ghi hai lần và trừ ví hai lần.

## 2. Quyết định (Decision)
- Id giao dịch cố định: `{recurringId}_{YYYY-MM-DD}`.
- Mỗi kỳ là một `WriteBatch` gồm giao dịch, các số tổng hợp và `nextDate` mới.
- `createdAt` lấy theo giờ thiết bị. Khi máy thứ hai đồng bộ, lệnh ghi trùng id trở thành update có `createdAt` khác và bị `firestore.rules` từ chối cả batch.

## 3. Hệ quả (Consequences)
- **Tích cực:** Số dư không bị cộng trừ hai lần; không cần Cloud Functions.
- **Tiêu cực / Đánh đổi:** Phụ thuộc vào rules đã được deploy; khoản đến hạn chỉ xuất hiện khi mở app.
- **Giải pháp giảm thiểu:** Chạy tuần tự trong app và kiểm tra giao dịch đã tồn tại trước khi ghi, nên khi có mạng vẫn an toàn dù rules chưa cập nhật.
