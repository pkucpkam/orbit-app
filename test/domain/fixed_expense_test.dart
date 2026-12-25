import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense_reminder.dart';
import 'package:quy_dao/features/recurring/domain/recurring_schedule.dart';
import 'package:quy_dao/features/settings/application/reminder_sync.dart';

RecurringTransaction _expense(String id, {int? dueDay, int amount = 1000}) =>
    RecurringTransaction(
      id: id,
      type: 'expense',
      amount: amount,
      walletId: 'cash',
      categoryId: 'home',
      frequency: 'monthly',
      startDate: DateTime(2026, 10),
      nextDate: DateTime(2026, 10),
      dueDay: dueDay,
    );

List<FixedExpenseItem> _items(
  List<RecurringTransaction> recurring, {
  List<Transaction> transactions = const <Transaction>[],
  String monthKey = '2026-10',
  int monthStartDay = 1,
}) => fixedExpenseItems(
  recurring: recurring,
  monthTransactions: transactions,
  monthKey: monthKey,
  monthStartDay: monthStartDay,
);

void main() {
  test('Hạn nằm trong chu kỳ và lùi về cuối tháng ngắn', () {
    expect(dueDateInCycle('2026-10', 1, 5), DateTime(2026, 10, 5));
    expect(dueDateInCycle('2026-02', 1, 31), DateTime(2026, 2, 28));
    expect(dueDateInCycle('2026-12', 25, 5), DateTime(2027, 1, 5));
    expect(dueDateInCycle('2026-12', 25, 25), DateTime(2026, 12, 25));
  });

  test('App không tự ghi khoản cố định', () {
    final rent = _expense('rent', dueDay: 1);
    expect(dueOccurrences(rent, DateTime(2027)), isEmpty);
  });

  test('Chỉ liệt kê khoản cố định, theo hạn, từ tháng tạo', () {
    final recurring = <RecurringTransaction>[
      _expense('net', dueDay: 20),
      _expense('salary'),
      _expense('rent', dueDay: 5),
    ];
    expect(_items(recurring).map((item) => item.expense.id), <String>[
      'rent',
      'net',
    ]);
    expect(_items(recurring, monthKey: '2026-09'), isEmpty);
  });

  test('Đã chi suy ra từ giao dịch của tháng, còn lại cộng khoản chưa chi', () {
    final recurring = <RecurringTransaction>[
      _expense('rent', dueDay: 5, amount: 3000),
      _expense('net', dueDay: 20, amount: 200),
    ];
    final payment = paymentFor(
      _items(recurring).first,
      monthKey: '2026-10',
      monthStartDay: 1,
      now: DateTime(2026, 10, 7, 9),
    );
    expect(payment.id, 'rent_2026-10-05');
    expect(payment.date, DateTime(2026, 10, 7, 9));

    final items = _items(recurring, transactions: <Transaction>[payment]);
    expect(items.first.payment, payment);
    expect(unpaidTotal(items), 200);
  });

  test('Tick bù tháng cũ ghi vào ngày đến hạn của tháng đó', () {
    final payment = paymentFor(
      _items(<RecurringTransaction>[_expense('rent', dueDay: 5)]).single,
      monthKey: '2026-10',
      monthStartDay: 1,
      now: DateTime(2026, 11, 2),
    );
    expect(payment.date, DateTime(2026, 10, 5));
    expect(payment.monthKey, '2026-10');
  });

  group('Nhắc hạn', () {
    List<FixedExpenseReminder> remindersAt(DateTime now) =>
        fixedExpenseReminders(
          _items(<RecurringTransaction>[
            _expense('rent', dueDay: 5),
            _expense('net', dueDay: 5),
            _expense('power', dueDay: 20),
          ]),
          now,
        );

    test('Gộp khoản cùng hạn, nhắc 9 giờ hôm trước', () {
      final reminders = remindersAt(DateTime(2026, 10, 1));
      expect(reminders.map((r) => r.time), <DateTime>[
        DateTime(2026, 10, 4, 9),
        DateTime(2026, 10, 19, 9),
      ]);
      expect(reminders.first.items, hasLength(2));
      expect(reminders.first.isDueToday, isFalse);
    });

    test('Lỡ hôm trước thì nhắc đúng ngày, quá hạn thì thôi', () {
      final sameDay = remindersAt(DateTime(2026, 10, 4, 20)).first;
      expect(sameDay.time, DateTime(2026, 10, 5, 9));
      expect(sameDay.isDueToday, isTrue);
      expect(remindersAt(DateTime(2026, 10, 5, 10)), hasLength(1));
    });
  });

  group('Nhắc ghi chép hằng ngày', () {
    List<DateTime> times({required int nowHour, required bool isLogged}) =>
        dailyReminderTimes(
          now: DateTime(2026, 12, 25, nowHour),
          hour: 21,
          minute: 0,
          isTodayLogged: isLogged,
        );

    test('Chưa ghi thì nhắc từ hôm nay', () {
      final result = times(nowHour: 10, isLogged: false);
      expect(result.first, DateTime(2026, 12, 25, 21));
      expect(result.last, DateTime(2027, 1, 7, 21));
    });

    test('Đã ghi hoặc đã qua giờ thì bắt đầu từ ngày mai', () {
      final tomorrow = DateTime(2026, 12, 26, 21);
      expect(times(nowHour: 10, isLogged: true).first, tomorrow);
      expect(times(nowHour: 22, isLogged: false).first, tomorrow);
    });
  });
}
