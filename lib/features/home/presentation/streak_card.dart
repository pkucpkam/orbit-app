import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/status_badge.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';

/// Chuỗi ngày ghi chép và nút "Hôm nay không chi" (MOT-1).
class StreakCard extends ConsumerWidget {
  const StreakCard({super.key});

  Future<void> _logToday(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(monthSummaryRepositoryProvider)
          .recordLoggedDay(
            uid,
            ref.read(currentMonthKeyProvider),
            ref.read(todayProvider),
          );
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);
    final isLoggedToday =
        streak.lastLogDate == dayKeyFor(ref.watch(todayProvider));
    return SurfaceCard(
      // Wrap để nút tự xuống dòng khi người dùng phóng to cỡ chữ.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppTokens.space12,
          runSpacing: AppTokens.space12,
          children: <Widget>[
            _StreakFigure(
              current: streak.currentStreak,
              longest: streak.longestStreak,
            ),
            if (isLoggedToday)
              const StatusBadge(
                label: AppStrings.loggedToday,
                icon: Icons.check_circle_rounded,
                color: AppTokens.semanticIncome,
              )
            else
              OutlinedButton(
                onPressed: () => _logToday(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTokens.inkBlack,
                  side: const BorderSide(color: AppTokens.dustTaupe),
                  minimumSize: const Size(0.0, 44.0),
                ),
                child: const Text(AppStrings.streakToday),
              ),
          ],
        ),
      ),
    );
  }
}

class _StreakFigure extends StatelessWidget {
  const _StreakFigure({required this.current, required this.longest});

  final int current;
  final int longest;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      const Icon(
        Icons.local_fire_department_rounded,
        size: 36.0,
        color: AppTokens.lightSignalOrange,
      ),
      const SizedBox(width: AppTokens.space12),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '$current ${AppStrings.streakDays}',
              style: AppTextStyles.itemTitle,
            ),
            Text(
              AppStrings.longestStreak(longest),
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    ],
  );
}
