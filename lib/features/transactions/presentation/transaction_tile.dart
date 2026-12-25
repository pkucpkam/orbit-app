import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/widgets/amount_text.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';

/// Một dòng giao dịch; chạm để sửa.
class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.showDate = false,
  });

  final Transaction transaction;

  /// Hiện ngày khi danh sách không được nhóm theo ngày.
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryMapProvider)[transaction.categoryId];
    final wallets = ref.watch(walletMapProvider);
    final walletName = wallets[transaction.walletId]?.name;
    final isTransfer = transaction.type == TransactionType.transfer;
    final isSaving = transaction.type == TransactionType.saving;
    final goalName = isSaving
        ? ref
              .watch(allGoalsStreamProvider)
              .value
              ?.where((goal) => goal.id == transaction.goalId)
              .firstOrNull
              ?.name
        : null;

    final kind = isTransfer || isSaving
        ? AppStrings.transactionTypeLabel(
            transaction.type,
            isWithdrawal: transaction.isWithdrawal,
          )
        : category?.name ?? AppStrings.uncategorized;
    final source = isTransfer
        ? '$walletName → ${wallets[transaction.toWalletId]?.name}'
        : walletName;
    final title = transaction.note.isEmpty ? kind : transaction.note;
    final details = <String>[
      if (showDate) formatShortDate(transaction.date),
      if (transaction.note.isNotEmpty) kind,
      ?goalName,
      ?source,
    ].join(' · ');

    return InkWell(
      onTap: () =>
          showAppSheet<void>(context, TransactionSheet(original: transaction)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        child: Row(
          children: <Widget>[
            CategoryAvatar(
              iconName: switch (transaction.type) {
                TransactionType.transfer => 'transfer',
                TransactionType.saving => 'savings',
                _ => category?.icon ?? 'tag',
              },
              colorToken: isTransfer
                  ? 'blue'
                  : (isSaving ? 'orange' : category?.colorToken),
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
                  if (details.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2.0),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            if (transaction.isPending)
              const Padding(
                padding: EdgeInsets.only(right: 6.0),
                child: Icon(
                  Icons.cloud_upload_outlined,
                  size: 15.0,
                  color: AppTokens.slateGray,
                  semanticLabel: AppStrings.pendingSync,
                ),
              ),
            AmountText(
              amount: transaction.amount,
              type: switch (transaction.type) {
                TransactionType.income => AmountDisplayType.income,
                TransactionType.expense => AmountDisplayType.expense,
                _ => AmountDisplayType.neutral,
              },
              fontSize: 15.0,
            ),
          ],
        ),
      ),
    );
  }
}
