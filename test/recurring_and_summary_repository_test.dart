import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/data/repositories/wallet_repository.dart';
import 'package:quy_dao/features/recurring/application/recurring_poster.dart';

const String _uid = 'user';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    await firestore.doc(FirestorePaths.userDoc(_uid)).set(<String, dynamic>{
      'displayName': 'A',
      'monthStartDay': 1,
    });
    await firestore
        .doc(FirestorePaths.walletDoc(_uid, 'cash'))
        .set(<String, dynamic>{
          'name': 'Tiền mặt',
          'type': 'cash',
          'balance': 10000000,
          'initialBalance': 10000000,
          'archived': false,
          'order': 0,
        });
  });

  Future<int> balance() async {
    final doc = await firestore
        .doc(FirestorePaths.walletDoc(_uid, 'cash'))
        .get();
    return doc.data()!['balance'] as int;
  }

  group('Giao dịch định kỳ', () {
    late FirestoreRecurringRepository repository;
    late RecurringPoster poster;
    final rent = RecurringTransaction(
      id: 'rent',
      type: 'expense',
      amount: 1000000,
      walletId: 'cash',
      categoryId: 'home',
      frequency: 'monthly',
      startDate: DateTime(2026, 8, 5),
      nextDate: DateTime(2026, 8, 5),
    );

    setUp(() async {
      repository = FirestoreRecurringRepository(firestore);
      poster = RecurringPoster(repository);
      await repository.save(_uid, rent);
    });

    Future<int> run() =>
        poster.run(_uid, today: DateTime(2026, 10, 5), monthStartDay: 1);

    test('Ghi bù đủ các kỳ và dời lịch', () async {
      expect(await run(), 3);
      expect(await balance(), 7000000);
      final saved = (await repository.watchAll(_uid).first).single;
      expect(saved.nextDate, DateTime(2026, 11, 5));
    });

    test('Chạy đồng thời hoặc chạy lại không ghi trùng', () async {
      await Future.wait(<Future<int>>[run(), run()]);
      expect(await balance(), 7000000);
      // Máy khác vẫn giữ lịch cũ rồi mở app.
      await repository.save(_uid, rent);
      await run();
      expect(await balance(), 7000000);
    });
  });

  group('Tổng hợp tháng', () {
    late FirestoreMonthSummaryRepository repository;
    late FirestoreTransactionRepository transactions;

    setUp(() {
      repository = FirestoreMonthSummaryRepository(firestore);
      transactions = FirestoreTransactionRepository(firestore);
    });

    Future<String> addExpense(DateTime date) => transactions.addTransaction(
      _uid,
      Transaction(
        id: '',
        type: 'expense',
        amount: 100000,
        walletId: 'cash',
        categoryId: 'food',
        date: date,
        monthKey: '2026-10',
      ),
    );

    test('Tổng danh mục được lưu dạng map lồng nhau', () async {
      await addExpense(DateTime(2026, 10, 11));
      final doc = await firestore
          .doc(FirestorePaths.monthSummaryDoc(_uid, '2026-10'))
          .get();
      expect(doc.data()!['byCategory'], <String, dynamic>{'food': 100000});
    });

    test('Đổi ngày bắt đầu tháng xếp lại giao dịch và giữ ngày ghi', () async {
      await addExpense(DateTime(2026, 10, 11));
      await addExpense(DateTime(2026, 10, 26));
      await repository.recordLoggedDay(_uid, '2026-10', DateTime(2026, 10, 12));

      await repository.rebuild(_uid, monthStartDay: 25);

      final summaries = await repository.watchAll(_uid).first;
      expect(summaries['2026-09']!.totalExpense, 100000);
      expect(summaries['2026-09']!.loggedDays, <String>[
        '2026-10-11',
        '2026-10-12',
      ]);
      expect(summaries['2026-10']!.byCategory, <String, int>{'food': 100000});
      expect(await balance(), 9800000);
      final profile = await firestore.doc(FirestorePaths.userDoc(_uid)).get();
      expect(profile.data()!['monthStartDay'], 25);
    });
  });

  test('Xuất dữ liệu chỉ lấy đúng khoảng ngày', () async {
    final repository = FirestoreTransactionRepository(firestore);
    for (final day in <int>[1, 15, 31]) {
      await firestore
          .doc(FirestorePaths.transactionDoc(_uid, 'tx$day'))
          .set(<String, dynamic>{
            'type': 'expense',
            'amount': 1000,
            'walletId': 'cash',
            'note': '',
            'date': Timestamp.fromDate(DateTime(2026, 10, day, 23)),
            'monthKey': '2026-10',
          });
    }
    final result = await repository.getByDateRange(
      _uid,
      from: DateTime(2026, 10, 1),
      to: DateTime(2026, 10, 16),
    );
    expect(result.map((tx) => tx.id), <String>['tx1', 'tx15']);
  });

  test('Đổi số dư ban đầu chỉ cộng phần chênh lệch', () async {
    final repository = FirestoreWalletRepository(firestore);
    await firestore.doc(FirestorePaths.walletDoc(_uid, 'cash')).update(
      <String, dynamic>{'balance': 9000000},
    );
    const wallet = Wallet(
      id: 'cash',
      name: 'Tiền mặt',
      type: 'cash',
      balance: 9000000,
      initialBalance: 10000000,
    );
    await repository.updateWallet(
      _uid,
      wallet,
      wallet.copyWith(initialBalance: 12000000),
    );
    expect(await balance(), 11000000);
  });
}
