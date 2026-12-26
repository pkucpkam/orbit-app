import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/app.dart';
import 'package:quy_dao/core/router/app_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/data/firestore_paths.dart';

import 'helpers/test_app.dart';

const Duration _settle = Duration(milliseconds: 200);

void main() {
  testWidgets('Thêm khoản cố định, tick trừ tiền, bỏ tick hoàn tiền', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    Future<List<Map<String, dynamic>>> transactions() =>
        app.readCollection(FirestorePaths.transactionsCollection(testUid));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle(_settle);
    }

    Future<void> openTab(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await app.pump(tester);
    expect(find.text(formatMoneyVnd(10000000)), findsWidgets);
    final overviewList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text(AppStrings.fixedExpenses),
      200,
      scrollable: overviewList,
    );
    await tap(find.text(AppStrings.fixedExpenses));
    await tap(find.byTooltip(AppStrings.addFixedExpense));

    await tester.enterText(find.byType(TextField).at(0), 'Tiền nhà');
    await tester.enterText(find.byType(TextField).at(1), '3000000');
    await tap(find.text('Hóa đơn'));
    await tap(find.text(AppStrings.save));
    expect(find.text('Tiền nhà'), findsOneWidget);
    expect(await app.walletBalance(), 10000000);
    expect(app.notifications.reminders[ReminderKind.fixedExpense], isNotEmpty);

    // "Còn có thể chi" để dành sẵn khoản chưa trả.
    await openTab(AppStrings.tabOverview);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text(formatMoneyVnd(7000000)), findsOneWidget);
    await openTab(AppStrings.tabFixedExpenses);

    await tap(find.byType(Checkbox));
    expect(await app.walletBalance(), 7000000);
    // Đã chi tháng này thì chỉ còn lời nhắc của tháng sau.
    expect(
      app.notifications.reminders[ReminderKind.fixedExpense],
      hasLength(1),
    );
    expect((await transactions()).single['note'], 'Tiền nhà');
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.text(AppStrings.fixedExpenseAllPaid), findsOneWidget);

    await tap(find.byType(Checkbox));
    expect(await app.walletBalance(), 10000000);
    expect(await transactions(), isEmpty);

    await tap(find.text(AppStrings.undo));
    expect(await app.walletBalance(), 7000000);

    // Quay về Tổng quan vẫn thấy đúng trạng thái.
    await openTab(AppStrings.tabOverview);
    expect(find.text(AppStrings.manageFixedExpenses), findsOneWidget);
    expect(find.text(AppStrings.fixedExpenseAllPaid), findsOneWidget);
  });

  testWidgets('Khoản thay đổi hỏi số thực trả trước khi trừ tiền', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    final firestore = app.firestore as FirebaseFirestore;
    final wallets = await firestore
        .collection(FirestorePaths.walletsCollection(testUid))
        .get();
    final start = Timestamp.fromDate(DateTime(2026));
    await firestore
        .doc('${FirestorePaths.recurringCollection(testUid)}/power')
        .set(<String, dynamic>{
          'type': 'expense',
          'amount': 800000,
          'walletId': wallets.docs.single.id,
          'categoryId': 'cat_bills',
          'note': 'Tiền điện',
          'frequency': 'monthly',
          'startDate': start,
          'nextDate': start,
          'active': true,
          'dueDay': 10,
          'isVariableAmount': true,
        });
    await app.pump(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).read(routerProvider).go(AppRoutes.fixedExpenses);
    await tester.pumpAndSettle();

    // Đóng sheet mà không xác nhận thì không trừ tiền.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle(_settle);
    expect(await app.walletBalance(), 10000000);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '950000');
    await tester.tap(find.text(AppStrings.confirmPaid));
    await tester.pumpAndSettle(_settle);
    expect(await app.walletBalance(), 9050000);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });
}
