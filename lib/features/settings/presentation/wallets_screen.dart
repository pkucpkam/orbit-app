import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/pill_button.dart';
import 'package:quy_dao/core/widgets/save_form.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/wallet_repository.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';

/// Quản lý ví (WAL-1).
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallets = ref.watch(allWalletsStreamProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.wallets)),
      body: AsyncContent(
        values: <AsyncValue<Object?>>[wallets],
        onRetry: () => ref.invalidate(allWalletsStreamProvider),
        builder: (context) {
          final active = wallets.requireValue.where((w) => !w.archived);
          final archived = wallets.requireValue.where((w) => w.archived);
          final total = active.fold(0, (sum, wallet) => sum + wallet.balance);
          return ListView(
            padding: const EdgeInsets.all(AppTokens.space20),
            children: <Widget>[
              const Text(AppStrings.totalBalance, style: AppTextStyles.label),
              Text(formatMoneyVnd(total), style: AppTextStyles.screenTitle),
              const SizedBox(height: AppTokens.space16),
              _WalletGroup(active.toList()),
              const SizedBox(height: AppTokens.space16),
              PillButton(
                label: AppStrings.addWallet,
                icon: Icons.add_rounded,
                fullWidth: true,
                onPressed: () =>
                    showAppSheet<void>(context, const WalletSheet()),
              ),
              if (archived.isNotEmpty) ...<Widget>[
                const SectionHeader(title: AppStrings.hidden),
                _WalletGroup(archived.toList()),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _WalletGroup extends StatelessWidget {
  const _WalletGroup(this.wallets);

  final List<Wallet> wallets;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        for (final wallet in wallets)
          ListTile(
            onTap: () =>
                showAppSheet<void>(context, WalletSheet(wallet: wallet)),
            leading: Icon(walletIcon(wallet.type), color: AppTokens.inkBlack),
            title: Text(wallet.name, style: AppTextStyles.itemTitle),
            subtitle: Text(
              AppStrings.walletTypeLabels[wallet.type] ?? '',
              style: AppTextStyles.caption,
            ),
            trailing: Text(
              formatMoneyVnd(wallet.balance),
              style: AppTextStyles.itemTitle,
            ),
          ),
      ],
    ),
  );
}

/// Thêm, sửa, ẩn hoặc hiện lại một ví.
class WalletSheet extends ConsumerStatefulWidget {
  const WalletSheet({super.key, this.wallet});

  final Wallet? wallet;

  @override
  ConsumerState<WalletSheet> createState() => _WalletSheetState();
}

class _WalletSheetState extends ConsumerState<WalletSheet> with SaveFormState {
  late final Wallet? _wallet = widget.wallet;
  late final TextEditingController _nameController = TextEditingController(
    text: _wallet?.name,
  );
  late final TextEditingController _balanceController = TextEditingController(
    text: _wallet == null ? '' : formatGrouped(_wallet.initialBalance),
  );
  late String _type = _wallet?.type ?? WalletType.cash;

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save({bool? isArchived}) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showFormError(AppStrings.enterWalletName);
      return;
    }
    // Mọi giao dịch đều cần ví, nên phải luôn còn ít nhất một ví đang dùng.
    if ((isArchived ?? false) && ref.read(walletsProvider).length <= 1) {
      showFormError(AppStrings.lastWallet);
      return;
    }
    final repository = ref.read(walletRepositoryProvider);
    final initialBalance = parseMoney(_balanceController.text);
    final wallet = _wallet;
    submitForm(
      (uid) => wallet == null
          ? repository.createWallet(
              uid,
              Wallet(
                id: '',
                name: name,
                type: _type,
                balance: initialBalance,
                initialBalance: initialBalance,
                order: ref.read(walletMapProvider).length,
              ),
            )
          : repository.updateWallet(
              uid,
              wallet,
              wallet.copyWith(
                name: name,
                type: _type,
                initialBalance: initialBalance,
                archived: isArchived ?? wallet.archived,
              ),
            ),
    );
  }

  /// Ví đang được khoản lặp lại dùng thì không cho ẩn, nếu không tiền sẽ tiếp
  /// tục bị trừ ở nơi người dùng không còn thấy.
  Future<void> _hide(Wallet wallet) async {
    final recurring = await ref.read(recurringStreamProvider.future);
    if (!mounted) return;
    final usageCount = recurring
        .where((item) => item.walletId == wallet.id)
        .length;
    if (usageCount > 0) {
      showFormError(AppStrings.walletInUse(usageCount));
      return;
    }
    if (wallet.balance != 0) {
      final isConfirmed = await showConfirmDialog(
        context,
        title: AppStrings.hideWalletTitle,
        message: AppStrings.hideWalletMessage(formatMoneyVnd(wallet.balance)),
        confirmLabel: AppStrings.hideWallet,
      );
      if (!isConfirmed || !mounted) return;
    }
    _save(isArchived: true);
  }

  @override
  Widget build(BuildContext context) {
    // Giữ stream sống để _hide đọc được ngay cả khi mở thẳng từ Cài đặt.
    ref.watch(recurringStreamProvider);
    final wallet = _wallet;
    return AppSheet(
      title: wallet == null ? AppStrings.addWallet : AppStrings.editWallet,
      footer: buildSaveFooter(
        onSave: _save,
        secondaryActions: <String, VoidCallback>{
          if (wallet != null)
            if (wallet.archived)
              AppStrings.restore: () => _save(isArchived: false)
            else
              AppStrings.hide: () => _hide(wallet),
        },
      ),
      children: <Widget>[
        SegmentedPills<String>(
          options: AppStrings.walletTypeLabels,
          selected: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        const FieldLabel(AppStrings.walletName),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
        ),
        const FieldLabel(AppStrings.initialBalance),
        MoneyField(controller: _balanceController),
        if (wallet != null) ...<Widget>[
          const SizedBox(height: AppTokens.space8),
          const Text(
            AppStrings.initialBalanceHint,
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );
  }
}
