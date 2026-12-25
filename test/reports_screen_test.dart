import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/transactions/presentation/transactions_screen.dart';

import 'helpers/test_app.dart';

void main() {
  late TestApp app;

  setUp(() async {
    app = TestApp();
    await app.seedProfile();
  });

  Future<void> openReports(WidgetTester tester) async {
    await app.pump(tester, size: const Size(390, 2400));
    await tester.tap(find.byTooltip(AppStrings.reports));
    await tester.pumpAndSettle();
  }

  testWidgets('Hiển thị trạng thái trống khi chưa có giao dịch', (
    tester,
  ) async {
    await openReports(tester);
    expect(find.text(AppStrings.periodQuarter), findsOneWidget);
    expect(find.text(AppStrings.emptyReport), findsOneWidget);
  });

  testWidgets('Hiển thị cơ cấu chi và mở danh sách đã lọc khi chạm', (
    tester,
  ) async {
    final now = DateTime.now();
    final wallets = await app.firestore
        .collection(FirestorePaths.walletsCollection(testUid))
        .get();
    final repository = FirestoreTransactionRepository(
      app.firestore as FirebaseFirestore,
    );
    for (final (categoryId, note) in <(String, String)>[
      ('cat_food', 'Cơm tấm'),
      ('cat_transport', 'Đổ xăng'),
    ]) {
      await repository.addTransaction(
        testUid,
        Transaction(
          id: '',
          type: 'expense',
          amount: 50000,
          walletId: wallets.docs.single.id,
          categoryId: categoryId,
          note: note,
          date: now,
          monthKey: monthKeyFor(now, 1),
        ),
      );
    }
    await openReports(tester);
    expect(find.text(AppStrings.reportCategories), findsOneWidget);
    expect(find.text('50%'), findsNWidgets(2));

    // Kỳ năm dùng truy vấn riêng cho các khoản chi lớn nhất.
    await tester.tap(find.text(AppStrings.periodYear));
    await tester.pumpAndSettle();
    expect(find.text('Cơm tấm'), findsOneWidget);
    expect(find.text('Đổ xăng'), findsOneWidget);
    await tester.tap(find.text(AppStrings.periodMonth));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ăn uống').first);
    await tester.pumpAndSettle();
    expect(find.text('Cơm tấm'), findsOneWidget);
    expect(find.text('Đổ xăng'), findsNothing);
    expect(find.byType(SwipeableTransaction), findsOneWidget);
  });
}
