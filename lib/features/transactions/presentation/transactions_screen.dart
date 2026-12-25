import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/async_content.dart';
import 'package:quy_dao/core/widgets/category_avatar.dart';
import 'package:quy_dao/core/widgets/empty_state_view.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/month_switcher.dart';
import 'package:quy_dao/core/widgets/option_sheet.dart';
import 'package:quy_dao/core/widgets/pill_chip.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/transactions/application/transaction_actions.dart';
import 'package:quy_dao/features/transactions/application/transaction_filter_provider.dart';
import 'package:quy_dao/features/transactions/domain/transaction_filter.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_tile.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final days = groupByDay(ref.watch(filteredTransactionsProvider));
    final hasFilter = !ref.watch(transactionFilterProvider).isEmpty;

    return Scaffold(
      body: Column(
        children: <Widget>[
          const MonthSwitcher(),
          const _SearchField(),
          const _FilterBar(),
          Expanded(
            child: AsyncContent(
              values: <AsyncValue<Object?>>[
                ref.watch(transactionsStreamProvider(monthKey)),
              ],
              skeletonHeights: const <double>[72.0, 72.0, 72.0, 72.0, 72.0],
              onRetry: () =>
                  ref.invalidate(transactionsStreamProvider(monthKey)),
              builder: (context) {
                if (days.isEmpty) return _EmptyResult(hasFilter: hasFilter);
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.space20,
                    0.0,
                    AppTokens.space20,
                    AppTokens.space32,
                  ),
                  itemCount: days.length,
                  itemBuilder: (context, index) => _DayGroup(days[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResult extends ConsumerWidget {
  const _EmptyResult({required this.hasFilter});

  final bool hasFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (hasFilter) {
      return EmptyStateView(
        message: AppStrings.noMatchingTransactions,
        icon: Icons.search_off_rounded,
        actionLabel: AppStrings.clearFilters,
        actionIcon: Icons.filter_alt_off_outlined,
        onAction: ref.read(transactionFilterProvider.notifier).clear,
      );
    }
    return EmptyStateView(
      message: AppStrings.emptyTransactions,
      icon: Icons.receipt_long_outlined,
      actionLabel: AppStrings.addTransaction,
      onAction: () => showAppSheet<void>(context, const TransactionSheet()),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(transactionFilterProvider).query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Bộ lọc có thể bị xóa từ nơi khác nên ô nhập phải đi theo.
    ref.listen(transactionFilterProvider.select((filter) => filter.query), (
      _,
      query,
    ) {
      if (query != _controller.text) _controller.text = query;
    });
    final hasQuery = ref.watch(
      transactionFilterProvider.select((filter) => filter.query.isNotEmpty),
    );
    final notifier = ref.read(transactionFilterProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: notifier.setQuery,
        decoration: InputDecoration(
          hintText: AppStrings.searchTransactions,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: AppStrings.clearSearch,
                  onPressed: () => notifier.setQuery(''),
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
        ),
      ),
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  static const Map<String?, String> _types = <String?, String>{
    null: AppStrings.all,
    TransactionType.expense: AppStrings.expense,
    TransactionType.income: AppStrings.income,
    TransactionType.saving: AppStrings.savingShort,
    TransactionType.transfer: AppStrings.transfer,
  };

  Future<void> _pickCategory(BuildContext context, WidgetRef ref) async {
    final filter = ref.read(transactionFilterProvider);
    final categories = ref
        .read(categoryMapProvider)
        .values
        .where(
          (category) => filter.type == null || category.type == filter.type,
        );
    final option = await showOptionSheet<String?>(
      context,
      title: AppStrings.selectCategory,
      selected: filter.categoryId,
      options: <SheetOption<String?>>[
        const SheetOption<String?>(value: null, label: AppStrings.all),
        for (final category in categories)
          SheetOption<String?>(
            value: category.id,
            label: category.name,
            leading: CategoryAvatar(
              iconName: category.icon,
              colorToken: category.colorToken,
              size: 36.0,
            ),
          ),
      ],
    );
    if (option != null) {
      ref.read(transactionFilterProvider.notifier).setCategory(option.value);
    }
  }

  Future<void> _pickWallet(BuildContext context, WidgetRef ref) async {
    final option = await showOptionSheet<String?>(
      context,
      title: AppStrings.selectWallet,
      selected: ref.read(transactionFilterProvider).walletId,
      options: <SheetOption<String?>>[
        const SheetOption<String?>(value: null, label: AppStrings.all),
        for (final wallet in ref.read(walletMapProvider).values)
          SheetOption<String?>(value: wallet.id, label: wallet.name),
      ],
    );
    if (option != null) {
      ref.read(transactionFilterProvider.notifier).setWallet(option.value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionFilterProvider);
    final notifier = ref.read(transactionFilterProvider.notifier);
    final category = ref.watch(categoryMapProvider)[filter.categoryId];
    final wallet = ref.watch(walletMapProvider)[filter.walletId];
    final canFilterCategory =
        filter.type != TransactionType.saving &&
        filter.type != TransactionType.transfer;

    final chips = <Widget>[
      PillChip(
        label: wallet?.name ?? AppStrings.wallet,
        icon: Icons.account_balance_wallet_outlined,
        isSelected: wallet != null,
        onTap: () => _pickWallet(context, ref),
        onClear: wallet == null ? null : () => notifier.setWallet(null),
      ),
      if (canFilterCategory)
        PillChip(
          label: category?.name ?? AppStrings.category,
          icon: Icons.category_outlined,
          isSelected: category != null,
          onTap: () => _pickCategory(context, ref),
          onClear: category == null ? null : () => notifier.setCategory(null),
        ),
      for (final MapEntry(key: type, value: label) in _types.entries)
        PillChip(
          label: label,
          isSelected: filter.type == type,
          onTap: () => notifier.setType(type),
        ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space20,
        vertical: AppTokens.space12,
      ),
      child: Row(spacing: AppTokens.space8, children: chips),
    );
  }
}

class _DayGroup extends StatelessWidget {
  const _DayGroup(this.day);

  final TransactionDay day;

  @override
  Widget build(BuildContext context) {
    final net = day.netAmount;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.space4,
            AppTokens.space12,
            AppTokens.space4,
            AppTokens.space8,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  formatRelativeDay(day.date, DateTime.now()),
                  style: AppTextStyles.label,
                ),
              ),
              if (net != 0)
                Text(
                  formatMoneyVnd(net, showPositiveSign: true),
                  style: AppTextStyles.label,
                ),
            ],
          ),
        ),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              for (final transaction in day.transactions)
                SwipeableTransaction(transaction: transaction),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dòng giao dịch vuốt trái để xóa (có Hoàn tác), vuốt phải để sửa (TXN-2).
class SwipeableTransaction extends ConsumerWidget {
  const SwipeableTransaction({super.key, required this.transaction});

  final Transaction transaction;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(transactionActionsProvider);
    try {
      await actions.delete(transaction);
      showUndoNotice(
        messenger,
        AppStrings.transactionDeleted,
        onUndo: () => actions.restore(transaction),
      );
    } on InsufficientGoalBalanceException catch (error) {
      showNoticeOn(messenger, AppStrings.goalBalanceTooLow(error.goal.name));
    } catch (_) {
      showNoticeOn(messenger, AppStrings.errorGeneral);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey<String>(transaction.id),
      background: const _SwipeBackground(
        icon: Icons.edit_outlined,
        label: AppStrings.edit,
        color: AppTokens.linkBlue,
        alignment: Alignment.centerLeft,
      ),
      secondaryBackground: const _SwipeBackground(
        icon: Icons.delete_outline_rounded,
        label: AppStrings.delete,
        color: AppTokens.signalOrange,
        alignment: Alignment.centerRight,
      ),
      // Luôn trả về false: danh sách tự cập nhật theo stream Firestore, nếu
      // Dismissible cũng tự gỡ dòng thì Hoàn tác sẽ gặp key đã bị hủy.
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await showAppSheet<void>(
            context,
            TransactionSheet(original: transaction),
          );
        } else {
          await _delete(context, ref);
        }
        return false;
      },
      child: TransactionTile(transaction: transaction),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.label,
    required this.color,
    required this.alignment,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: AppTokens.white),
          const SizedBox(width: AppTokens.space8),
          Text(label, style: const TextStyle(color: AppTokens.white)),
        ],
      ),
    );
  }
}
