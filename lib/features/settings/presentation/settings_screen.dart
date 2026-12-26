import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/core/services/biometric_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/widgets/app_sheet.dart';
import 'package:quy_dao/core/widgets/feedback.dart';
import 'package:quy_dao/core/widgets/surface_card.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/auth_repository.dart';
import 'package:quy_dao/data/repositories/month_summary_repository.dart';
import 'package:quy_dao/data/repositories/user_repository.dart';
import 'package:quy_dao/features/auth/application/app_lock.dart';
import 'package:quy_dao/features/auth/presentation/auth_sheet.dart';
import 'package:quy_dao/features/recurring/application/fixed_expense_reminder_sync.dart';
import 'package:quy_dao/features/settings/application/reminder_sync.dart';
import 'package:quy_dao/features/settings/application/transactions_exporter.dart';
import 'package:quy_dao/features/settings/presentation/delete_account_sheet.dart';
import 'package:quy_dao/features/settings/presentation/display_name_sheet.dart';
import 'package:quy_dao/features/settings/presentation/month_start_day_picker.dart';

/// Hồ sơ, dữ liệu, nhắc nhở, bảo mật và tài khoản.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isBusy = false;

  /// Chạy [action] với uid hiện tại, khóa màn hình và báo lỗi nếu có.
  Future<void> _run(
    Future<String?> Function(String uid) action, {
    String errorMessage = AppStrings.errorGeneral,
  }) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || _isBusy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    try {
      final message = await action(uid);
      if (message != null) showNoticeOn(messenger, message);
    } catch (_) {
      showNoticeOn(messenger, errorMessage);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _changeMonthStartDay(int current) async {
    final day = await pickMonthStartDay(context, current);
    if (day == null || day == current || !mounted) return;
    final isConfirmed = await showConfirmDialog(
      context,
      title: AppStrings.monthStartDay,
      message: AppStrings.changeStartDayMessage,
      confirmLabel: AppStrings.confirm,
    );
    if (isConfirmed) await _rebuild(day);
  }

  Future<void> _rebuild(int monthStartDay) => _run((uid) async {
    await ref
        .read(monthSummaryRepositoryProvider)
        .rebuild(uid, monthStartDay: monthStartDay);
    return AppStrings.recalculated;
  }, errorMessage: AppStrings.needsNetwork);

  Future<void> _setReminder(String reminderTime) => _run((uid) async {
    await ref
        .read(userRepositoryProvider)
        .updateReminderTime(uid, reminderTime);
    return null;
  });

  Future<void> _pickReminderTime(String current) async {
    final (hour, minute) = parseReminderTime(current);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (time != null) {
      await _setReminder(formatReminderTime(time.hour, time.minute));
    }
  }

  Future<void> _toggleAppLock(bool isEnabled) => _run((_) async {
    if (!await ref.read(biometricServiceProvider).isAvailable()) {
      return AppStrings.appLockUnavailable;
    }
    final isChanged = await ref
        .read(appLockProvider.notifier)
        .setEnabled(isEnabled);
    return isChanged ? null : AppStrings.appLockFailed;
  });

  Future<void> _exportCsv() async {
    final today = ref.read(todayProvider);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: DateTimeRange(
        start: DateTime(today.year, today.month),
        end: today,
      ),
    );
    if (range == null) return;
    await _run((uid) async {
      final count = await ref
          .read(transactionsExporterProvider)
          .export(uid, from: range.start, to: range.end);
      return count == 0 ? AppStrings.nothingToExport : null;
    });
  }

  Future<void> _signOut({required bool isGuest}) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: AppStrings.signOut,
      message: isGuest
          ? AppStrings.guestSignOutMessage
          : AppStrings.signOutMessage,
      confirmLabel: AppStrings.signOut,
    );
    if (!isConfirmed) return;
    await _run((_) async {
      await ref.read(authRepositoryProvider).signOut();
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final profile = ref.watch(userProfileStreamProvider).value;
    final isGuest = user?.isAnonymous ?? false;
    final monthStartDay = profile?.monthStartDay ?? 1;
    final reminderTime =
        profile?.reminderTime ?? UserProfile.defaultReminderTime;
    final hasReminder = profile?.isReminderEnabled ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        bottom: _isBusy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2.0),
                child: LinearProgressIndicator(
                  minHeight: 2.0,
                  color: AppTokens.signalOrange,
                ),
              )
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space20,
          AppTokens.space8,
          AppTokens.space20,
          AppTokens.space32,
        ),
        children: <Widget>[
          _SettingsGroup(
            children: <Widget>[
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                title: profile?.displayName ?? AppStrings.profile,
                subtitle: isGuest ? AppStrings.guestAccount : user?.email,
                onTap: () => showAppSheet<void>(
                  context,
                  DisplayNameSheet(currentName: profile?.displayName ?? ''),
                ),
              ),
              if (isGuest)
                _SettingsTile(
                  icon: Icons.cloud_done_outlined,
                  title: AppStrings.linkGuestTitle,
                  subtitle: AppStrings.linkGuestSubtitle,
                  onTap: () => showAppSheet<void>(
                    context,
                    const AuthSheet(isLinkingGuest: true),
                  ),
                ),
            ],
          ),
          const SectionHeader(title: AppStrings.manage),
          _SettingsGroup(
            children: <Widget>[
              _SettingsTile(
                icon: Icons.account_balance_wallet_outlined,
                title: AppStrings.wallets,
                onTap: () => context.push(AppRoutes.wallets),
              ),
              _SettingsTile(
                icon: Icons.category_outlined,
                title: AppStrings.categories,
                onTap: () => context.push(AppRoutes.categories),
              ),
              _SettingsTile(
                icon: Icons.credit_score_rounded,
                title: AppStrings.installments,
                onTap: () => context.push(AppRoutes.installments),
              ),
              _SettingsTile(
                icon: Icons.event_repeat_rounded,
                title: AppStrings.recurring,
                onTap: () => context.push(AppRoutes.recurring),
              ),
              _SettingsTile(
                icon: Icons.calendar_month_outlined,
                title: AppStrings.monthStartDay,
                subtitle: AppStrings.dayOfMonth(monthStartDay),
                onTap: () => _changeMonthStartDay(monthStartDay),
              ),
            ],
          ),
          const SectionHeader(title: AppStrings.remindersAndSecurity),
          _SettingsGroup(
            children: <Widget>[
              _SettingsSwitch(
                icon: Icons.notifications_none_rounded,
                title: AppStrings.dailyReminder,
                value: hasReminder,
                onChanged: (isEnabled) => _setReminder(
                  isEnabled
                      ? UserProfile.defaultReminderTime
                      : UserProfile.reminderOff,
                ),
              ),
              if (hasReminder)
                _SettingsTile(
                  icon: Icons.schedule_rounded,
                  title: AppStrings.reminderTime,
                  subtitle: reminderTime,
                  onTap: () => _pickReminderTime(reminderTime),
                ),
              _SettingsSwitch(
                icon: Icons.event_available_outlined,
                title: AppStrings.fixedReminder,
                subtitle: AppStrings.fixedReminderHint,
                value: ref.watch(fixedExpenseReminderProvider),
                onChanged: ref
                    .read(fixedExpenseReminderProvider.notifier)
                    .setEnabled,
              ),
              _SettingsSwitch(
                icon: Icons.fingerprint_rounded,
                title: AppStrings.appLock,
                subtitle: AppStrings.appLockHint,
                value: ref.watch(appLockProvider),
                onChanged: _toggleAppLock,
              ),
            ],
          ),
          const SectionHeader(title: AppStrings.data),
          _SettingsGroup(
            children: <Widget>[
              _SettingsTile(
                icon: Icons.file_download_outlined,
                title: AppStrings.exportCsv,
                subtitle: AppStrings.exportCsvHint,
                onTap: _exportCsv,
              ),
              _SettingsTile(
                icon: Icons.calculate_outlined,
                title: AppStrings.recalculate,
                subtitle: AppStrings.recalculateHint,
                onTap: () => unawaited(_rebuild(monthStartDay)),
              ),
              _SettingsTile(
                icon: Icons.menu_book_outlined,
                title: AppStrings.userGuide,
                onTap: () => context.push(AppRoutes.guide),
              ),
            ],
          ),
          const SectionHeader(title: AppStrings.account),
          _SettingsGroup(
            children: <Widget>[
              _SettingsTile(
                icon: Icons.logout_rounded,
                title: AppStrings.signOut,
                onTap: () => _signOut(isGuest: isGuest),
              ),
              _SettingsTile(
                icon: Icons.delete_outline_rounded,
                title: AppStrings.deleteAccount,
                onTap: () =>
                    showAppSheet<void>(context, const DeleteAccountSheet()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: EdgeInsets.zero,
    child: Column(children: children),
  );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: AppTokens.inkBlack),
    title: Text(title, style: AppTextStyles.itemTitle),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: AppTextStyles.caption),
    trailing: const Icon(
      Icons.chevron_right_rounded,
      color: AppTokens.slateGray,
    ),
  );
}

class _SettingsSwitch extends StatelessWidget {
  const _SettingsSwitch({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    secondary: Icon(icon, color: AppTokens.inkBlack),
    title: Text(title, style: AppTextStyles.itemTitle),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: AppTextStyles.caption),
  );
}
