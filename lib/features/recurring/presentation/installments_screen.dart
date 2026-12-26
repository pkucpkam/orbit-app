import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_sheet.dart';
import 'package:quy_dao/features/recurring/presentation/installment_tile.dart';

/// Theo dõi các khoản trả góp (TXN-7).
class InstallmentsScreen extends ConsumerWidget {
  const InstallmentsScreen({super.key});

  static void _create(BuildContext context) => showAppSheet<void>(
    context,
    const FixedExpenseSheet(isNewInstallment: true),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurring = ref.watch(recurringStreamProvider);
    final planIds = <String>[
      for (final plan in recurring.value ?? const <RecurringTransaction>[])
        if (isInstallment(plan)) plan.id,
    ];
    final items = ref.watch(installmentsProvider);
    final active = items.where((item) => !item.isPaidOff).toList();
    final paidOff = items.where((item) => item.isPaidOff).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.installments),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addInstallment,
            onPressed: () => _create(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: AsyncContent(
        values: <AsyncValue<Object?>>[
          recurring,
          for (final id in planIds) ref.watch(installmentPaymentsProvider(id)),
        ],
        onRetry: () => ref
          ..invalidate(recurringStreamProvider)
          ..invalidate(installmentPaymentsProvider),
        builder: (context) => items.isEmpty
            ? EmptyStateView(
                message: AppStrings.emptyInstallments,
                icon: Icons.credit_score_rounded,
                actionLabel: AppStrings.addInstallment,
                onAction: () => _create(context),
              )
            : ListView(
                padding: const EdgeInsets.all(AppTokens.space20),
                children: <Widget>[
                  if (active.isNotEmpty) ...<Widget>[
                    Text(
                      AppStrings.installmentTotalRemaining(
                        formatMoneyVnd(
                          active.fold(0, (sum, item) => sum + item.remaining),
                        ),
                      ),
                      style: AppTextStyles.body,
                    ),
                    const SizedBox(height: AppTokens.space12),
                    InstallmentList(active),
                  ],
                  if (paidOff.isNotEmpty) ...<Widget>[
                    const SectionHeader(title: AppStrings.installmentPaidOff),
                    InstallmentList(paidOff),
                  ],
                ],
              ),
      ),
    );
  }
}
