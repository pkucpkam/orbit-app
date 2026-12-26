import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/features/recurring/application/recurring_poster.dart';
import 'package:quy_dao/features/recurring/domain/recurring_schedule.dart';
import 'package:quy_dao/features/recurring/presentation/wallet_field.dart';
import 'package:quy_dao/features/transactions/presentation/category_grid.dart';

/// Tạo, sửa, tạm dừng hoặc xóa một mẫu giao dịch định kỳ.
class RecurringSheet extends ConsumerStatefulWidget {
  const RecurringSheet({super.key, this.recurring});

  final RecurringTransaction? recurring;

  @override
  ConsumerState<RecurringSheet> createState() => _RecurringSheetState();
}

class _RecurringSheetState extends ConsumerState<RecurringSheet>
    with SaveFormState {
  static const int _maxYearsAhead = 5;

  late final RecurringTransaction? _original = widget.recurring;
  late final DateTime _today = ref.read(todayProvider);
  late String _type = _original?.type ?? TransactionType.expense;
  late String _frequency = _original?.frequency ?? RecurringFrequency.monthly;
  late String? _categoryId = _original?.categoryId;
  late String? _walletId = _original?.walletId;
  late DateTime _nextDate = _original?.nextDate ?? _today;
  late bool _isActive = _original?.active ?? true;
  late final TextEditingController _amountController = TextEditingController(
    text: _original == null ? '' : formatGrouped(_original.amount),
  );
  late final TextEditingController _noteController = TextEditingController(
    text: _original?.note,
  );

  Wallet? get _wallet =>
      ref.watch(walletMapProvider)[_walletId] ??
      ref.watch(walletsProvider).firstOrNull;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = parseMoney(_amountController.text);
    final categoryId = _categoryId;
    final wallet = _wallet;
    if (amount <= 0 || categoryId == null || wallet == null) {
      showFormError(
        amount <= 0
            ? AppStrings.pleaseEnterAmount
            : (categoryId == null
                  ? AppStrings.selectCategory
                  : AppStrings.needWallet),
      );
      return;
    }
    final (:startDate, :nextDate) = _schedule();
    submitForm((uid) async {
      await ref
          .read(recurringRepositoryProvider)
          .save(
            uid,
            RecurringTransaction(
              id: _original?.id ?? '',
              type: _type,
              amount: amount,
              walletId: wallet.id,
              categoryId: categoryId,
              note: _noteController.text.trim(),
              frequency: _frequency,
              startDate: startDate,
              nextDate: nextDate,
              active: _isActive,
            ),
          );
      // Kỳ đầu tiên có thể rơi đúng vào hôm nay.
      ref.invalidate(recurringPostingProvider);
    });
  }

  /// Giữ ngày gốc nếu lịch không đổi, để lịch ngày 31 không bị trôi về 28.
  /// Mẫu tạm dừng rồi bật lại sẽ bỏ qua các kỳ đã lỡ thay vì ghi bù hàng loạt.
  ({DateTime startDate, DateTime nextDate}) _schedule() {
    final original = _original;
    final isUnchanged =
        original != null &&
        original.frequency == _frequency &&
        daysBetween(original.nextDate, _nextDate) == 0;
    final startDate = isUnchanged ? original.startDate : _nextDate;
    final isPastDue = daysBetween(_nextDate, _today) > 0;
    return (
      startDate: startDate,
      nextDate: isPastDue
          ? occurrenceOnOrAfter(
              start: startDate,
              frequency: _frequency,
              notBefore: _today,
            )
          : _nextDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    final categories = ref
        .watch(categoriesProvider)
        .where((category) => category.type == _type)
        .toList();
    return AppSheet(
      title: original == null
          ? AppStrings.addRecurring
          : AppStrings.editRecurring,
      footer: buildSaveFooter(
        onSave: _save,
        secondaryActions: <String, VoidCallback>{
          if (original != null)
            AppStrings.deleteRecurring: () => submitForm(
              (uid) => ref
                  .read(recurringRepositoryProvider)
                  .delete(uid, original.id),
            ),
        },
      ),
      children: <Widget>[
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
        const FieldLabel(AppStrings.amount),
        MoneyField(
          controller: _amountController,
          onChanged: (_) => clearFormError(),
        ),
        const FieldLabel(AppStrings.category),
        CategoryGrid(
          type: _type,
          categories: categories,
          selectedId: _categoryId,
          onSelected: (id) => setState(() => _categoryId = id),
        ),
        const FieldLabel(AppStrings.wallet),
        WalletField(
          wallet: _wallet,
          onChanged: (id) => setState(() => _walletId = id),
        ),
        const FieldLabel(AppStrings.frequency),
        SegmentedPills<String>(
          options: AppStrings.frequencyLabels,
          selected: _frequency,
          onChanged: (frequency) => setState(() => _frequency = frequency),
        ),
        const FieldLabel(AppStrings.nextDate),
        DateField(
          value: _nextDate,
          firstDate: _today,
          lastDate: DateTime(_today.year + _maxYearsAhead, _today.month),
          onChanged: (date) => setState(() => _nextDate = date),
        ),
        const FieldLabel(AppStrings.note),
        TextField(
          controller: _noteController,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppTokens.space8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _isActive,
          onChanged: (isActive) => setState(() => _isActive = isActive),
          title: const Text(
            AppStrings.recurringActive,
            style: AppTextStyles.itemTitle,
          ),
          subtitle: const Text(
            AppStrings.recurringHint,
            style: AppTextStyles.caption,
          ),
        ),
      ],
    );
  }
}
