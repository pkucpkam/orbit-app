import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_providers.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expense_sheet.dart';
import 'package:quy_dao/features/recurring/presentation/payment_amount_sheet.dart';
import 'package:quy_dao/features/transactions/application/transaction_actions.dart';

/// Một khoản cố định: tick để trừ tiền ví, bỏ tick để hoàn lại. Chạm vào phần
/// còn lại của dòng để sửa khoản, hoặc xem tiến độ nếu là trả góp.
class FixedExpenseTile extends ConsumerStatefulWidget {
  const FixedExpenseTile(this.item, {super.key});

  final FixedExpenseItem item;

  @override
  ConsumerState<FixedExpenseTile> createState() => _FixedExpenseTileState();
}

class _FixedExpenseTileState extends ConsumerState<FixedExpenseTile> {
  /// Chặn chạm hai lần trong lúc đang ghi.
  bool _isSaving = false;

  Future<void> _toggle(String title) async {
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(transactionActionsProvider);
    final (:expense, dueDate: _, :amountDue, :payment) = widget.item;
    final monthKey = ref.read(selectedMonthKeyProvider);

    int? amount;
    if (payment == null && expense.isVariableAmount) {
      amount = await showAppSheet<int>(
        context,
        PaymentAmountSheet(title: title, expectedAmount: amountDue),
      );
      if (amount == null || !mounted) return;
    }
    setState(() => _isSaving = true);
    try {
      if (payment == null) {
        final created = await ref
            .read(fixedExpenseActionsProvider)
            .pay(widget.item, monthKey, amount: amount);
        showUndoNotice(
          messenger,
          AppStrings.fixedExpensePaid(title, formatMoneyVnd(created.amount)),
          onUndo: () => actions.delete(created),
        );
      } else {
        await actions.delete(payment);
        showUndoNotice(
          messenger,
          AppStrings.fixedExpenseRefunded(
            title,
            formatMoneyVnd(payment.amount),
          ),
          onUndo: () => actions.restore(payment),
        );
      }
    } on FixedExpenseAlreadyPaidException {
      showNoticeOn(messenger, AppStrings.fixedExpensePaidElsewhere);
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (:expense, :dueDate, :amountDue, :payment) = widget.item;
    final isPaid = payment != null;
    final isOverdue = !isPaid && dueDate.isBefore(ref.watch(todayProvider));
    // Chưa tới tháng đó thì chưa thể trừ tiền.
    final isFutureMonth =
        ref
            .watch(selectedMonthKeyProvider)
            .compareTo(ref.watch(currentMonthKeyProvider)) >
        0;
    final title = recurringName(expense, ref.watch(categoryMapProvider));
    final installment = ref
        .watch(installmentsProvider)
        .where((progress) => progress.plan.id == expense.id)
        .firstOrNull;
    final date = formatShortDate(payment?.date ?? dueDate);
    final walletName = ref
        .watch(walletMapProvider)[payment?.walletId ?? expense.walletId]
        ?.name;
    return InkWell(
      onTap: () => isInstallment(expense)
          ? context.push(AppRoutes.installmentDetail(expense.id))
          : showAppSheet<void>(context, FixedExpenseSheet(expense: expense)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space4,
          AppTokens.space4,
          AppTokens.space16,
          AppTokens.space4,
        ),
        child: Row(
          children: <Widget>[
            Checkbox(
              value: isPaid,
              semanticLabel: title,
              activeColor: AppTokens.semanticIncome,
              onChanged: _isSaving || isFutureMonth
                  ? null
                  : (_) => _toggle(title),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.itemTitle.copyWith(
                      color: isPaid ? AppTokens.slateGray : null,
                      decoration: isPaid ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    <String>[
                      isPaid ? AppStrings.paidOn(date) : AppStrings.dueOn(date),
                      if (installment != null)
                        AppStrings.installmentPercent(installment.percent),
                      ?walletName,
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: isOverdue ? AppTokens.clayBrown : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            Text(
              !isPaid && expense.isVariableAmount
                  ? AppStrings.approximately(formatMoneyVnd(amountDue))
                  : formatMoneyVnd(payment?.amount ?? amountDue),
              style: AppTextStyles.itemTitle.copyWith(
                color: isPaid ? AppTokens.slateGray : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dòng tổng: đã chi bao nhiêu khoản, còn phải chi bao nhiêu tiền.
class FixedExpenseSummary extends StatelessWidget {
  const FixedExpenseSummary(this.items, {super.key});

  final List<FixedExpenseItem> items;

  @override
  Widget build(BuildContext context) {
    final paidCount = items.where((item) => item.payment != null).length;
    final remaining = unpaidTotal(items);
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: AppTokens.space12,
        children: <Widget>[
          Text(
            AppStrings.fixedExpenseProgress(paidCount, items.length),
            style: AppTextStyles.caption,
          ),
          Text(
            remaining == 0
                ? AppStrings.fixedExpenseAllPaid
                : AppStrings.fixedExpenseRemaining(formatMoneyVnd(remaining)),
            style: AppTextStyles.caption.copyWith(
              fontWeight: AppTokens.weightMedium,
            ),
          ),
        ],
      ),
    );
  }
}
