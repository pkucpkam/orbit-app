import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Thời gian chờ máy chủ xác nhận trước khi coi lệnh ghi là "đã xếp hàng".
const Duration _serverAckTimeout = Duration(milliseconds: 800);

final StreamController<Object> _lateFailures =
    StreamController<Object>.broadcast();

/// Lệnh ghi bị máy chủ từ chối sau khi UI đã báo lưu xong. Lúc đó Firestore tự
/// hoàn tác thay đổi cục bộ, nên phải báo để người dùng biết mà ghi lại.
final lateWriteFailuresProvider = Provider<Stream<Object>>(
  (ref) => _lateFailures.stream,
  name: 'lateWriteFailuresProvider',
);

/// Hoàn tất một lệnh ghi Firestore theo kiểu offline-first.
///
/// Firestore cập nhật cache ngay nhưng Future của lệnh ghi chỉ hoàn thành khi
/// máy chủ xác nhận, nên chờ trực tiếp sẽ treo giao diện lúc mất mạng. Lỗi trả
/// về trong thời gian chờ (ví dụ bị rules từ chối) vẫn được ném ra cho UI.
Future<void> commitOfflineFirst(Future<void> write) {
  var isQueued = false;
  unawaited(
    write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        developer.log(
          'Lệnh ghi Firestore bị từ chối',
          error: error,
          stackTrace: stackTrace,
        );
        if (isQueued) _lateFailures.add(error);
      },
    ),
  );
  return write.timeout(_serverAckTimeout, onTimeout: () => isQueued = true);
}
