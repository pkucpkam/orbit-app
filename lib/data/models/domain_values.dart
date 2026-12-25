/// Các giá trị chuỗi cố định lưu trong Firestore (docs/spec.md mục 6).
library;

abstract final class TransactionType {
  static const String expense = 'expense';
  static const String income = 'income';
  static const String saving = 'saving';
  static const String transfer = 'transfer';
}

abstract final class GoalStatus {
  static const String active = 'active';
  static const String completed = 'completed';
  static const String archived = 'archived';
}

abstract final class WalletType {
  static const String cash = 'cash';
  static const String bank = 'bank';
  static const String ewallet = 'ewallet';

  static const List<String> values = <String>[cash, bank, ewallet];
}

abstract final class RecurringFrequency {
  static const String weekly = 'weekly';
  static const String monthly = 'monthly';
  static const String yearly = 'yearly';

  static const List<String> values = <String>[weekly, monthly, yearly];
}
