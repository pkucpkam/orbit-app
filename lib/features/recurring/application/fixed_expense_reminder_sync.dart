import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/services/app_preferences.dart';
import 'package:quy_dao/core/services/notification_service.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense.dart';
import 'package:quy_dao/features/recurring/domain/fixed_expense_reminder.dart';

/// Bật hoặc tắt nhắc hạn khoản cố định, lưu riêng trên từng thiết bị.
class FixedExpenseReminderNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).isFixedReminderEnabled;

  Future<void> setEnabled(bool isEnabled) async {
    await ref.read(appPreferencesProvider).setFixedReminderEnabled(isEnabled);
    state = isEnabled;
  }
}

final fixedExpenseReminderProvider =
    NotifierProvider<FixedExpenseReminderNotifier, bool>(
      FixedExpenseReminderNotifier.new,
      name: 'fixedExpenseReminderProvider',
    );

/// Đặt lại lịch nhắc mỗi khi danh sách khoản cố định hoặc trạng thái đã chi
/// thay đổi, nên tick xong là không còn bị nhắc.
final fixedExpenseReminderSyncProvider = FutureProvider<void>((ref) async {
  final notifications = ref.watch(notificationServiceProvider);
  if (!ref.watch(fixedExpenseReminderProvider)) {
    return notifications.replaceReminders(
      ReminderKind.fixedExpense,
      const <LocalReminder>[],
    );
  }

  final monthKey = ref.watch(currentMonthKeyProvider);
  final monthStartDay = ref.watch(monthStartDayProvider);
  final recurring = ref.watch(recurringStreamProvider).value;
  final transactions = ref.watch(transactionsStreamProvider(monthKey)).value;
  final categories = ref.watch(categoryMapProvider);
  ref.watch(todayProvider);
  // Chưa tải xong mà đặt lịch thì khoản đã chi vẫn bị nhắc.
  if (recurring == null || transactions == null) return;

  List<FixedExpenseItem> itemsOf(String key, List<Transaction> payments) =>
      fixedExpenseItems(
        recurring: recurring,
        monthTransactions: payments,
        monthKey: key,
        monthStartDay: monthStartDay,
      );
  String nameOf(RecurringTransaction expense) => expense.note.isNotEmpty
      ? expense.note
      : categories[expense.categoryId]?.name ?? AppStrings.uncategorized;

  // Kèm tháng sau để vẫn được nhắc dù cả tuần không mở app.
  final reminders = fixedExpenseReminders(<FixedExpenseItem>[
    ...itemsOf(monthKey, transactions),
    ...itemsOf(shiftMonthKey(monthKey, 1), const <Transaction>[]),
  ], DateTime.now());
  await notifications.replaceReminders(ReminderKind.fixedExpense, [
    for (final reminder in reminders)
      (
        time: reminder.time,
        title: AppStrings.fixedReminderTitle,
        body: AppStrings.fixedReminderBody(
          reminder.items.map((item) => nameOf(item.expense)).join(', '),
          isDueToday: reminder.isDueToday,
        ),
      ),
  ]);
}, name: 'fixedExpenseReminderSyncProvider');
