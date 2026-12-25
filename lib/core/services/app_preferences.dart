import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tùy chọn chỉ có ý nghĩa trên thiết bị này nên không đồng bộ lên Firestore.
///
/// Khi chưa có [SharedPreferences] (ví dụ trong test) dữ liệu nằm trong bộ nhớ.
class AppPreferences {
  AppPreferences([this._storage]);

  static const String _appLockKey = 'app_lock_enabled';
  static const String _fixedReminderKey = 'fixed_reminder_enabled';

  final SharedPreferences? _storage;
  final Map<String, Object> _memory = <String, Object>{};

  bool get isAppLockEnabled => _read<bool>(_appLockKey) ?? false;

  Future<void> setAppLockEnabled(bool isEnabled) =>
      _write(_appLockKey, isEnabled);

  bool get isFixedReminderEnabled => _read<bool>(_fixedReminderKey) ?? true;

  Future<void> setFixedReminderEnabled(bool isEnabled) =>
      _write(_fixedReminderKey, isEnabled);

  String? lastWalletId(String uid) => _read<String>('last_wallet_$uid');

  Future<void> setLastWalletId(String uid, String walletId) =>
      _write('last_wallet_$uid', walletId);

  String? lastCategoryId(String uid, String type) =>
      _read<String>('last_category_${uid}_$type');

  Future<void> setLastCategoryId(String uid, String type, String categoryId) =>
      _write('last_category_${uid}_$type', categoryId);

  /// Đánh dấu [alertKey] đã báo. Trả về `true` nếu đây là lần đầu tiên.
  Future<bool> markBudgetAlertShown(String alertKey) async {
    final storageKey = 'budget_alert_$alertKey';
    if (_read<bool>(storageKey) ?? false) return false;
    await _write(storageKey, true);
    return true;
  }

  T? _read<T>(String key) => (_storage?.get(key) ?? _memory[key]) as T?;

  Future<void> _write(String key, Object value) async {
    _memory[key] = value;
    final storage = _storage;
    if (storage == null) return;
    await switch (value) {
      final bool flag => storage.setBool(key, flag),
      final String text => storage.setString(key, text),
      _ => throw ArgumentError.value(value, key, 'Kiểu chưa được hỗ trợ'),
    };
  }
}

/// `bootstrap` override provider này bằng bản có [SharedPreferences] thật.
final appPreferencesProvider = Provider<AppPreferences>(
  (ref) => AppPreferences(),
  name: 'appPreferencesProvider',
);
