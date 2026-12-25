import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/status_badge.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';

class GoalPaceBadge extends StatelessWidget {
  const GoalPaceBadge(this.pace, {super.key});

  final GoalPace pace;

  @override
  Widget build(BuildContext context) => switch (pace) {
    GoalPace.onTrack => const StatusBadge(
      label: AppStrings.onTrack,
      icon: Icons.check_circle_outline_rounded,
      color: AppTokens.semanticIncome,
    ),
    GoalPace.behind => const StatusBadge(
      label: AppStrings.behindTrack,
      icon: Icons.schedule_rounded,
      color: AppTokens.semanticBudgetWarning,
    ),
    GoalPace.overdue => const StatusBadge(
      label: AppStrings.overdue,
      icon: Icons.event_busy_outlined,
      color: AppTokens.signalOrange,
    ),
    GoalPace.completed => const StatusBadge(
      label: AppStrings.completed,
      icon: Icons.emoji_events_outlined,
      color: AppTokens.semanticIncome,
    ),
  };
}
