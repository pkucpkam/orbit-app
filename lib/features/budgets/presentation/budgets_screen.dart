import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/budget_bar.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/month_switcher.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/budget.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/budget_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/features/budgets/domain/budget_math.dart';
import 'package:quy_dao/features/budgets/presentation/budget_sheet.dart';
import 'package:quy_dao/features/home/application/overview_providers.dart';
import 'package:quy_dao/features/transactions/application/transaction_filter_provider.dart';

/// Dự tính thu chi theo tháng (BUD-1 đến BUD-3).
class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  String _type = TransactionType.expense;
  bool _isCopying = false;

  Future<void> _copyLastMonth() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final monthKey = ref.read(selectedMonthKeyProvider);
    setState(() => _isCopying = true);
    try {
      final copied = await ref
          .read(budgetRepositoryProvider)
          .copyFromPreviousMonth(
            uid,
            fromMonthKey: shiftMonthKey(monthKey, -1),
            toMonthKey: monthKey,
          );
      showNoticeOn(
        messenger,
        copied == 0
            ? AppStrings.nothingToCopy
            : AppStrings.budgetsCopied(copied),
      );
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    } finally {
      if (mounted) setState(() => _isCopying = false);
    }
  }

  void _openSheet() =>
      showAppSheet<void>(context, BudgetSheet(initialType: _type));

  @override
  Widget build(BuildContext context) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    return Scaffold(
      body: Column(
        children: <Widget>[
          const MonthSwitcher(),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[
                ref.watch(budgetsStreamProvider(monthKey)),
                ref.watch(monthSummariesStreamProvider),
              ],
              onRetry: () => ref
                ..invalidate(budgetsStreamProvider(monthKey))
                ..invalidate(monthSummariesStreamProvider),
              builder: (_) => _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final categories = ref.watch(categoryMapProvider);
    final spent = ref.watch(selectedMonthSummaryProvider).byCategory;
    final budgets =
        ref
            .watch(selectedMonthBudgetsProvider)
            .where((budget) => budget.type == _type)
            .toList()
          ..sort((a, b) => b.plannedAmount.compareTo(a.plannedAmount));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space20,
        0.0,
        AppTokens.space20,
        AppTokens.space32,
      ),
      children: <Widget>[
        const _PlanSummary(),
        const SizedBox(height: AppTokens.space16),
        SegmentedPills<String>(
          options: const <String, String>{
            TransactionType.expense: AppStrings.plannedExpense,
            TransactionType.income: AppStrings.plannedIncome,
          },
          selected: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        const SizedBox(height: AppTokens.space16),
        if (budgets.isEmpty)
          EmptyStateView(
            message: AppStrings.emptyBudgets,
            icon: Icons.pie_chart_outline_rounded,
            actionLabel: AppStrings.setBudget,
            onAction: _openSheet,
          ),
        for (final budget in budgets)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space8),
            child: _BudgetCard(
              budget: budget,
              actual: spent[budget.categoryId] ?? 0,
              name:
                  categories[budget.categoryId]?.name ??
                  AppStrings.uncategorized,
              icon: categories[budget.categoryId]?.icon ?? 'tag',
              colorToken: categories[budget.categoryId]?.colorToken,
            ),
          ),
        const SizedBox(height: AppTokens.space8),
        if (budgets.isNotEmpty)
          PillButton(
            label: AppStrings.setBudget,
            icon: Icons.add_rounded,
            fullWidth: true,
            onPressed: _openSheet,
          ),
        const SizedBox(height: AppTokens.space8),
        PillButton(
          label: AppStrings.copyFromLastMonth,
          icon: Icons.copy_rounded,
          variant: PillButtonVariant.secondary,
          fullWidth: true,
          isLoading: _isCopying,
          onPressed: _copyLastMonth,
        ),
      ],
    );
  }
}

