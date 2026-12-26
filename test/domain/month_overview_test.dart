import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/home/domain/month_insight.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';
import 'package:quy_dao/features/home/domain/streak_calculator.dart';

MonthOverview _overview({
  int wallet = 0,
  int income = 0,
  int spent = 0,
  int remainingDays = 10,
  int unpaidFixed = 0,
}) => MonthOverview(
  summary: MonthSummary(
    monthKey: '2026-10',
    totalIncome: income,
    totalExpense: spent,
  ),
  walletBalance: wallet,
  remainingDays: remainingDays,
  unpaidFixedExpense: unpaidFixed,
);

void main() {
  group('Còn có thể chi', () {
    test('Là tiền trong ví trừ khoản cố định chưa chi', () {
      final overview = _overview(wallet: 5000, unpaidFixed: 3000);
      expect(overview.freeToSpend, 2000);
      expect(overview.dailyAllowance, 200);
    });

    test('Tick khoản cố định không làm đổi số tự do', () {
      final paid = _overview(wallet: 2000, spent: 3000);
      expect(paid.freeToSpend, 2000);
    });

    test('Ví không đủ trả khoản cố định thì báo phần thiếu', () {
      final overview = _overview(wallet: 2000, unpaidFixed: 2500);
      expect(overview.freeToSpend, 0);
      expect(overview.fixedShortfall, 500);
    });

    test('Ví âm nhưng không còn khoản cố định thì không báo thiếu', () {
      final overview = _overview(wallet: -100);
      expect(overview.freeToSpend, 0);
      expect(overview.fixedShortfall, 0);
    });

    test('Hết tháng thì mức mỗi ngày bằng 0', () {
      expect(_overview(wallet: 100, remainingDays: 0).dailyAllowance, 0);
    });
  });

  test('Số ngày còn lại theo ngày bắt đầu tháng tùy chỉnh', () {
    expect(remainingDaysInCycle('2026-10', 25, DateTime(2026, 11, 20)), 5);
    expect(remainingDaysInCycle('2026-10', 1, DateTime(2026, 10, 31)), 1);
    expect(remainingDaysInCycle('2026-09', 1, DateTime(2026, 10, 31)), 0);
  });

  group('Streak', () {
    final today = DateTime(2026, 11, 2);

    test('Nối liền qua ranh giới tháng', () {
      final streak = calculateStreak(<String>[
        '2026-10-31',
        '2026-11-01',
        '2026-11-02',
      ], today);
      expect(streak.currentStreak, 3);
    });

    test('Hôm nay chưa ghi vẫn giữ chuỗi đến hôm qua', () {
      final streak = calculateStreak(<String>[
        '2026-10-31',
        '2026-11-01',
      ], today);
      expect(streak.currentStreak, 2);
    });

    test('Đứt chuỗi thì về 0 nhưng vẫn nhớ chuỗi dài nhất', () {
      final streak = calculateStreak(<String>[
        '2026-10-01',
        '2026-10-02',
        '2026-10-03',
        '2026-10-20',
      ], today);
      expect(streak.currentStreak, 0);
      expect(streak.longestStreak, 3);
    });
  });

  test('Câu động lực theo tình trạng tháng', () {
    MonthMood mood(int income, int spent) =>
        monthMood(_overview(income: income, spent: spent));
    expect(mood(0, 0), MonthMood.justStarted);
    expect(mood(0, 50), MonthMood.comfortable);
    expect(mood(100, 50), MonthMood.comfortable);
    expect(mood(100, 80), MonthMood.nearIncome);
    expect(mood(100, 101), MonthMood.overIncome);
  });

  test('Tổng kết tháng cộng gửi trừ rút theo mục tiêu', () {
    Transaction saving(int amount, {bool isWithdrawal = false}) => Transaction(
      id: '',
      type: 'saving',
      amount: amount,
      walletId: 'cash',
      goalId: 'trip',
      isWithdrawal: isWithdrawal,
      date: DateTime(2026, 10, 5),
      monthKey: '2026-10',
    );
    final goal = SavingGoal(
      id: 'trip',
      name: 'Đà Lạt',
      targetAmount: 1000,
      startDate: DateTime(2026),
      targetDate: DateTime(2027),
      icon: '✈️',
      colorToken: 'orange',
    );
    final gains = goalGains(
      <Transaction>[saving(300), saving(100, isWithdrawal: true)],
      <SavingGoal>[goal],
    );
    expect(gains, <GoalGain>[(goalName: 'Đà Lạt', percent: 20)]);
  });
}
