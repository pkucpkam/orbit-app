import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/features/settings/presentation/month_start_day_picker.dart';

/// Bước bắt buộc cho tài khoản mới: tạo ví đầu tiên và chọn ngày bắt đầu tháng.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  late final TextEditingController _nameController;
  final _walletController = TextEditingController(
    text: AppStrings.defaultWalletName,
  );
  final _balanceController = TextEditingController();
  String _walletType = WalletType.cash;
  int _monthStartDay = 1;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    _nameController = TextEditingController(text: user?.displayName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _walletController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final walletName = _walletController.text.trim();
    if (walletName.isEmpty) {
      setState(() => _errorMessage = AppStrings.enterWalletName);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    final name = _nameController.text.trim();
    final balance = parseMoney(_balanceController.text);
    try {
      // Router tự chuyển sang Tổng quan khi hồ sơ xuất hiện.
      await ref
          .read(userRepositoryProvider)
          .initializeNewUser(
            uid,
            displayName: name.isEmpty ? AppStrings.defaultUserName : name,
            firstWallet: Wallet(
              id: '',
              name: walletName,
              type: _walletType,
              balance: balance,
              initialBalance: balance,
            ),
            monthStartDay: _monthStartDay,
          );
    } catch (_) {
      if (mounted) setState(() => _errorMessage = AppStrings.errorGeneral);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTokens.space24),
                children: <Widget>[
                  const Text(
                    AppStrings.setupTitle,
                    style: AppTextStyles.screenTitle,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const Text(
                    AppStrings.setupSubtitle,
                    style: AppTextStyles.body,
                  ),
                  const FieldLabel(AppStrings.yourName),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: AppStrings.yourNameHint,
                    ),
                  ),
                  const FieldLabel(AppStrings.firstWallet),
                  SegmentedPills<String>(
                    options: AppStrings.walletTypeLabels,
                    selected: _walletType,
                    onChanged: (type) => setState(() => _walletType = type),
                  ),
                  const FieldLabel(AppStrings.walletName),
                  TextField(controller: _walletController),
                  const FieldLabel(AppStrings.currentBalance),
                  MoneyField(controller: _balanceController),
                  const FieldLabel(AppStrings.monthStartDay),
                  MonthStartDayField(
                    value: _monthStartDay,
                    onChanged: (day) => setState(() => _monthStartDay = day),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const Text(
                    AppStrings.monthStartDayHint,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Column(
                children: <Widget>[
                  InlineError(_errorMessage),
                  PillButton(
                    label: AppStrings.finishSetup,
                    fullWidth: true,
                    isLoading: _isSaving,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
