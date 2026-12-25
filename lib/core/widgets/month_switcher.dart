import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';

/// Mũi tên đổi tháng đang xem; chạm vào tên tháng để về tháng hiện tại.
class MonthSwitcher extends ConsumerWidget {
  const MonthSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final currentMonthKey = ref.watch(currentMonthKeyProvider);
    final notifier = ref.read(selectedMonthKeyProvider.notifier);
    return PeriodSwitcher(
      label: formatMonthLabel(monthKey),
      isCurrent: monthKey == currentMonthKey,
      onPrevious: () => notifier.shift(-1),
      onNext: () => notifier.shift(1),
      onReset: () => notifier.select(currentMonthKey),
    );
  }
}

/// Phần hiển thị thuần của bộ chuyển kỳ, dùng cho cả tháng, quý và năm.
class PeriodSwitcher extends StatelessWidget {
  const PeriodSwitcher({
    super.key,
    required this.label,
    required this.isCurrent,
    required this.onPrevious,
    required this.onNext,
    required this.onReset,
  });

  final String label;
  final bool isCurrent;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        IconButton(
          onPressed: onPrevious,
          tooltip: AppStrings.previousPeriod,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Flexible(
          child: TextButton(
            onPressed: isCurrent ? null : onReset,
            style: TextButton.styleFrom(
              disabledForegroundColor: AppTokens.inkBlack,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(label, style: AppTextStyles.itemTitle),
                if (!isCurrent)
                  const Text(
                    AppStrings.backToCurrent,
                    style: TextStyle(
                      fontSize: 11.0,
                      color: AppTokens.clayBrown,
                    ),
                  ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: AppStrings.nextPeriod,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}
