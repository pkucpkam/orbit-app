import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/option_sheet.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/features/savings/presentation/milestone_celebration_dialog.dart';
import 'package:quy_dao/features/transactions/application/transaction_actions.dart';
import 'package:quy_dao/features/transactions/presentation/amount_keypad.dart';
import 'package:quy_dao/features/transactions/presentation/category_grid.dart';

/// Thêm hoặc sửa giao dịch (TXN-1, TXN-2, TXN-3, SAV-2).
class TransactionSheet extends ConsumerStatefulWidget {
  const TransactionSheet({
    super.key,
    this.original,
    this.initialType = TransactionType.expense,
    this.initialGoalId,
    this.isWithdrawal = false,
  });

  /// Giao dịch cần sửa; `null` là thêm mới.
  final Transaction? original;
  final String initialType;
  final String? initialGoalId;
  final bool isWithdrawal;

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  static final DateTime _firstDate = DateTime(2000);

  late final Transaction? _original = widget.original;
  late String _type = _original?.type ?? widget.initialType;
  late int _amount = _original?.amount ?? 0;
  late bool _isWithdrawal = _original?.isWithdrawal ?? widget.isWithdrawal;
  late DateTime _date = _original?.date ?? DateTime.now();
  late String? _categoryId = _original?.categoryId;
  late String? _walletId = _original?.walletId;
  late String? _toWalletId = _original?.toWalletId;
  late String? _goalId = _original?.goalId ?? widget.initialGoalId;
  late final TextEditingController _noteController = TextEditingController(
    text: _original?.note,
  );

  bool _isSaving = false;
  String? _errorMessage;
  String? _savedMessage;

  bool get _isEditing => _original != null;
  bool get _hasCategory =>
      _type == TransactionType.expense || _type == TransactionType.income;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Lựa chọn hiệu lực: giá trị người dùng chọn, hoặc lần dùng gần nhất, hoặc
  // phần tử đầu tiên. UI và lúc lưu cùng dùng các getter này nên thứ đang được
  // tô sáng luôn là thứ được lưu.
  // -------------------------------------------------------------------------

  List<Category> get _categories => ref
      .watch(categoriesProvider)
      .where((category) => category.type == _type)
      .toList();

  String? get _effectiveCategoryId {
    final uid = ref.read(currentUidProvider) ?? '';
    final candidates = <String?>[
      _categoryId,
      ref.read(appPreferencesProvider).lastCategoryId(uid, _type),
    ];
    final known = ref.watch(categoryMapProvider);
    for (final id in candidates) {
      if (known[id]?.type == _type) return id;
    }
    return _categories.firstOrNull?.id;
  }

  Wallet? get _wallet {
    final uid = ref.read(currentUidProvider) ?? '';
    final wallets = ref.watch(walletsProvider);
    final lastId = ref.read(appPreferencesProvider).lastWalletId(uid);
    return ref.watch(walletMapProvider)[_walletId] ??
        wallets.where((wallet) => wallet.id == lastId).firstOrNull ??
        wallets.firstOrNull;
  }

  Wallet? get _toWallet =>
      ref.watch(walletMapProvider)[_toWalletId] ??
      ref
          .watch(walletsProvider)
          .where((wallet) => wallet.id != _wallet?.id)
          .firstOrNull;

  List<SavingGoal> get _goals {
    final goals =
        ref.watch(allGoalsStreamProvider).value ?? const <SavingGoal>[];
    return goals
        .where(
          (goal) =>
              goal.id == _goalId ||
              goal.status == GoalStatus.active ||
              (_isWithdrawal && goal.savedAmount > 0),
        )
        .toList();
  }

  SavingGoal? get _goal =>
      _goals.where((goal) => goal.id == _goalId).firstOrNull ??
      _goals.firstOrNull;

  // -------------------------------------------------------------------------
  // Lưu
  // -------------------------------------------------------------------------

  String? _validate() {
    if (_amount <= 0) return AppStrings.pleaseEnterAmount;
    if (_wallet == null) return AppStrings.needWallet;
    if (_hasCategory && _effectiveCategoryId == null) {
      return AppStrings.needCategory;
    }
    if (_type == TransactionType.transfer) {
      if (_toWallet == null) return AppStrings.needSecondWallet;
      if (_toWallet!.id == _wallet!.id) return AppStrings.sameWalletTransfer;
    }
    if (_type == TransactionType.saving && _goal == null) {
      return AppStrings.needGoal;
    }
    return null;
  }

