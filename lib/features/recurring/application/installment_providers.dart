import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/data/models/category.dart';
import 'package:quy_dao/data/models/recurring_transaction.dart';
import 'package:quy_dao/data/models/transaction.dart';
import 'package:quy_dao/data/providers/app_state_providers.dart';
import 'package:quy_dao/data/repositories/app_providers.dart';
import 'package:quy_dao/data/repositories/recurring_repository.dart';
import 'package:quy_dao/data/repositories/transaction_repository.dart';
import 'package:quy_dao/features/recurring/domain/installment.dart';

/// Tên hiển thị của khoản cố định hoặc trả góp: tên đã đặt, không có thì lấy tên
/// danh mục.
String recurringName(
  RecurringTransaction recurring,
  Map<String, Category> categories,
) => recurring.note.isNotEmpty
    ? recurring.note
    : categories[recurring.categoryId]?.name ?? AppStrings.uncategorized;

/// Mọi lần trả của một khoản trả góp, mới nhất trước.
final installmentPaymentsProvider = StreamProvider.autoDispose
    .family<List<Transaction>, String>((ref, recurringId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <Transaction>[]);
      return ref
          .watch(transactionRepositoryProvider)
          .watchByRecurring(uid, recurringId);
    }, name: 'installmentPaymentsProvider');

/// Tiến độ các khoản trả góp, khoản đang trả đứng trước.
///
/// Khoản chưa tải xong lịch sử trả thì tạm vắng mặt, tránh nháy 0% hoặc nhắc
/// nhầm một khoản đã trả xong.
final installmentsProvider = Provider.autoDispose<List<InstallmentProgress>>((
  ref,
) {
  final recurring =
      ref.watch(recurringStreamProvider).value ??
      const <RecurringTransaction>[];
  final currentMonthKey = ref.watch(currentMonthKeyProvider);
  final monthStartDay = ref.watch(monthStartDayProvider);
  final installments = <InstallmentProgress>[
    for (final plan in recurring.where(isInstallment))
      if (ref.watch(installmentPaymentsProvider(plan.id)).value
          case final payments?)
        InstallmentProgress.of(
          plan,
          payments: payments,
          currentMonthKey: currentMonthKey,
          monthStartDay: monthStartDay,
        ),
  ];
  return <InstallmentProgress>[
    ...installments.where((item) => !item.isPaidOff),
    ...installments.where((item) => item.isPaidOff),
  ];
}, name: 'installmentsProvider');
