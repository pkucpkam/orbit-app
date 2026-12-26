import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/app.dart';
import 'package:quy_dao/core/router/app_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/data/firestore_paths.dart';

import 'helpers/test_app.dart';

const Duration _settle = Duration(milliseconds: 200);

void main() {
  testWidgets('Tạo trả góp, trả qua màn Chi và tick, tới khi trả xong', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle(_settle);
    }

    void go(String route) => ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).read(routerProvider).go(route);

    await app.pump(tester);
    go(AppRoutes.installments);
    await tester.pumpAndSettle();
    await tap(find.byTooltip(AppStrings.addInstallment));

    // Tổng 3 triệu, đã trả 1 triệu, mỗi tháng 1,5 triệu: còn hai kỳ.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Điện thoại');
    await tester.enterText(fields.at(1), '3000000');
    await tester.enterText(fields.at(2), '3000000');
    await tester.enterText(fields.at(3), '1500000');
    await tap(find.text('Mua sắm'));
    await tap(find.text(AppStrings.save));
    expect(find.text(AppStrings.paidBeforeTooHigh), findsOneWidget);
    await tester.enterText(fields.at(2), '1000000');
    await tester.pumpAndSettle();
    expect(find.textContaining('2 kỳ'), findsOneWidget);
    await tap(find.text(AppStrings.save));

    expect(find.text('33%'), findsOneWidget);
    final saved = (await app.readCollection(
      FirestorePaths.recurringCollection(testUid),
    )).single;
    expect(saved['installmentTotal'], 3000000);
    expect(saved['installmentPaidBefore'], 1000000);
    expect(await app.walletBalance(), 10000000);

    // Chọn khoản góp ngay trong màn thêm khoản chi.
    go(AppRoutes.overview);
    await tester.pumpAndSettle();
    await tap(find.byTooltip(AppStrings.addTransaction));
    await tap(find.text(AppStrings.payInstallment));
    await tap(find.text('Điện thoại').last);
    expect(find.text('1.500.000'), findsOneWidget);
    await tap(find.text(AppStrings.save));
    expect(await app.walletBalance(), 8500000);
    final payment = (await app.readCollection(
      FirestorePaths.transactionsCollection(testUid),
    )).single;
    expect(payment['recurringId'], isNotEmpty);
    expect(payment['categoryId'], 'cat_shopping');

    // Khoản cố định của tháng tự được tick, không phải trả lần hai.
    go(AppRoutes.fixedExpenses);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

    // Màn chi tiết: ghi nốt phần còn thiếu 500 nghìn là xong.
    await tap(find.text('Điện thoại'));
    expect(find.text('83%'), findsOneWidget);
    await tap(find.text(AppStrings.recordInstallment));
    expect(find.text('500.000'), findsOneWidget);
    await tap(find.text(AppStrings.save));
    expect(await app.walletBalance(), 8000000);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text(AppStrings.installmentPaidOff), findsOneWidget);
    expect(find.text(AppStrings.recordInstallment), findsNothing);
  });
}
