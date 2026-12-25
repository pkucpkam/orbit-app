import 'dart:async';
import 'dart:developer' as developer;

/// Thời gian chờ máy chủ xác nhận trước khi coi lệnh ghi là "đã xếp hàng".
const Duration _serverAckTimeout = Duration(milliseconds: 800);

/// Hoàn tất một lệnh ghi Firestore theo kiểu offline-first.
///
/// Firestore cập nhật cache ngay nhưng Future của lệnh ghi chỉ hoàn thành khi
/// máy chủ xác nhận, nên chờ trực tiếp sẽ treo giao diện lúc mất mạng. Lỗi trả
/// về trong thời gian chờ (ví dụ bị rules từ chối) vẫn được ném ra cho UI.
Future<void> commitOfflineFirst(Future<void> write) {
  unawaited(
    write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) => developer.log(
        'Lệnh ghi Firestore bị từ chối',
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );
  return write.timeout(_serverAckTimeout, onTimeout: () {});
}
