import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quy_dao/app.dart';
import 'package:quy_dao/core/services/biometric_service.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';

const String testUid = 'test_user';

class MockUser extends Mock implements User {}

class FakeNotificationService implements NotificationService {
  final List<String> budgetAlerts = <String>[];
  final Map<ReminderKind, List<LocalReminder>> reminders =
      <ReminderKind, List<LocalReminder>>{};

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> replaceReminders(
    ReminderKind kind,
    List<LocalReminder> reminders,
  ) async => this.reminders[kind] = reminders;

  @override
  Future<void> showBudgetAlert({
    required String categoryName,
    required int percent,
  }) async => budgetAlerts.add('$categoryName $percent');
}

class FakeBiometricService implements BiometricService {
  bool willSucceed = true;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<bool> authenticate() async => willSucceed;
}

/// App chạy với Firestore giả, dùng cho test đi qua nhiều màn hình.
class TestApp {
  final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
  final FakeNotificationService notifications = FakeNotificationService();
  final FakeBiometricService biometrics = FakeBiometricService();

  /// Tạo sẵn hồ sơ, danh mục mặc định và ví "Tiền mặt" 10 triệu.
  Future<void> seedProfile() =>
      FirestoreUserRepository(firestore).initializeNewUser(
        testUid,
        displayName: 'An',
        firstWallet: const Wallet(
          id: '',
          name: 'Tiền mặt',
          type: 'cash',
          balance: 10000000,
          initialBalance: 10000000,
        ),
        monthStartDay: 1,
      );

  Future<List<Map<String, dynamic>>> readCollection(String path) async {
    final snapshot = await firestore.collection(path).get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<int> walletBalance() async {
    final wallets = await readCollection(
      FirestorePaths.walletsCollection(testUid),
    );
    return wallets.first['balance'] as int;
  }

  Future<void> pump(
    WidgetTester tester, {
    bool isSignedIn = true,
    Size size = const Size(390, 844),
    List<Override> overrides = const <Override>[],
  }) async {
    tester.view
      ..devicePixelRatio = 1.0
      ..physicalSize = size;
    addTearDown(tester.view.reset);

    final user = MockUser();
    when(() => user.uid).thenReturn(testUid);
    when(() => user.isAnonymous).thenReturn(false);
    when(() => user.displayName).thenReturn('An');
    when(() => user.email).thenReturn('an@example.com');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => Stream<User?>.value(isSignedIn ? user : null),
          ),
          firestoreProvider.overrideWithValue(firestore as FirebaseFirestore),
          notificationServiceProvider.overrideWithValue(notifications),
          biometricServiceProvider.overrideWithValue(biometrics),
          ...overrides,
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }
}
