# ADR-0005: Không chờ máy chủ xác nhận khi ghi

- **Trạng thái:** Chấp thuận
- **Ngày:** 2026-12-25

---

## 1. Bối cảnh (Context)
`WriteBatch.commit()` chỉ hoàn thành khi máy chủ xác nhận. Lúc mất mạng, `await` treo mãi khiến nút Lưu quay không dừng dù dữ liệu đã nằm trong cache.

## 2. Quyết định (Decision)
Mọi lệnh ghi đi qua `commitOfflineFirst`: chờ tối đa 0,8 giây để bắt lỗi sớm (ví dụ rules từ chối), quá thời gian thì coi là đã xếp hàng. Giao dịch chưa đồng bộ có biểu tượng đám mây lấy từ `hasPendingWrites`.

## 3. Hệ quả (Consequences)
- **Tích cực:** Ghi chép hoạt động như nhau khi có mạng và mất mạng.
- **Tiêu cực / Đánh đổi:** Lỗi có thể đến sau khi UI đã báo lưu xong; Firestore tự hoàn tác thay đổi cục bộ.
- **Giải pháp giảm thiểu:** Lỗi đến muộn được phát qua `lateWriteFailuresProvider` để hiện thông báo; lệnh ghi còn chờ từ lần mở app trước thì SDK không trả lỗi về. Dữ liệu được kiểm tra ở client trước khi ghi. Riêng tính lại số liệu và xóa tài khoản vẫn chờ máy chủ vì cần kết quả chắc chắn.
