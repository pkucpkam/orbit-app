import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/option_sheet.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/presentation/wallet_field.dart';
import 'package:quy_dao/features/transactions/presentation/category_grid.dart';

/// Tạo, sửa hoặc xóa một khoản chi cố định hằng tháng.
class FixedExpenseSheet extends ConsumerStatefulWidget {
  const FixedExpenseSheet({super.key, this.expense});

  final RecurringTransaction? expense;

  @override
  ConsumerState<FixedExpenseSheet> createState() => _FixedExpenseSheetState();
}

class _FixedExpenseSheetState extends ConsumerState<FixedExpenseSheet>
    with SaveFormState {
  static const int _maxDueDay = 31;

  late final RecurringTransaction? _original = widget.expense;
  late String? _categoryId = _original?.categoryId;
  late String? _walletId = _original?.walletId;
  late bool _isVariableAmount = _original?.isVariableAmount ?? false;
  late int _dueDay = _original?.dueDay ?? ref.read(todayProvider).day;
  late final TextEditingController _nameController = TextEditingController(
    text: _original?.note,
  );
  late final TextEditingController _amountController = TextEditingController(
    text: _original == null ? '' : formatGrouped(_original.amount),
  );

  Wallet? get _wallet =>
      ref.watch(walletMapProvider)[_walletId] ??
      ref.watch(walletsProvider).firstOrNull;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = parseMoney(_amountController.text);
    final categoryId = _categoryId;
    final wallet = _wallet;
    if (amount <= 0) return showFormError(AppStrings.pleaseEnterAmount);
    if (categoryId == null) return showFormError(AppStrings.selectCategory);
    if (wallet == null) return showFormError(AppStrings.needWallet);

    // Khoản mới bắt đầu từ chu kỳ này, không hiện "chưa chi" ở các tháng cũ.
    final startDate =
        _original?.startDate ??
        cycleStart(
          ref.read(currentMonthKeyProvider),
          ref.read(monthStartDayProvider),
        );
    submitForm(
      (uid) => ref
          .read(recurringRepositoryProvider)
          .save(
            uid,
            RecurringTransaction(
              id: _original?.id ?? '',
              type: TransactionType.expense,
              amount: amount,
              walletId: wallet.id,
              categoryId: categoryId,
              note: _nameController.text.trim(),
              frequency: RecurringFrequency.monthly,
              startDate: startDate,
              nextDate: startDate,
              dueDay: _dueDay,
              isVariableAmount: _isVariableAmount,
            ),
          ),
    );
  }

  Future<void> _pickDueDay() async {
    final option = await showOptionSheet<int>(
      context,
      title: AppStrings.dueDay,
      selected: _dueDay,
      options: <SheetOption<int>>[
        for (var day = 1; day <= _maxDueDay; day++)
          SheetOption<int>(value: day, label: AppStrings.dayOfMonth(day)),
      ],
    );
    if (option != null) setState(() => _dueDay = option.value);
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    return AppSheet(
      title: original == null
          ? AppStrings.addFixedExpense
          : AppStrings.editFixedExpense,
      footer: buildSaveFooter(
        onSave: _save,
        secondaryActions: <String, VoidCallback>{
          if (original != null)
            AppStrings.deleteFixedExpense: () => submitForm(
              (uid) => ref
                  .read(recurringRepositoryProvider)
                  .delete(uid, original.id),
            ),
        },
      ),
      children: <Widget>[
        const FieldLabel(AppStrings.fixedExpenseName),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: AppStrings.fixedExpenseNameHint,
          ),
        ),
        const FieldLabel(AppStrings.amount),
        MoneyField(controller: _amountController),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _isVariableAmount,
          onChanged: (isVariable) =>
              setState(() => _isVariableAmount = isVariable),
          title: const Text(
            AppStrings.variableAmount,
            style: AppTextStyles.itemTitle,
          ),
          subtitle: const Text(
            AppStrings.variableAmountHint,
            style: AppTextStyles.caption,
          ),
        ),
        const FieldLabel(AppStrings.dueDay),
        PickerField(text: AppStrings.dayOfMonth(_dueDay), onTap: _pickDueDay),
        const FieldLabel(AppStrings.category),
        CategoryGrid(
          categories: ref
              .watch(categoriesProvider)
              .where((category) => category.type == TransactionType.expense)
              .toList(),
          selectedId: _categoryId,
          onSelected: (id) => setState(() => _categoryId = id),
        ),
        const FieldLabel(AppStrings.wallet),
        WalletField(
          wallet: _wallet,
          onChanged: (id) => setState(() => _walletId = id),
        ),
      ],
    );
  }
}
