import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/services/biometric_service.dart';

/// Cài đặt khóa app bằng sinh trắc học (SEC-1), lưu riêng trên từng thiết bị.
class AppLockNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).isAppLockEnabled;

  /// Bật hoặc tắt đều phải xác thực, tránh người khác cầm máy tự tắt khóa.
  /// Trả về `false` nếu xác thực không thành công.
  Future<bool> setEnabled(bool isEnabled) async {
    if (!await ref.read(biometricServiceProvider).authenticate()) return false;
    await ref.read(appPreferencesProvider).setAppLockEnabled(isEnabled);
    state = isEnabled;
    return true;
  }
}

final appLockProvider = NotifierProvider<AppLockNotifier, bool>(
  AppLockNotifier.new,
  name: 'appLockProvider',
);