  Transaction _buildTransaction() {
    final isSaving = _type == TransactionType.saving;
    return Transaction(
      id: _original?.id ?? '',
      type: _type,
      amount: _amount,
      walletId: _wallet!.id,
      toWalletId: _type == TransactionType.transfer ? _toWallet!.id : null,
      categoryId: _hasCategory ? _effectiveCategoryId : null,
      goalId: isSaving ? _goal!.id : null,
      isWithdrawal: isSaving && _isWithdrawal,
      note: _noteController.text.trim(),
      date: _date,
      monthKey: monthKeyFor(_date, ref.read(monthStartDayProvider)),
      recurringId: _original?.recurringId,
      createdAt: _original?.createdAt,
    );
  }

  Future<void> _submit({bool addAnother = false}) async {
    final error = _validate();
    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _savedMessage = null;
    });
    try {
      final transaction = _buildTransaction();
      final reached = await ref
          .read(transactionActionsProvider)
          .save(transaction, original: _original);
      if (!mounted) return;
      if (addAnother) {
        _prepareNext(transaction);
      } else {
        navigator.pop();
        showNoticeOn(messenger, AppStrings.transactionSaved);
      }
      if (reached != null) {
        await MilestoneCelebrationDialog.show(
          navigator.context,
          goal: reached.goal,
          milestone: reached.milestone,
        );
      }
    } on InsufficientGoalBalanceException catch (error) {
      _showError(AppStrings.goalBalanceTooLow(error.goal.name));
    } catch (_) {
      _showError(AppStrings.errorGeneral);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }

  void _prepareNext(Transaction saved) => setState(() {
    _savedMessage = AppStrings.savedAmountNotice(formatMoneyVnd(saved.amount));
    _amount = 0;
    _noteController.clear();
  });

  /// Bộ chọn ngày trả về 0 giờ; ghép giờ hiện tại để giao dịch trong ngày vẫn
  /// xếp đúng thứ tự nhập.
  void _setDate(DateTime day) {
    final now = DateTime.now();
    setState(
      () => _date = DateTime(
        day.year,
        day.month,
        day.day,
        now.hour,
        now.minute,
        now.second,
      ),
    );
  }

  Future<void> _pickWallet({required bool isDestination}) async {
    final selected = isDestination ? _toWallet : _wallet;
    final option = await showOptionSheet<String>(
      context,
      title: isDestination
          ? AppStrings.destinationWallet
          : AppStrings.selectWallet,
      selected: selected?.id,
      options: <SheetOption<String>>[
        for (final wallet in ref.read(walletsProvider))
          SheetOption<String>(
            value: wallet.id,
            label: wallet.name,
            detail: formatMoneyVnd(wallet.balance),
            leading: Icon(walletIcon(wallet.type)),
          ),
      ],
    );
    if (option == null) return;
    setState(() {
      if (isDestination) {
        _toWalletId = option.value;
      } else {
        _walletId = option.value;
      }
    });
  }

  Future<void> _pickGoal() async {
    final option = await showOptionSheet<String>(
      context,
      title: AppStrings.selectGoal,
      selected: _goal?.id,
      options: <SheetOption<String>>[
        for (final goal in _goals)
          SheetOption<String>(
            value: goal.id,
            label: '${goal.icon} ${goal.name}',
            detail:
                '${AppStrings.savedAmount} ${formatMoneyVnd(goal.savedAmount)}',
          ),
      ],
    );
    if (option != null) setState(() => _goalId = option.value);
  }

  // -------------------------------------------------------------------------
  // Giao diện
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AppSheet(
      title: _isEditing
          ? AppStrings.editTransaction
          : AppStrings.addTransaction,
      footer: Column(
        children: <Widget>[
          InlineError(_errorMessage),
          if (!isKeyboardOpen) ...<Widget>[
            AmountKeypad(
              amount: _amount,
              onChanged: (amount) => setState(() {
                _amount = amount;
                _errorMessage = null;
              }),
            ),
            const SizedBox(height: AppTokens.space12),
          ],
          _buildActions(),
        ],
      ),
      children: <Widget>[
        SegmentedPills<String>(
          options: const <String, String>{
            TransactionType.expense: AppStrings.expense,
            TransactionType.income: AppStrings.income,
            TransactionType.transfer: AppStrings.transfer,
            TransactionType.saving: AppStrings.savingShort,
          },
          selected: _type,
          onChanged: (type) => setState(() {
            _type = type;
            _errorMessage = null;
          }),
        ),
        _AmountDisplay(amount: _amount, savedMessage: _savedMessage),
        if (_hasCategory)
          CategoryGrid(
            categories: _categories,
            selectedId: _effectiveCategoryId,
            onSelected: (id) => setState(() => _categoryId = id),
          ),
        if (_type == TransactionType.saving) ..._buildSavingFields(),
        const SizedBox(height: AppTokens.space16),
        _buildWalletAndDate(),
        const SizedBox(height: AppTokens.space8),
        TextField(
          controller: _noteController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: AppStrings.note),
        ),
      ],
    );
  }

  List<Widget> _buildSavingFields() {
    final goal = _goal;
    return <Widget>[
      SegmentedPills<bool>(
        options: const <bool, String>{
          false: AppStrings.depositMore,
          true: AppStrings.withdraw,
        },
        selected: _isWithdrawal,
        onChanged: (value) => setState(() => _isWithdrawal = value),
      ),
      const FieldLabel(AppStrings.targetAmount),
      if (goal == null)
        const Text(AppStrings.needGoal, style: AppTextStyles.body)
      else
        PickerField(
          text: goal.name,
          leading: Text(goal.icon, style: const TextStyle(fontSize: 20.0)),
          onTap: _pickGoal,
        ),
    ];
  }

  Widget _buildWalletAndDate() {
    final wallet = _wallet;
    final dateField = DateField(
      value: _date,
      firstDate: _firstDate,
      lastDate: DateTime.now(),
      onChanged: _setDate,
    );
    final walletField = PickerField(
      text: wallet?.name ?? AppStrings.selectWallet,
      leading: Icon(walletIcon(wallet?.type), size: 20.0),
      onTap: () => _pickWallet(isDestination: false),
    );
    if (_type != TransactionType.transfer) {
      return Row(
        spacing: AppTokens.space8,
        children: <Widget>[
          Expanded(child: walletField),
          Expanded(child: dateField),
        ],
      );
    }
    final toWallet = _toWallet;
    return Column(
      spacing: AppTokens.space8,
      children: <Widget>[
        Row(
          spacing: AppTokens.space8,
          children: <Widget>[
            Expanded(child: walletField),
            const Icon(Icons.arrow_forward_rounded, size: 18.0),
            Expanded(
              child: PickerField(
                text: toWallet?.name ?? AppStrings.destinationWallet,
                leading: Icon(walletIcon(toWallet?.type), size: 20.0),
                onTap: () => _pickWallet(isDestination: true),
              ),
            ),
          ],
        ),
        dateField,
      ],
    );
  }

  Widget _buildActions() {
    final saveButton = PillButton(
      label: AppStrings.save,
      fullWidth: true,
      isLoading: _isSaving,
      onPressed: _submit,
    );
    if (_isEditing) return saveButton;
    return Row(
      spacing: AppTokens.space8,
      children: <Widget>[
        Expanded(
          child: PillButton(
            label: AppStrings.saveAndContinue,
            variant: PillButtonVariant.secondary,
            fullWidth: true,
            onPressed: _isSaving ? null : () => _submit(addAnother: true),
          ),
        ),
        Expanded(child: saveButton),
      ],
    );
  }
}

/// Icon đại diện cho loại ví.
IconData walletIcon(String? type) => switch (type) {
  WalletType.bank => Icons.account_balance_outlined,
  WalletType.ewallet => Icons.smartphone_rounded,
  _ => Icons.payments_outlined,
};

class _AmountDisplay extends StatelessWidget {
  const _AmountDisplay({required this.amount, required this.savedMessage});

  final int amount;
  final String? savedMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space12),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoneyVnd(amount),
              style: TextStyle(
                fontSize: 38.0,
                fontWeight: AppTokens.weightMedium,
                letterSpacing: -1.0,
                color: amount == 0 ? AppTokens.slateGray : AppTokens.inkBlack,
              ),
            ),
          ),
          if (amount == 0 && savedMessage != null)
            Text(savedMessage!, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
