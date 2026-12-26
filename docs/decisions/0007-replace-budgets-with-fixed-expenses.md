# ADR-0007: Bỏ ngân sách, dùng danh sách khoản cố định để tick

- **Trạng thái:** Chấp thuận
- **Ngày:** 2026-12-26

---

## 1. Bối cảnh (Context)
Người dùng không quen lập dự tính theo danh mục và chỉ cần một danh sách khoản cố định để tick khi đã chi. Khoản cố định (TXN-6) đã làm được việc này nhưng nằm khuất, còn "Còn có thể chi" lại phụ thuộc vào ngân sách.

## 2. Quyết định (Decision)
- Gỡ toàn bộ phần ngân sách (BUD-1 đến BUD-4): màn hình, thẻ so sánh, cảnh báo 80% và 100%, model và repository.
- Tab thứ ba là Cố định, dùng lại `FixedExpensesScreen`.
- "Còn có thể chi" = tổng số dư ví đang dùng trừ khoản cố định chưa chi, chỉ hiện ở tháng hiện tại. Thay cho công thức hạn mức nêu trong ADR-0002.
- Giữ `budgets` trong `firestore.rules` và trong danh sách xóa tài khoản. App không tự xóa dữ liệu ngân sách cũ.

## 3. Hệ quả (Consequences)
- **Tích cực:** Không phải thiết lập gì vẫn có số để xem; tick khoản cố định không làm nhảy con số; rules và index không đổi.
- **Tiêu cực / Đánh đổi:** Không còn hạn mức theo danh mục. Tiền để dành lâu dài nằm trong một ví thường cũng bị tính là chi được.
- **Giải pháp giảm thiểu:** Chuyển tiền để dành vào mục tiêu tiết kiệm, khi đó nó rời khỏi số dư ví. Bản cũ của phần ngân sách vẫn còn trong lịch sử git.
