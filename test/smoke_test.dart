import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/router/app_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/features/auth/application/session.dart';

import 'helpers/test_app.dart';

void main() {
  test('Điều hướng theo trạng thái phiên', () {
    String? redirect(SessionStatus status, String location) =>
        redirectForSession(status, location);
    expect(
      redirect(SessionStatus.signedOut, AppRoutes.overview),
      AppRoutes.welcome,
    );
    expect(redirect(SessionStatus.signedOut, AppRoutes.guide), isNull);
    expect(
      redirect(SessionStatus.needsSetup, AppRoutes.overview),
      AppRoutes.setup,
    );
    expect(redirect(SessionStatus.ready, AppRoutes.setup), AppRoutes.overview);
    expect(redirect(SessionStatus.ready, AppRoutes.settings), isNull);
  });

  testWidgets('Chưa đăng nhập thì vào màn Chào mừng', (tester) async {
    await TestApp().pump(tester, isSignedIn: false);
    expect(find.text(AppStrings.welcomeSlide1Title), findsOneWidget);
    await tester.tap(find.text(AppStrings.getStarted));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.signInWithGoogle), findsOneWidget);
    expect(find.text(AppStrings.continueAsGuest), findsOneWidget);
  });

  testWidgets('Tài khoản mới tạo ví đầu tiên rồi vào Tổng quan', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    expect(find.text(AppStrings.setupTitle), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '2500000');
    expect(find.text('2.500.000'), findsOneWidget);
    await tester.tap(find.text(AppStrings.finishSetup));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text(AppStrings.greeting('An')), findsOneWidget);
    expect(await app.walletBalance(), 2500000);
    expect(
      await app.readCollection(FirestorePaths.walletsCollection(testUid)),
      hasLength(1),
    );
    final daily = app.notifications.reminders[ReminderKind.daily]!;
    expect(daily, hasLength(ReminderKind.daily.maxCount));
    expect(daily.first.time.hour, 21);
  });

  testWidgets('Bốn tab mở được và không tràn khung trên máy nhỏ', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    await app.pump(tester, size: const Size(320, 568));
    for (final tab in <String>[
      AppStrings.tabTransactions,
      AppStrings.tabFixedExpenses,
      AppStrings.tabSavings,
      AppStrings.tabOverview,
    ]) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
