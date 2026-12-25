import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/recurring/presentation/recurring_sheet.dart';

/// Danh sách giao dịch định kỳ (TXN-5).
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  static void _create(BuildContext context) =>
      showAppSheet<void>(context, const RecurringSheet());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recurring = ref.watch(recurringStreamProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.recurring),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.addRecurring,
            onPressed: () => _create(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: AsyncContent(
        values: <AsyncValue<Object?>>[recurring],
        onRetry: () => ref.invalidate(recurringStreamProvider),
        builder: (context) {
          final items = recurring.requireValue
              .where((item) => !isFixedExpense(item))
              .toList();
          if (items.isEmpty) {
            return EmptyStateView(
              message: AppStrings.emptyRecurring,
              icon: Icons.event_repeat_rounded,
              actionLabel: AppStrings.addRecurring,
              onAction: () => _create(context),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppTokens.space20),
            children: <Widget>[for (final item in items) _RecurringCard(item)],
          );
        },
      ),
    );
  }
}

class _RecurringCard extends ConsumerWidget {
  const _RecurringCard(this.recurring);

  final RecurringTransaction recurring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryMapProvider)[recurring.categoryId];
    final isIncome = recurring.type == TransactionType.income;
    final title = recurring.note.isEmpty
        ? category?.name ?? AppStrings.uncategorized
        : recurring.note;
    final schedule = recurring.active
        ? AppStrings.nextOccurrence(formatDate(recurring.nextDate))
        : AppStrings.paused;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: SurfaceCard(
        onTap: () =>
            showAppSheet<void>(context, RecurringSheet(recurring: recurring)),
        child: Row(
          children: <Widget>[
            CategoryAvatar(
              iconName: category?.icon ?? 'tag',
              colorToken: category?.colorToken,
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.itemTitle,
                  ),
                  Text(
                    '${AppStrings.frequencyLabels[recurring.frequency]} · '
                    '$schedule',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            Text(
              formatMoneyVnd(
                isIncome ? recurring.amount : -recurring.amount,
                showPositiveSign: true,
              ),
              style: AppTextStyles.itemTitle.copyWith(
                color: isIncome ? AppTokens.semanticIncome : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
