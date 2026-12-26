import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/saving_goal.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/goal_repository.dart';
import 'package:quy_dao/features/savings/domain/goal_progress.dart';

/// Tạo hoặc sửa mục tiêu tiết kiệm (SAV-1).
class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({super.key, this.goal});

  /// Mục tiêu cần sửa; `null` là tạo mới.
  final SavingGoal? goal;

  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> with SaveFormState {
  static const Duration _defaultDuration = Duration(days: 180);
  static const int _maxYears = 50;

  late final SavingGoal? _goal = widget.goal;
  late final DateTime _today = ref.read(todayProvider);
  late final TextEditingController _nameController = TextEditingController(
    text: _goal?.name,
  );
  late final TextEditingController _targetController = TextEditingController(
    text: _goal == null ? '' : formatGrouped(_goal.targetAmount),
  );
  final TextEditingController _savedController = TextEditingController();
  late DateTime _targetDate = _goal?.targetDate ?? _today.add(_defaultDuration);
  late String _colorToken = _goal?.colorToken ?? AppTokens.defaultColorToken;
  late String _icon = _goal?.icon ?? AppStrings.goalEmojis.first;

  int get _target => parseMoney(_targetController.text);
  int get _saved => _goal?.savedAmount ?? parseMoney(_savedController.text);

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_nameController.text.trim().isEmpty) return AppStrings.enterGoalName;
    if (_target <= 0) return AppStrings.pleaseEnterAmount;
    // Mục tiêu mới phải còn khoản để gom; mục tiêu cũ có thể hạ đích xuống.
    if (_goal == null && _saved >= _target) return AppStrings.savedOverTarget;
    return null;
  }

  void _save() {
    final error = _validate();
    if (error != null) {
      showFormError(error);
      return;
    }
    final repository = ref.read(goalRepositoryProvider);
    final goal = _goal;
    submitForm(
      (uid) => goal == null
          ? repository.createGoal(uid, _buildNewGoal())
          : repository.updateGoal(uid, _buildEditedGoal(goal)),
    );
  }

  SavingGoal _buildNewGoal() => SavingGoal(
    id: '',
    name: _nameController.text.trim(),
    targetAmount: _target,
    savedAmount: _saved,
    startDate: _today,
    targetDate: _targetDate,
    icon: _icon,
    colorToken: _colorToken,
    // Số có sẵn đã vượt mốc nào thì ghi nhận luôn, không chúc mừng muộn.
    milestonesReached: milestonesFor(
      savedAmount: _saved,
      targetAmount: _target,
    ),
  );

  /// Đổi số tiền đích có thể khiến mục tiêu hoàn thành hoặc mở lại.
  SavingGoal _buildEditedGoal(SavingGoal goal) {
    final edited = goal.copyWith(
      name: _nameController.text.trim(),
      targetAmount: _target,
      targetDate: _targetDate,
      icon: _icon,
      colorToken: _colorToken,
    );
    final update = evaluateGoal(edited, goal.savedAmount);
    return edited.copyWith(
      status: update.status,
      milestonesReached: <int>[
        ...goal.milestonesReached,
        ...update.newMilestones,
      ],
      completedAt: update.status == GoalStatus.completed
          ? goal.completedAt ?? DateTime.now()
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: _goal == null ? AppStrings.newGoal : AppStrings.editGoal,
      footer: buildSaveFooter(onSave: _save),
      children: <Widget>[
        EmojiPicker(
          values: AppStrings.goalEmojis,
          selected: _icon,
          onChanged: (icon) => setState(() => _icon = icon),
        ),
        const FieldLabel(AppStrings.goalName),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: AppStrings.goalNameHint),
        ),
        const FieldLabel(AppStrings.goalTargetAmount),
        MoneyField(
          controller: _targetController,
          onChanged: (_) => clearFormError(),
        ),
        if (_goal == null) ...<Widget>[
          const FieldLabel(AppStrings.alreadySaved),
          MoneyField(
            controller: _savedController,
            onChanged: (_) => clearFormError(),
          ),
        ],
        const FieldLabel(AppStrings.deadline),
        DateField(
          value: _targetDate,
          firstDate: _today.add(const Duration(days: 1)),
          lastDate: DateTime(_today.year + _maxYears),
          onChanged: (date) => setState(() => _targetDate = date),
        ),
        const FieldLabel(AppStrings.color),
        ColorTokenPicker(
          selected: _colorToken,
          onChanged: (token) => setState(() => _colorToken = token),
        ),
        if (_target > _saved) ...<Widget>[
          const SizedBox(height: AppTokens.space16),
          Text(
            AppStrings.monthlyNeeded(
              formatMoneyVnd(
                monthlySavingNeeded(
                  targetAmount: _target,
                  savedAmount: _saved,
                  targetDate: _targetDate,
                  today: _today,
                ),
              ),
            ),
            style: AppTextStyles.itemTitle,
          ),
        ],
      ],
    );
  }
}
