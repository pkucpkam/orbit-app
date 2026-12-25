import 'dart:math' as math;

import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';

const List<int> goalMilestones = <int>[25, 50, 75, 100];

const int _daysPerMonth = 30;
const int _monthlyRounding = 1000;

enum GoalPace { onTrack, behind, overdue, completed }

/// Tỷ lệ hoàn thành trong khoảng 0–1.
double goalProgress(SavingGoal goal) => goal.targetAmount <= 0
    ? 0
    : (goal.savedAmount / goal.targetAmount).clamp(0.0, 1.0);

int goalPercent(SavingGoal goal) =>
    math.min(percentOf(goal.savedAmount, goal.targetAmount), 100);

/// Số tiền cần gom mỗi tháng, làm tròn lên bội số 1.000 đồng (SAV-3).
int monthlySavingNeeded({
  required int targetAmount,
  required int savedAmount,
  required DateTime targetDate,
  required DateTime today,
}) {
  final missing = targetAmount - savedAmount;
  if (missing <= 0) return 0;
  final daysLeft = daysBetween(today, targetDate);
  final monthsLeft = math.max(1, (daysLeft / _daysPerMonth).ceil());
  final perMonth = (missing / monthsLeft).ceil();
  return (perMonth / _monthlyRounding).ceil() * _monthlyRounding;
}

int monthlyNeededFor(SavingGoal goal, DateTime today) => monthlySavingNeeded(
  targetAmount: goal.targetAmount,
  savedAmount: goal.savedAmount,
  targetDate: goal.targetDate,
  today: today,
);

/// So tiến độ gom với tỷ lệ thời gian đã trôi qua.
GoalPace goalPace(SavingGoal goal, DateTime today) {
  if (goal.savedAmount >= goal.targetAmount) return GoalPace.completed;
  if (daysBetween(today, goal.targetDate) < 0) return GoalPace.overdue;

  final totalDays = daysBetween(goal.startDate, goal.targetDate);
  final elapsedDays = daysBetween(goal.startDate, today);
  final elapsedRatio = totalDays <= 0 ? 1.0 : elapsedDays / totalDays;
  return goalProgress(goal) >= elapsedRatio
      ? GoalPace.onTrack
      : GoalPace.behind;
}

/// Các cột mốc [savedAmount] đã chạm tới.
List<int> milestonesFor({required int savedAmount, required int targetAmount}) {
  final percent = percentOf(savedAmount, targetAmount);
  return goalMilestones.where((mark) => percent >= mark).toList();
}

/// Trạng thái mới của mục tiêu sau khi số tiền đã gom thay đổi.
class GoalUpdate {
  const GoalUpdate({required this.status, required this.newMilestones});

  final String status;

  /// Cột mốc chưa từng đạt trước đó, tăng dần. Mốc đã ghi nhận không lặp lại
  /// kể cả khi người dùng rút bớt rồi gửi lại (SAV-4).
  final List<int> newMilestones;
}

GoalUpdate evaluateGoal(SavingGoal goal, int newSavedAmount) {
  final reached = milestonesFor(
    savedAmount: newSavedAmount,
    targetAmount: goal.targetAmount,
  );
  final isCompleted = newSavedAmount >= goal.targetAmount;
  return GoalUpdate(
    status: switch (goal.status) {
      GoalStatus.archived => GoalStatus.archived,
      _ => isCompleted ? GoalStatus.completed : GoalStatus.active,
    },
    newMilestones: reached
        .where((mark) => !goal.milestonesReached.contains(mark))
        .toList(),
  );
}
