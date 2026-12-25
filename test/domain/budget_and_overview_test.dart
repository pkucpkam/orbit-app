import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/features/budgets/domain/budget_math.dart';
import 'package:quy_dao/features/home/domain/month_insight.dart';
import 'package:quy_dao/features/home/domain/month_overview.dart';
import 'package:quy_dao/features/home/domain/streak_calculator.dart';

MonthOverview _overview({
  int spent = 0,
  int plannedIncome = 0,
  int plannedExpense = 0,
  int savingNeeded = 0,
  int remainingDays = 10,
  int unpaidFixed = 0,
}) => MonthOverview(
  summary: MonthSummary(monthKey: '2026-10', totalExpense: spent),
  plannedIncome: plannedIncome,
  plannedExpense: plannedExpense,
  monthlySavingNeeded: savingNeeded,
  remainingDays: remainingDays,
  unpaidFixedExpense: unpaidFixed,
);

void main() {
  group('Còn có thể chi', () {
    test('Dùng dự tính chi khi đã đặt', () {
      final overview = _overview(plannedExpense: 5000, spent: 2000);
      expect(overview.remainingToSpend, 3000);
      expect(overview.dailyAllowance, 300);
      expect(overview.usedPercent, 40);
    });

    test('Chưa đặt dự tính chi thì lấy dự tính thu trừ phần cần gom', () {
      final overview = _overview(
        plannedIncome: 10000,
        savingNeeded: 2000,
        spent: 3000,
      );
      expect(overview.remainingToSpend, 5000);
    });

    test('Để dành tiền cho khoản cố định, tick xong số tự do không đổi', () {
      final unpaid = _overview(plannedExpense: 5000, unpaidFixed: 3000);
      expect(unpaid.freeToSpend, 2000);
      expect(unpaid.dailyAllowance, 200);
      final paid = _overview(plannedExpense: 5000, spent: 3000);
      expect(paid.freeToSpend, 2000);
    });

    test('Không đủ trả khoản cố định thì báo phần thiếu, không báo vượt', () {
      final overview = _overview(
        plannedExpense: 5000,
        spent: 3000,
        unpaidFixed: 2500,
      );
      expect(overview.freeToSpend, 0);
      expect(overview.fixedShortfall, 500);
      expect(monthMood(overview), MonthMood.nearLimit);
    });

    test('Tháng đã qua không để dành nữa', () {
      final overview = _overview(
        plannedExpense: 5000,
        unpaidFixed: 3000,
        remainingDays: 0,
      );
      expect(overview.reservedForFixed, 0);
    });

    test('Vượt hạn mức hoặc hết tháng thì mức mỗi ngày bằng 0', () {
      expect(_overview(plannedExpense: 100, spent: 200).dailyAllowance, 0);
      expect(
        _overview(plannedExpense: 100, remainingDays: 0).dailyAllowance,
        0,
      );
    });
  });

  test('Số ngày còn lại theo ngày bắt đầu tháng tùy chỉnh', () {
    expect(remainingDaysInCycle('2026-10', 25, DateTime(2026, 11, 20)), 5);
    expect(remainingDaysInCycle('2026-10', 1, DateTime(2026, 10, 31)), 1);
    expect(remainingDaysInCycle('2026-09', 1, DateTime(2026, 10, 31)), 0);
  });

  test('Cảnh báo ngân sách chỉ báo mức cao nhất vừa vượt', () {
    int? level(int before, int after) => crossedBudgetLevel(
      planned: 100,
      spentBefore: before,
      spentAfter: after,
    );
    expect(level(50, 79), isNull);
    expect(level(50, 80), 80);
    expect(level(50, 120), 100);
    expect(level(85, 95), isNull);
    expect(level(100, 150), isNull);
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
    expect(monthMood(_overview()), MonthMood.justStarted);
    expect(monthMood(_overview(spent: 10)), MonthMood.noPlan);
    MonthMood mood(int spent) =>
        monthMood(_overview(plannedExpense: 100, spent: spent));
    expect(mood(50), MonthMood.comfortable);
    expect(mood(80), MonthMood.nearLimit);
    expect(mood(101), MonthMood.overLimit);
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
