import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/orbit_progress_ring.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_tile.dart';

/// Tiến độ, hạn và lịch sử trả của một khoản trả góp.
class InstallmentDetailScreen extends ConsumerWidget {
  const InstallmentDetailScreen({super.key, required this.recurringId});

  final String recurringId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payments = ref.watch(installmentPaymentsProvider(recurringId));
    final progress = ref
        .watch(installmentsProvider)
        .where((item) => item.plan.id == recurringId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          progress == null
              ? ''
              : recurringName(progress.plan, ref.watch(categoryMapProvider)),
        ),
        actions: <Widget>[
          if (progress != null)
            IconButton(
              tooltip: AppStrings.editInstallment,
              onPressed: () => showAppSheet<void>(
                context,
                FixedExpenseSheet(expense: progress.plan),
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: AsyncContent(
        values: <AsyncValue<Object?>>[
          ref.watch(recurringStreamProvider),
          payments,
        ],
        onRetry: () => ref
          ..invalidate(recurringStreamProvider)
          ..invalidate(installmentPaymentsProvider(recurringId)),
        builder: (context) => progress == null
            ? const EmptyStateView(message: AppStrings.installmentNotFound)
            : _InstallmentContent(
                progress: progress,
                payments: payments.requireValue,
              ),
      ),
    );
  }
}

class _InstallmentContent extends ConsumerWidget {
  const _InstallmentContent({required this.progress, required this.payments});

  final InstallmentProgress progress;
  final List<Transaction> payments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        AppTokens.space16,
        AppTokens.space20,
        AppTokens.space32,
      ),
      children: <Widget>[
        Center(
          child: OrbitProgressRing(
            progress: progress.ratio,
            arcColor: progress.isPaidOff
                ? AppTokens.semanticIncome
                : AppTokens.signalOrange,
            size: 200.0,
            strokeWidth: 10.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text('${progress.percent}%', style: AppTextStyles.screenTitle),
                Text(
                  progress.isPaidOff
                      ? AppStrings.installmentPaidOff
                      : AppStrings.periodsLeft(progress.remainingPeriods),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        _InstallmentFigures(
          progress: progress,
          today: ref.watch(todayProvider),
        ),
        if (!progress.isPaidOff) ...<Widget>[
          const SizedBox(height: AppTokens.space16),
          PillButton(
            label: AppStrings.recordInstallment,
            icon: Icons.add_rounded,
            fullWidth: true,
            onPressed: () => showAppSheet<void>(
              context,
              TransactionSheet(initialInstallmentId: progress.plan.id),
            ),
          ),
        ],
        const SectionHeader(title: AppStrings.installmentHistory),
        if (payments.isEmpty)
          const Text(
            AppStrings.emptyInstallmentHistory,
            style: AppTextStyles.body,
          )
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (final payment in payments)
                  TransactionTile(transaction: payment, showDate: true),
              ],
            ),
          ),
      ],
    );
  }
}

class _InstallmentFigures extends StatelessWidget {
  const _InstallmentFigures({required this.progress, required this.today});

  final InstallmentProgress progress;
  final DateTime today;

  static String _dueLabel(DateTime dueDate, DateTime today) {
    final daysLeft = daysBetween(today, dueDate);
    final date = formatDate(dueDate);
    return daysLeft < 0
        ? '$date · ${AppStrings.overdue}'
        : '$date · ${AppStrings.daysLeft(daysLeft)}';
  }

  @override
  Widget build(BuildContext context) {
    final plan = progress.plan;
    final figures = <String, String>{
      AppStrings.installmentPaid: formatMoneyVnd(progress.paid),
      AppStrings.installmentRemaining: formatMoneyVnd(progress.remaining),
      AppStrings.installmentTotal: formatMoneyVnd(progress.total),
      AppStrings.installmentMonthly: formatMoneyVnd(plan.amount),
      if (progress.nextDueDate case final nextDueDate?)
        AppStrings.nextInstallmentDue: _dueLabel(nextDueDate, today),
      if (progress.finalDueDate case final finalDueDate?)
        AppStrings.finalInstallmentDue: formatDate(finalDueDate),
    };
    return SurfaceCard(
      child: Column(
        spacing: AppTokens.space12,
        children: <Widget>[
          for (final MapEntry(key: label, value: value) in figures.entries)
            Row(
              children: <Widget>[
                Text(label, style: AppTextStyles.body),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(value, style: AppTextStyles.itemTitle),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
