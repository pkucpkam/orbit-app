import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/app.dart';
import 'package:quy_dao/core/router/app_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';

import 'helpers/test_app.dart';

const Duration _settle = Duration(milliseconds: 200);

void main() {
  testWidgets('Lệnh ghi bị từ chối muộn thì báo người dùng', (tester) async {
    final app = TestApp();
    await app.seedProfile();
    await app.pump(tester);

    final write = Completer<void>();
    unawaited(commitOfflineFirst(write.future));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(AppStrings.changeRejected), findsNothing);

    write.completeError(StateError('permission-denied'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.changeRejected), findsOneWidget);
    await tester.tap(find.text(AppStrings.understood));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.changeRejected), findsNothing);
  });

  testWidgets('Lỗi trả về ngay thì ném cho UI, không báo hai lần', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    await app.pump(tester);
    await expectLater(
      commitOfflineFirst(Future<void>.error(StateError('denied'))),
      throwsStateError,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.changeRejected), findsNothing);
  });

  testWidgets('Ẩn ví: chặn khi đang được dùng, hỏi lại khi còn tiền', (
    tester,
  ) async {
    final app = TestApp();
    await app.seedProfile();
    final firestore = app.firestore as FirebaseFirestore;
    final bank = firestore.doc(FirestorePaths.walletDoc(testUid, 'bank'));
    await bank.set(<String, dynamic>{
      'name': 'Ngân hàng A',
      'type': 'bank',
      'balance': 500000,
      'initialBalance': 500000,
      'archived': false,
      'order': 1,
    });
    final rent = firestore.doc(
      '${FirestorePaths.recurringCollection(testUid)}/rent',
    );
    final start = Timestamp.fromDate(DateTime(2026));
    await rent.set(<String, dynamic>{
      'type': 'expense',
      'amount': 1000,
      'walletId': 'bank',
      'categoryId': 'cat_bills',
      'note': 'Tiền nhà',
      'frequency': 'monthly',
      'startDate': start,
      'nextDate': start,
      'active': true,
      'dueDay': 5,
    });
    Future<bool> isArchived() async => (await bank.get()).data()!['archived'];

    await app.pump(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(App)),
    ).read(routerProvider).go(AppRoutes.wallets);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ngân hàng A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.hide));
    await tester.pumpAndSettle(_settle);
    expect(find.text(AppStrings.walletInUse(1)), findsOneWidget);
    expect(await isArchived(), isFalse);

    await rent.delete();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.hide));
    await tester.pumpAndSettle(_settle);
    expect(find.text(AppStrings.hideWalletTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.hideWallet));
    await tester.pumpAndSettle(_settle);
    expect(await isArchived(), isTrue);
  });
}
