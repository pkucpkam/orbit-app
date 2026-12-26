import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/offline_banner.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/offline_write.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_reminder_sync.dart';
import 'package:quy_dao/features/recurring/application/recurring_poster.dart';
import 'package:quy_dao/features/settings/application/reminder_sync.dart';
import 'package:quy_dao/features/transactions/presentation/transaction_sheet.dart';

/// Khung bốn tab với nút ghi nhanh ở giữa. Cũng là nơi chạy các việc nền chỉ
/// cần khi đã đăng nhập: lịch nhắc và giao dịch định kỳ.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<Object> _writeFailures;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(todayProvider.notifier).refresh(),
    );
    _writeFailures = ref.read(lateWriteFailuresProvider).listen((_) {
      if (mounted) showImportantNotice(context, AppStrings.changeRejected);
    });
  }

  @override
  void dispose() {
    unawaited(_writeFailures.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  void _openTab(int index) => widget.navigationShell.goBranch(
    index,
    initialLocation: index == widget.navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(reminderSyncProvider, (_, _) {})
      ..listen(fixedExpenseReminderSyncProvider, (_, _) {})
      ..listen(recurringPostingProvider, (_, next) {
        final posted = next.value ?? 0;
        if (!next.isLoading && posted > 0) {
          showNotice(context, AppStrings.recurringPosted(posted));
        }
      });

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const OfflineBanner(),
            Expanded(child: widget.navigationShell),
          ],
        ),
      ),
      bottomNavigationBar: _OrbitNavigationBar(
        currentIndex: widget.navigationShell.currentIndex,
        onSelected: _openTab,
        onAdd: () => showAppSheet<void>(context, const TransactionSheet()),
      ),
    );
  }
}

typedef _TabItem = ({IconData icon, IconData selectedIcon, String label});

const List<_TabItem> _tabs = <_TabItem>[
  (
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    label: AppStrings.tabOverview,
  ),
  (
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    label: AppStrings.tabTransactions,
  ),
  (
    icon: Icons.fact_check_outlined,
    selectedIcon: Icons.fact_check_rounded,
    label: AppStrings.tabFixedExpenses,
  ),
  (
    icon: Icons.savings_outlined,
    selectedIcon: Icons.savings_rounded,
    label: AppStrings.tabSavings,
  ),
];

class _OrbitNavigationBar extends StatelessWidget {
  const _OrbitNavigationBar({
    required this.currentIndex,
    required this.onSelected,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      for (final (index, tab) in _tabs.indexed)
        Expanded(
          child: _TabButton(
            tab: tab,
            isSelected: index == currentIndex,
            onTap: () => onSelected(index),
          ),
        ),
    ]..insert(_tabs.length ~/ 2, _AddButton(onPressed: onAdd));

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTokens.white,
        boxShadow: AppTokens.shadowLevel1,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          child: SizedBox(height: 72.0, child: Row(children: items)),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final _TabItem tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 40.0,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              isSelected ? tab.selectedIcon : tab.icon,
              color: isSelected ? AppTokens.signalOrange : AppTokens.slateGray,
            ),
            const SizedBox(height: AppTokens.space4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                tab.label,
                maxLines: 1,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected
                      ? AppTokens.weightBold
                      : AppTokens.weightRegular,
                  color: isSelected ? AppTokens.inkBlack : AppTokens.slateGray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
      child: IconButton.filled(
        onPressed: onPressed,
        tooltip: AppStrings.addTransaction,
        iconSize: 28.0,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(56.0),
          backgroundColor: AppTokens.signalOrange,
          foregroundColor: AppTokens.white,
        ),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }
}
