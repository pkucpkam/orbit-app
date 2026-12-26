import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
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

  testWidgets('Gõ bàn phím rời vào ô số tiền được format và lưu đúng', (
    tester,
  ) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();

    // Không chạm vào đâu: ô số tiền phải nhận sẵn tiêu điểm khi mở sheet.
    tester.testTextInput.enterText('150000');
    await tester.pump();
    expect(find.text('150.000'), findsOneWidget);

    // Bàn phím số trên màn hình nối tiếp đúng số đang có.
    await _enterAmount(tester, <String>['0']);
    expect(find.text('1.500.000'), findsOneWidget);

    await _tapText(tester, AppStrings.save);
    expect((await transactions()).single['amount'], 1500000);
  });

  testWidgets('Lỡ gõ số vào ghi chú: báo lỗi và đưa về ô số tiền', (
    tester,
  ) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, AppStrings.noteOptional),
      '150000',
    );
    await _tapText(tester, AppStrings.save);
    expect(find.text(AppStrings.pleaseEnterAmount), findsOneWidget);

    tester.testTextInput.enterText('20000');
    await tester.pump();
    expect(find.text('20.000'), findsOneWidget);
    expect(find.text(AppStrings.pleaseEnterAmount), findsNothing);
  });

  testWidgets('Tạo danh mục ngay trong form rồi lưu khoản chi', (tester) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();
    await _tapText(tester, AppStrings.addCategoryShort);
    await tester.enterText(find.byType(TextField).last, 'Cà phê');
    await _tapText(tester, AppStrings.save);
    expect(find.text('Cà phê'), findsOneWidget);

    // Mục mới đã được chọn sẵn nên chỉ còn phải nhập số tiền.
    await _enterAmount(tester, <String>['5', '000']);
    await _tapText(tester, AppStrings.save);
    final categories = await app.firestore
        .collection(FirestorePaths.categoriesCollection(testUid))
        .get();
    final created = categories.docs.singleWhere(
      (doc) => doc.data()['name'] == 'Cà phê',
    );
    expect(created.data()['type'], 'expense');
    expect((await transactions()).single['categoryId'], created.id);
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

  testWidgets('Xóa khoản nhập nhầm ngay trong màn sửa, hoàn tác được', (
    tester,
  ) async {
    await app.pump(tester);
    await tester.tap(find.byTooltip(AppStrings.addTransaction));
    await tester.pumpAndSettle();
    await _enterAmount(tester, <String>['7', '000']);
    await _tapText(tester, AppStrings.save);
    expect(await app.walletBalance(), 9993000);

    await _tapText(tester, AppStrings.tabTransactions);
    await tester.tap(find.byType(SwipeableTransaction));
    await tester.pumpAndSettle();
    await _tapText(tester, AppStrings.delete);
    expect(find.text(AppStrings.editTransaction), findsNothing);
    expect(await transactions(), isEmpty);
    expect(await app.walletBalance(), 10000000);

    await _tapText(tester, AppStrings.undo);
    expect(await app.walletBalance(), 9993000);
  });

  testWidgets('Xóa mục tiêu: gỡ các lần gửi và trả tiền về ví', (tester) async {
    Future<void> seedGoal(String id, String name) => app.firestore
        .doc(FirestorePaths.goalDoc(testUid, id))
        .set(<String, dynamic>{
          'name': name,
          'targetAmount': 1000000,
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
    await seedGoal('wrong', 'Nhập nhầm');
    await seedGoal('keep', 'Giữ lại');
    await app.pump(tester);
    await _tapText(tester, AppStrings.tabSavings);
    for (final (name, digit) in <(String, String)>[
      ('Giữ lại', '2'),
      ('Nhập nhầm', '5'),
    ]) {
      await _tapText(tester, name);
      await _tapText(tester, AppStrings.depositMore);
      await _enterAmount(tester, <String>[digit, '0', '000']);
      await _tapText(tester, AppStrings.save);
      if (name == 'Giữ lại') {
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
    }
    expect(await app.walletBalance(), 9930000);

    // Hủy ở hộp thoại thì không mất gì.
    await tester.tap(find.byTooltip(AppStrings.deleteGoal));
    await tester.pumpAndSettle();
    await _tapText(tester, AppStrings.cancel);
    expect(await transactions(), hasLength(2));

    await tester.tap(find.byTooltip(AppStrings.deleteGoal));
    await tester.pumpAndSettle();
    await _tapText(tester, AppStrings.delete);
    expect((await transactions()).single['goalId'], 'keep');
    expect(await app.walletBalance(), 9980000);
    final goals = await app.readCollection(
      FirestorePaths.goalsCollection(testUid),
    );
    expect(goals.single['name'], 'Giữ lại');
    expect(goals.single['savedAmount'], 20000);
    final summary = await app.firestore
        .doc(
          FirestorePaths.monthSummaryDoc(
            testUid,
            monthKeyFor(DateTime.now(), 1),
          ),
        )
        .get();
    expect(summary.data()!['totalSaved'], 20000);
    expect(find.text(AppStrings.goalDeleted), findsOneWidget);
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
