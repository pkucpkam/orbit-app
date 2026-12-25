import 'package:flutter_test/flutter_test.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/month_summary.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/features/reports/domain/report_builder.dart';
import 'package:quy_dao/features/reports/presentation/trend_chart.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';

SavingGoal _goal({
  int saved = 0,
  String status = 'active',
  List<int> milestones = const <int>[],
}) => SavingGoal(
  id: 'g',
  name: 'Laptop',
  targetAmount: 10000000,
  savedAmount: saved,
  startDate: DateTime(2026, 1, 1),
  targetDate: DateTime(2026, 12, 31),
  icon: '💻',
  colorToken: 'orange',
  status: status,
  milestonesReached: milestones,
);

void main() {
  group('Mục tiêu', () {
    test('Số cần gom mỗi tháng làm tròn lên 1.000đ, tối thiểu một tháng', () {
      int needed(DateTime targetDate) => monthlySavingNeeded(
        targetAmount: 1000000,
        savedAmount: 0,
        targetDate: targetDate,
        today: DateTime(2026, 10, 1),
      );
      expect(needed(DateTime(2026, 12, 30)), 334000);
      expect(needed(DateTime(2026, 10, 5)), 1000000);
      expect(needed(DateTime(2026, 9, 1)), 1000000);
    });

    test('Trạng thái tiến độ', () {
      final midYear = DateTime(2026, 7, 2);
      expect(goalPace(_goal(saved: 6000000), midYear), GoalPace.onTrack);
      expect(goalPace(_goal(saved: 1000000), midYear), GoalPace.behind);
      expect(goalPace(_goal(), DateTime(2027)), GoalPace.overdue);
      expect(goalPace(_goal(saved: 10000000), midYear), GoalPace.completed);
    });

    test('Rút bớt mở lại mục tiêu nhưng không báo lại mốc cũ', () {
      final goal = _goal(
        saved: 10000000,
        status: 'completed',
        milestones: const <int>[25, 50, 75, 100],
      );
      expect(evaluateGoal(goal, 4000000).status, 'active');
      expect(evaluateGoal(goal, 10000000).newMilestones, isEmpty);
    });
  });

  group('Báo cáo', () {
    test('Các tháng của kỳ và của biểu đồ xu hướng', () {
      expect(monthKeysForPeriod(ReportPeriod.quarter, '2026-11'), <String>[
        '2026-10',
        '2026-11',
        '2026-12',
      ]);
      expect(monthKeysForPeriod(ReportPeriod.year, '2026-05'), hasLength(12));
      expect(trendMonthKeys(ReportPeriod.month, '2026-02').first, '2025-09');
    });

    test('Cơ cấu chi bỏ danh mục thu và sắp xếp giảm dần', () {
      const salary = Category(
        id: 'salary',
        name: 'Lương',
        type: 'income',
        icon: '💰',
        colorToken: 'green',
      );
      final totals = expenseByCategory(
        const <MonthSummary>[
          MonthSummary(
            monthKey: '2026-10',
            totalExpense: 100,
            // '' là khoản thu cũ thiếu danh mục, không được tính là chi.
            byCategory: <String, int>{'salary': 900, 'food': 100, '': 300},
          ),
          MonthSummary(
            monthKey: '2026-11',
            totalExpense: 450,
            byCategory: <String, int>{'food': 50, 'deleted': 400},
          ),
        ],
        <String, Category>{
          'salary': salary,
          'food': salary.copyWith(id: 'food', type: 'expense'),
        },
      );
      expect(totals, <CategoryTotal>[
        (categoryId: uncategorizedId, amount: 400),
        (categoryId: 'food', amount: 150),
      ]);
    });

    test('Bước lưới biểu đồ là số tròn', () {
      expect(TrendChart.niceInterval(0), 1);
      expect(TrendChart.niceInterval(7500000), 2000000);
      expect(TrendChart.niceInterval(18000000), 5000000);
    });
  });
}
