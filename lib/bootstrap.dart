import 'dart:developer' as developer;

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/app.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppEnvironment { dev, prod }

Future<void> bootstrap({
  required AppEnvironment environment,
  required FirebaseOptions Function() optionsBuilder,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  _registerFontLicense();

  await _tryStep('Firebase', () async {
    await Firebase.initializeApp(options: optionsBuilder());
  });
  await _tryStep('App Check', () => _activateAppCheck(environment));

  SharedPreferences? storage;
  await _tryStep('SharedPreferences', () async {
    storage = await SharedPreferences.getInstance();
  });

  runApp(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(storage)),
      ],
      child: const App(),
    ),
  );
}

/// Giấy phép OFL yêu cầu đi kèm font khi phân phối app.
void _registerFontLicense() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(const <String>[
    AppTokens.fontFamilyPrimary,
  ], await rootBundle.loadString('assets/fonts/OFL.txt'));
});

/// Play Integrity cho Android và App Attest cho iOS; bản debug dùng token debug.
Future<void> _activateAppCheck(AppEnvironment environment) {
  final isDebug = environment == AppEnvironment.dev || kDebugMode;
  return FirebaseAppCheck.instance.activate(
    providerAndroid: isDebug
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: isDebug
        ? const AppleDebugProvider()
        : const AppleAppAttestProvider(),
  );
}

/// Một dịch vụ khởi tạo lỗi không được chặn app mở lên.
Future<void> _tryStep(String name, Future<void> Function() step) async {
  try {
    await step();
  } catch (error, stackTrace) {
    developer.log(
      'Không khởi tạo được $name',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
