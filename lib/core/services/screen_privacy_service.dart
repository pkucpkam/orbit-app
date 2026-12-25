import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Che nội dung app trong màn hình đa nhiệm của Android (xem MainActivity.kt).
/// iOS không có API tương đương nên `AppLockGate` tự phủ một lớp che.
class ScreenPrivacyService {
  static const MethodChannel _channel = MethodChannel('quy_dao/screen_privacy');

  Future<void> setContentHidden(bool isHidden) async {
    try {
      await _channel.invokeMethod<void>('setContentHidden', isHidden);
    } on MissingPluginException {
      // Nền tảng không cần kênh này.
    } on PlatformException catch (error, stackTrace) {
      developer.log(
        'Không che được màn hình đa nhiệm',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

final screenPrivacyServiceProvider = Provider<ScreenPrivacyService>(
  (ref) => ScreenPrivacyService(),
  name: 'screenPrivacyServiceProvider',
);