/// So sánh thu, chi và dư giữa dự tính với thực tế.
class _PlanSummary extends ConsumerWidget {
  const _PlanSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(monthOverviewProvider);
    return SurfaceCard(
      child: Table(
        columnWidths: const <int, TableColumnWidth>{0: IntrinsicColumnWidth()},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: <TableRow>[
          const TableRow(
            children: <Widget>[
              SizedBox.shrink(),
              _HeaderCell(AppStrings.planned),
              _HeaderCell(AppStrings.actual),
            ],
          ),
          _row(
            AppStrings.income,
            overview.plannedIncome,
            overview.summary.totalIncome,
          ),
          _row(
            AppStrings.expense,
            overview.plannedExpense,
            overview.summary.totalExpense,
          ),
          _row(
            AppStrings.balanceShort,
            overview.plannedBalance,
            overview.actualBalance,
            isTotal: true,
          ),
        ],
      ),
    );
  }

  static TableRow _row(
    String label,
    int planned,
    int actual, {
    bool isTotal = false,
  }) => TableRow(
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Text(
          label,
          style: isTotal ? AppTextStyles.itemTitle : AppTextStyles.body,
        ),
      ),
      _MoneyCell(planned, isTotal: isTotal),
      _MoneyCell(actual, isTotal: isTotal),
    ],
  );
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, textAlign: TextAlign.right, style: AppTextStyles.caption);
}

class _MoneyCell extends StatelessWidget {
  const _MoneyCell(this.amount, {required this.isTotal});

  final int amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppTokens.space12),
    child: Align(
      alignment: Alignment.centerRight,
      child: FittedBox(
        child: Text(
          formatMoneyVnd(amount),
          style: isTotal ? AppTextStyles.itemTitle : AppTextStyles.body,
        ),
      ),
    ),
  );
}

/// Một danh mục đã đặt dự tính. Chạm thẻ để xem giao dịch, chạm số tiền để sửa.
class _BudgetCard extends ConsumerWidget {
  const _BudgetCard({
    required this.budget,
    required this.actual,
    required this.name,
    required this.icon,
    required this.colorToken,
  });

  final Budget budget;
  final int actual;
  final String name;
  final String icon;
  final String? colorToken;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpense = budget.type == TransactionType.expense;
    final percent = percentOf(actual, budget.plannedAmount);
    final remaining = budget.plannedAmount - actual;
    final status = switch (remaining) {
      <= 0 when !isExpense => AppStrings.incomeReached,
      _ when !isExpense => AppStrings.incomeExpected(formatMoneyVnd(remaining)),
      < 0 => AppStrings.overBudgetBy(formatMoneyVnd(-remaining)),
      _ => AppStrings.budgetLeft(formatMoneyVnd(remaining)),
    };

    return SurfaceCard(
      onTap: () {
        ref
            .read(transactionFilterProvider.notifier)
            .showOnlyCategory(budget.categoryId);
        context.go(AppRoutes.transactions);
      },
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              CategoryAvatar(iconName: icon, colorToken: colorToken),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.itemTitle,
                ),
              ),
              TextButton.icon(
                onPressed: () =>
                    showAppSheet<void>(context, BudgetSheet(budget: budget)),
                style: TextButton.styleFrom(
                  foregroundColor: AppTokens.inkBlack,
                ),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.edit_outlined, size: 15.0),
                label: Text(formatMoneyVnd(budget.plannedAmount)),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space8),
          if (isExpense)
            BudgetBar(spentAmount: actual, plannedAmount: budget.plannedAmount)
          else
            _IncomeBar(percent: percent),
          const SizedBox(height: 6.0),
          // Wrap để hai cụm số xuống dòng thay vì tràn khi cỡ chữ lớn.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppTokens.space12,
              children: <Widget>[
                Text(
                  '${AppStrings.actual} ${formatMoneyVnd(actual)} · $percent%',
                  style: AppTextStyles.caption,
                ),
                Text(
                  status,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: AppTokens.weightMedium,
                    color: isExpense && percent >= budgetWarningPercent
                        ? AppTokens.clayBrown
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thu vượt dự tính là tin tốt nên không dùng màu cảnh báo của [BudgetBar].
class _IncomeBar extends StatelessWidget {
  const _IncomeBar({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: (percent / 100).clamp(0.0, 1.0),
    minHeight: 8.0,
    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
    color: AppTokens.semanticIncome,
    backgroundColor: AppTokens.dustTaupe.withValues(alpha: 0.35),
  );
}
