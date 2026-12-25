import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/budget.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/budget_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/features/transactions/presentation/category_grid.dart';

/// Đặt hoặc sửa dự tính của một danh mục trong tháng đang xem.
class BudgetSheet extends ConsumerStatefulWidget {
  const BudgetSheet({
    super.key,
    this.budget,
    this.initialType = TransactionType.expense,
  });

  /// Dự tính cần sửa; `null` là đặt mới.
  final Budget? budget;
  final String initialType;

  @override
  ConsumerState<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends ConsumerState<BudgetSheet> with SaveFormState {
  late final Budget? _budget = widget.budget;
  late String _type = _budget?.type ?? widget.initialType;
  late String? _categoryId = _budget?.categoryId;
  late final TextEditingController _amountController = TextEditingController(
    text: _budget == null ? '' : formatGrouped(_budget.plannedAmount),
  );

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  /// Danh mục chưa có dự tính trong tháng, để không vô tình ghi đè.
  List<Category> get _availableCategories {
    final plannedIds = ref
        .watch(selectedMonthBudgetsProvider)
        .map((budget) => budget.categoryId)
        .toSet();
    return ref
        .watch(categoriesProvider)
        .where(
          (category) =>
              category.type == _type && !plannedIds.contains(category.id),
        )
        .toList();
  }

  void _save() {
    final amount = parseMoney(_amountController.text);
    final categoryId = _categoryId;
    if (categoryId == null || amount <= 0) {
      showFormError(
        categoryId == null
            ? AppStrings.selectCategory
            : AppStrings.pleaseEnterAmount,
      );
      return;
    }
    final budget = Budget(
      monthKey: _budget?.monthKey ?? ref.read(selectedMonthKeyProvider),
      categoryId: categoryId,
      type: _type,
      plannedAmount: amount,
    );
    submitForm(
      (uid) => ref.read(budgetRepositoryProvider).saveBudget(uid, budget),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budget = _budget;
    final String monthKey =
        budget?.monthKey ?? ref.watch(selectedMonthKeyProvider);
    final categories = _availableCategories;
    final categoryId = _categoryId;
    return AppSheet(
      title: budget == null
          ? AppStrings.setBudget
          : ref.watch(categoryMapProvider)[budget.categoryId]?.name ??
                AppStrings.uncategorized,
      trailing: Text(formatMonthLabel(monthKey), style: AppTextStyles.label),
      footer: buildSaveFooter(
        onSave: _save,
        secondaryActions: <String, VoidCallback>{
          if (budget != null)
            AppStrings.deleteBudget: () => submitForm(
              (uid) => ref
                  .read(budgetRepositoryProvider)
                  .deleteBudget(
                    uid,
                    monthKey: budget.monthKey,
                    categoryId: budget.categoryId,
                  ),
            ),
        },
      ),
      children: <Widget>[
        if (budget == null) ...<Widget>[
          SegmentedPills<String>(
            options: const <String, String>{
              TransactionType.expense: AppStrings.expense,
              TransactionType.income: AppStrings.income,
            },
            selected: _type,
            onChanged: (type) => setState(() {
              _type = type;
              _categoryId = null;
            }),
          ),
          const SizedBox(height: AppTokens.space16),
          if (categories.isEmpty)
            const Text(
              AppStrings.allCategoriesPlanned,
              style: AppTextStyles.body,
            )
          else
            CategoryGrid(
              categories: categories,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
        ],
        const FieldLabel(AppStrings.plannedAmount),
        MoneyField(controller: _amountController, autofocus: budget != null),
        if (categoryId != null)
          _LastMonthHint(categoryId: categoryId, monthKey: monthKey),
      ],
    );
  }
}

/// Gợi ý theo số thực tế của tháng trước để dễ ước lượng.
class _LastMonthHint extends ConsumerWidget {
  const _LastMonthHint({required this.categoryId, required this.monthKey});

  final String categoryId;
  final String monthKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaries = ref.watch(monthSummariesStreamProvider).value;
    final lastMonth =
        summaries?[shiftMonthKey(monthKey, -1)]?.byCategory[categoryId] ?? 0;
    if (lastMonth <= 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.space8),
      child: Text(
        AppStrings.lastMonthActual(formatMoneyVnd(lastMonth)),
        style: AppTextStyles.caption,
      ),
    );
  }
}
