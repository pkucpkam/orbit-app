import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';

/// Một khoản trả góp: phần trăm đã trả, số còn lại và hạn; chạm để xem chi tiết.
class InstallmentTile extends ConsumerWidget {
  const InstallmentTile(this.progress, {super.key});

  final InstallmentProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = recurringName(progress.plan, ref.watch(categoryMapProvider));
    final nextDueDate = progress.nextDueDate;
    final finalDueDate = progress.finalDueDate;
    final isOverdue = nextDueDate?.isBefore(ref.watch(todayProvider)) ?? false;
    return InkWell(
      onTap: () => context.push(AppRoutes.installmentDetail(progress.plan.id)),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Row(
          children: <Widget>[
            OrbitProgressRing(
              progress: progress.ratio,
              arcColor: progress.isPaidOff
                  ? AppTokens.semanticIncome
                  : AppTokens.signalOrange,
              size: 64.0,
              strokeWidth: 5.0,
              child: Text(
                '${progress.percent}%',
                textScaler: TextScaler.noScaling,
                style: AppTextStyles.label,
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppTokens.space4,
                children: <Widget>[
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.itemTitle,
                  ),
                  Text(
                    AppStrings.installmentPaidOf(
                      formatMoneyVnd(progress.paid),
                      formatMoneyVnd(progress.total),
                    ),
                    style: AppTextStyles.caption,
                  ),
                  if (nextDueDate == null || finalDueDate == null)
                    const Text(
                      AppStrings.installmentPaidOff,
                      style: AppTextStyles.caption,
                    )
                  else
                    Text(
                      AppStrings.installmentDue(
                        formatShortDate(nextDueDate),
                        formatDate(finalDueDate),
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: isOverdue ? AppTokens.clayBrown : null,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppTokens.slateGray),
          ],
        ),
      ),
    );
  }
}

/// Các khoản đang trả góp trên Tổng quan; ẩn khi không có khoản nào.
class InstallmentsCard extends ConsumerWidget {
  const InstallmentsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref
        .watch(installmentsProvider)
        .where((progress) => !progress.isPaidOff)
        .toList();
    if (active.isEmpty) return const SizedBox.shrink();
    return Column(
      children: <Widget>[
        SectionHeader(
          title: AppStrings.installments,
          actionLabel: AppStrings.manageFixedExpenses,
          onAction: () => context.push(AppRoutes.installments),
        ),
        InstallmentList(active),
        const SizedBox(height: AppTokens.space12),
      ],
    );
  }
}

class InstallmentList extends StatelessWidget {
  const InstallmentList(this.items, {super.key});

  final List<InstallmentProgress> items;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        for (final item in items)
          InstallmentTile(item, key: ValueKey<String>(item.plan.id)),
      ],
    ),
  );
}
