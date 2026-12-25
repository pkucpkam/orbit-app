import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

/// Trạng thái phiên quyết định người dùng được vào nhóm màn hình nào.
enum SessionStatus { loading, signedOut, needsSetup, ready, error }

/// Bật trong lúc xóa tài khoản: hồ sơ biến mất trước khi phiên đăng nhập kết
/// thúc, nếu không chặn thì app sẽ nháy qua màn tạo ví.
class AccountDeletionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setDeleting(bool isDeleting) => state = isDeleting;
}

final isDeletingAccountProvider =
    NotifierProvider<AccountDeletionNotifier, bool>(
      AccountDeletionNotifier.new,
      name: 'isDeletingAccountProvider',
    );

final sessionProvider = Provider<SessionStatus>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user.isLoading && !user.hasValue) return SessionStatus.loading;
  if (user.value == null) return SessionStatus.signedOut;
  if (ref.watch(isDeletingAccountProvider)) return SessionStatus.ready;

  final profile = ref.watch(userProfileStreamProvider);
  if (profile.hasValue) {
    return profile.value == null
        ? SessionStatus.needsSetup
        : SessionStatus.ready;
  }
  return profile.hasError ? SessionStatus.error : SessionStatus.loading;
}, name: 'sessionProvider');
