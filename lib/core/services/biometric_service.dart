import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:quy_dao/core/strings/app_strings.dart';

abstract interface class BiometricService {
  /// Thiết bị có vân tay, khuôn mặt hoặc mã khóa màn hình để xác thực.
  Future<bool> isAvailable();

  /// Trả về `true` khi người dùng xác thực thành công.
  Future<bool> authenticate();
}

class LocalBiometricService implements BiometricService {
  LocalBiometricService([LocalAuthentication? localAuth])
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isAvailable() => _guard(_localAuth.isDeviceSupported);

  // Cho phép dùng mã khóa màn hình để không khóa người dùng khỏi dữ liệu của
  // họ khi cảm biến hỏng hoặc chưa đăng ký vân tay.
  @override
  Future<bool> authenticate() => _guard(
    () => _localAuth.authenticate(
      localizedReason: AppStrings.appLockReason,
      persistAcrossBackgrounding: true,
    ),
  );

  Future<bool> _guard(Future<bool> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      developer.log(
        'Xác thực sinh trắc học thất bại',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => LocalBiometricService(),
  name: 'biometricServiceProvider',
);
