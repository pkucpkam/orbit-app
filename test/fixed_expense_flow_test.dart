import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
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

    await app.pump(tester);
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

    await tap(find.byType(Checkbox));
    expect(await app.walletBalance(), 7000000);
    expect((await transactions()).single['note'], 'Tiền nhà');
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.text(AppStrings.fixedExpenseAllPaid), findsOneWidget);

    await tap(find.byType(Checkbox));
    expect(await app.walletBalance(), 10000000);
    expect(await transactions(), isEmpty);

    await tap(find.text(AppStrings.undo));
    expect(await app.walletBalance(), 7000000);

    // Quay về Tổng quan vẫn thấy đúng trạng thái.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.manageFixedExpenses), findsOneWidget);
    expect(find.text(AppStrings.fixedExpenseAllPaid), findsOneWidget);
  });
}
