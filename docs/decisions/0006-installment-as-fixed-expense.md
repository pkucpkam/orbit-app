# ADR-0006: Trả góp là khoản cố định có tổng phải trả

- **Trạng thái:** Chấp thuận
- **Ngày:** 2026-12-26

---

## 1. Bối cảnh (Context)
Người dùng cần theo dõi khoản trả góp: đã trả bao nhiêu phần trăm, hạn kỳ tới và khi nào xong, gắn với các khoản chi (TXN-7). Khoản cố định (TXN-6) đã có sẵn tick để trừ ví, nhắc hạn và phần để dành trong "Còn có thể chi".

## 2. Quyết định (Decision)
- Dùng lại collection `recurring`: khoản cố định có `installmentTotal` là trả góp, `installmentPaidBefore` là phần đã trả trước khi theo dõi.
- Không lưu biến đếm. Đã trả = `installmentPaidBefore` + tổng giao dịch `expense` có cùng `recurringId`.
- Màn thêm khoản chi cho chọn khoản góp. Giao dịch đó cũng làm khoản cố định của tháng được tick.
- Trả đủ thì khoản tự rời danh sách các tháng sau. Kỳ cuối chỉ tính phần còn thiếu.

## 3. Hệ quả (Consequences)
- **Tích cực:** Sửa hoặc xóa giao dịch thì tiến độ tự đúng; `WriteBatch` giữ nguyên; `firestore.rules` và index không phải đổi vì chỉ lọc theo một field.
- **Tiêu cực / Đánh đổi:** Phải đọc lịch sử trả của mỗi khoản góp; ngày xong là dự kiến theo mức trả hằng tháng, không phải ngày trong hợp đồng.
- **Giải pháp giảm thiểu:** Mỗi khoản chỉ có vài chục lần trả và Firestore giữ cache trên máy; trả thêm hoặc trả thiếu thì ngày xong tự tính lại.
