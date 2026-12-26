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
import 'package:quy_dao/core/widgets/option_sheet.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/application/installment_providers.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';
import 'package:quy_dao/features/recurring/presentation/wallet_field.dart';
import 'package:quy_dao/features/transactions/presentation/category_grid.dart';

/// Tạo, sửa hoặc xóa một khoản chi cố định hằng tháng, gồm cả trả góp.
class FixedExpenseSheet extends ConsumerStatefulWidget {
  const FixedExpenseSheet({
    super.key,
    this.expense,
    this.isNewInstallment = false,
  });

  final RecurringTransaction? expense;

  /// Mở sẵn phần trả góp khi thêm mới.
  final bool isNewInstallment;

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
  late bool _isInstallment = _original == null
      ? widget.isNewInstallment
      : isInstallment(_original);
  late int _dueDay = _original?.dueDay ?? ref.read(todayProvider).day;
  late final TextEditingController _nameController = TextEditingController(
    text: _original?.note,
  );
  late final TextEditingController _amountController = TextEditingController(
    text: _original == null ? '' : formatGrouped(_original.amount),
  );

  late final TextEditingController _totalController = TextEditingController(
    text: _formatOptional(_original?.installmentTotal),
  );
  late final TextEditingController _paidBeforeController =
      TextEditingController(
        text: _formatOptional(_original?.installmentPaidBefore),
      );

  static String _formatOptional(int? amount) =>
      amount == null || amount == 0 ? '' : formatGrouped(amount);

  Wallet? get _wallet =>
      ref.watch(walletMapProvider)[_walletId] ??
      ref.watch(walletsProvider).firstOrNull;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _totalController.dispose();
    _paidBeforeController.dispose();
    super.dispose();
  }

  String? _validate(RecurringTransaction draft) {
    final total = draft.installmentTotal;
    if (total != null && total <= 0) return AppStrings.enterInstallmentTotal;
    if (draft.amount <= 0) return AppStrings.pleaseEnterAmount;
    if (total != null && draft.installmentPaidBefore >= total) {
      return AppStrings.paidBeforeTooHigh;
    }
    if (_categoryId == null) return AppStrings.selectCategory;
    if (_wallet == null) return AppStrings.needWallet;
    return null;
  }

  void _save() {
    final draft = _buildDraft();
    final error = _validate(draft);
    if (error != null) return showFormError(error);
    submitForm((uid) => ref.read(recurringRepositoryProvider).save(uid, draft));
  }

  /// Khoản theo dữ liệu đang nhập, dùng cho cả lúc lưu và phần xem trước.
  RecurringTransaction _buildDraft() {
    // Khoản mới bắt đầu từ chu kỳ này, không hiện "chưa chi" ở các tháng cũ.
    final startDate =
        _original?.startDate ??
        cycleStart(
          ref.read(currentMonthKeyProvider),
          ref.read(monthStartDayProvider),
        );
    return RecurringTransaction(
      id: _original?.id ?? '',
      type: TransactionType.expense,
      amount: parseMoney(_amountController.text),
      walletId: _wallet?.id ?? '',
      categoryId: _categoryId ?? '',
      note: _nameController.text.trim(),
      frequency: RecurringFrequency.monthly,
      startDate: startDate,
      nextDate: startDate,
      dueDay: _dueDay,
      isVariableAmount: _isVariableAmount,
      installmentTotal: _isInstallment
          ? parseMoney(_totalController.text)
          : null,
      installmentPaidBefore: _isInstallment
          ? parseMoney(_paidBeforeController.text)
          : 0,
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
          ? (_isInstallment
                ? AppStrings.addInstallment
                : AppStrings.addFixedExpense)
          : (_isInstallment
                ? AppStrings.editInstallment
                : AppStrings.editFixedExpense),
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
          decoration: InputDecoration(
            hintText: _isInstallment
                ? AppStrings.installmentNameHint
                : AppStrings.fixedExpenseNameHint,
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _isInstallment,
          onChanged: (value) => setState(() => _isInstallment = value),
          title: const Text(
            AppStrings.isInstallment,
            style: AppTextStyles.itemTitle,
          ),
          subtitle: const Text(
            AppStrings.isInstallmentHint,
            style: AppTextStyles.caption,
          ),
        ),
        if (_isInstallment) ...<Widget>[
          const FieldLabel(AppStrings.installmentTotal),
          MoneyField(
            controller: _totalController,
            onChanged: (_) => clearFormError(),
          ),
          const FieldLabel(AppStrings.paidBefore),
          MoneyField(
            controller: _paidBeforeController,
            onChanged: (_) => clearFormError(),
          ),
          const SizedBox(height: AppTokens.space4),
          const Text(AppStrings.paidBeforeHint, style: AppTextStyles.caption),
        ],
        FieldLabel(
          _isInstallment ? AppStrings.installmentMonthly : AppStrings.amount,
        ),
        MoneyField(
          controller: _amountController,
          onChanged: (_) => clearFormError(),
        ),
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
        if (_isInstallment) _InstallmentPreview(_buildDraft()),
        const FieldLabel(AppStrings.category),
        CategoryGrid(
          type: TransactionType.expense,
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

/// Còn bao nhiêu kỳ và kỳ cuối vào ngày nào, đổi ngay theo số đang nhập.
class _InstallmentPreview extends ConsumerWidget {
  const _InstallmentPreview(this.draft);

  final RecurringTransaction draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = InstallmentProgress.of(
      draft,
      payments: draft.id.isEmpty
          ? const <Transaction>[]
          : ref.watch(installmentPaymentsProvider(draft.id)).value ??
                const <Transaction>[],
      currentMonthKey: ref.watch(currentMonthKeyProvider),
      monthStartDay: ref.watch(monthStartDayProvider),
    );
    final finalDueDate = progress.finalDueDate;
    if (finalDueDate == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.space12),
      child: Text(
        AppStrings.installmentPreview(
          formatMoneyVnd(progress.remaining),
          progress.remainingPeriods,
          formatDate(finalDueDate),
        ),
        style: AppTextStyles.itemTitle,
      ),
    );
  }
}
