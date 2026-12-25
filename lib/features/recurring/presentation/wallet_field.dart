import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/option_sheet.dart';
import 'package:quy_dao/data/models/wallet.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';

/// Ô chọn ví trừ hoặc nhận tiền của mẫu định kỳ và khoản cố định.
class WalletField extends ConsumerWidget {
  const WalletField({super.key, required this.wallet, required this.onChanged});

  final Wallet? wallet;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PickerField(
    text: wallet?.name ?? AppStrings.selectWallet,
    leading: Icon(walletIcon(wallet?.type), size: 20.0),
    onTap: () async {
      final option = await showOptionSheet<String>(
        context,
        title: AppStrings.selectWallet,
        selected: wallet?.id,
        options: <SheetOption<String>>[
          for (final wallet in ref.read(walletsProvider))
            SheetOption<String>(
              value: wallet.id,
              label: wallet.name,
              leading: Icon(walletIcon(wallet.type)),
            ),
        ],
      );
      if (option != null) onChanged(option.value);
    },
  );
}
