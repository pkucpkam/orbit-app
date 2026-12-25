import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/features/transactions/presentation/transactions_screen.dart';

import 'helpers/test_app.dart';

const Duration _settle = Duration(milliseconds: 200);

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle(_settle);
}

Future<void> _enterAmount(WidgetTester tester, List<String> keys) async {
  for (final key in keys) {
    await tester.tap(find.text(key).last);
    await tester.pump();
  }
}

void main() {
  late TestApp app;

  setUp(() async {
    app = TestApp();
    await app.seedProfile();
  });

  Future<List<Map<String, dynamic>>> transactions() =>
      app.readCollection(FirestorePaths.transactionsCollection(testUid));

  testWidgets('Thêm khoản chi, xóa bằng vuốt rồi hoàn tác', (tester) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();

    // Chưa nhập số tiền thì báo lỗi ngay trong sheet.
    await _tapText(tester, AppStrings.save);
    expect(find.text(AppStrings.pleaseEnterAmount), findsOneWidget);

    await _enterAmount(tester, <String>['4', '5', '000']);
    await _tapText(tester, AppStrings.save);

    // Danh mục đang tô sáng mặc định phải chính là danh mục được lưu.
    final saved = (await transactions()).single;
    expect(saved['amount'], 45000);
    expect(saved['categoryId'], 'cat_food');
    expect(await app.walletBalance(), 9955000);

    await _tapText(tester, AppStrings.tabTransactions);
    await tester.drag(find.byType(SwipeableTransaction), const Offset(-350, 0));
    await tester.pumpAndSettle(_settle);
    expect(await transactions(), isEmpty);
    expect(await app.walletBalance(), 10000000);

    await _tapText(tester, AppStrings.undo);
    expect((await transactions()).single['amount'], 45000);
    expect(await app.walletBalance(), 9955000);
  });

  testWidgets('Lưu và thêm tiếp giữ sheet mở, xóa số tiền cũ', (tester) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();
    for (final digit in <String>['1', '2']) {
      await _enterAmount(tester, <String>[digit, '000']);
      await _tapText(tester, AppStrings.saveAndContinue);
      expect(find.text(AppStrings.saveAndContinue), findsOneWidget);
    }
    expect(await transactions(), hasLength(2));
    expect(await app.walletBalance(), 9997000);
  });

  testWidgets('Cảnh báo ngân sách chỉ gửi một lần cho mỗi mức', (tester) async {
    final now = DateTime.now();
    await app.firestore
        .doc(
          FirestorePaths.budgetDoc(
            testUid,
            monthKey: monthKeyFor(now, 1),
            categoryId: 'cat_food',
          ),
        )
        .set(<String, dynamic>{
          'monthKey': monthKeyFor(now, 1),
          'categoryId': 'cat_food',
          'type': 'expense',
          'plannedAmount': 100000,
        });
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();
    await _enterAmount(tester, <String>['8', '5', '000']);
    await _tapText(tester, AppStrings.saveAndContinue);
    await _enterAmount(tester, <String>['5', '000']);
    await _tapText(tester, AppStrings.save);
    expect(app.notifications.budgetAlerts, <String>['Ăn uống 80']);
  });

  testWidgets('Gửi rồi rút quá số đã gom bị chặn, không ghi dữ liệu', (
    tester,
  ) async {
    await app.firestore
        .doc(FirestorePaths.goalDoc(testUid, 'trip'))
        .set(<String, dynamic>{
          'name': 'Đà Lạt',
          'targetAmount': 100000,
          'savedAmount': 0,
          'startDate': Timestamp.fromDate(DateTime.now()),
          'targetDate': Timestamp.fromDate(
            DateTime.now().add(const Duration(days: 90)),
          ),
          'icon': '✈️',
          'colorToken': 'orange',
          'status': 'active',
          'milestonesReached': <int>[],
        });
    await app.pump(tester);
    await _tapText(tester, AppStrings.tabSavings);
    await _tapText(tester, 'Đà Lạt');
    await _tapText(tester, AppStrings.depositMore);
    await _enterAmount(tester, <String>['5', '0', '000']);
    await _tapText(tester, AppStrings.save);

    expect(find.text(AppStrings.milestoneTitle(50)), findsOneWidget);
    await _tapText(tester, AppStrings.milestoneKeepGoing);
    final goal = await app.firestore
        .doc(FirestorePaths.goalDoc(testUid, 'trip'))
        .get();
    expect(goal.data()!['savedAmount'], 50000);
    expect(goal.data()!['milestonesReached'], <int>[25, 50]);

    await _tapText(tester, AppStrings.withdraw);
    await _enterAmount(tester, <String>['6', '0', '000']);
    await _tapText(tester, AppStrings.save);
    expect(find.text(AppStrings.goalBalanceTooLow('Đà Lạt')), findsOneWidget);
    expect(await transactions(), hasLength(1));
  });

  testWidgets('Khóa app che nội dung cho đến khi xác thực', (tester) async {
    final preferences = AppPreferences();
    await preferences.setAppLockEnabled(true);
    app.biometrics.willSucceed = false;
    await app.pump(
      tester,
      overrides: [appPreferencesProvider.overrideWithValue(preferences)],
    );
    expect(find.text(AppStrings.appLockedTitle), findsOneWidget);

    app.biometrics.willSucceed = true;
    await _tapText(tester, AppStrings.unlock);
    expect(find.text(AppStrings.appLockedTitle), findsNothing);
  });
}
