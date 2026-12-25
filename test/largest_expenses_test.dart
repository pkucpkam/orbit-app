import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/firestore_paths.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';

const String _uid = 'user';

void main() {
  test('Chỉ đọc các khoản chi lớn nhất trong kỳ', () async {
    final firestore = FakeFirebaseFirestore();
    for (final (id, type, amount, monthKey) in <(String, String, int, String)>[
      ('small', 'expense', 10, '2026-10'),
      ('big', 'expense', 300, '2026-11'),
      ('medium', 'expense', 200, '2026-12'),
      ('salary', 'income', 9000, '2026-10'),
      ('otherYear', 'expense', 5000, '2025-12'),
    ]) {
      await firestore
          .doc(FirestorePaths.transactionDoc(_uid, id))
          .set(<String, dynamic>{
            'type': type,
            'amount': amount,
            'walletId': 'cash',
            'note': '',
            'date': Timestamp.fromDate(DateTime(2026)),
            'monthKey': monthKey,
          });
    }
    final result = await FirestoreTransactionRepository(firestore)
        .watchLargestExpenses(_uid, <String>[
          '2026-10',
          '2026-11',
          '2026-12',
        ], limit: 2)
        .first;
    expect(result.map((tx) => tx.id), <String>['big', 'medium']);
  });

  group('Thiếu index', () {
    Stream<int> failing(String code) => Stream<int>.error(
      FirebaseException(plugin: 'cloud_firestore', code: code),
    );

    test('Chuyển sang truy vấn dự phòng', () {
      expect(
        fallbackOnMissingIndex(
          failing('failed-precondition'),
          () => Stream<int>.value(1),
        ),
        emitsInOrder(<Object>[1, emitsDone]),
      );
    });

    test('Lỗi khác vẫn được báo cho UI', () {
      expect(
        fallbackOnMissingIndex(
          failing('permission-denied'),
          () => Stream<int>.value(1),
        ),
        emitsError(isA<FirebaseException>()),
      );
    });
  });
}
