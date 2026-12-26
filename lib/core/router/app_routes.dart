/// Đường dẫn của mọi màn hình, dùng thay cho chuỗi viết tay.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String setup = '/setup';

  static const String overview = '/overview';
  static const String transactions = '/transactions';
  static const String fixedExpenses = '/fixed-expenses';
  static const String savings = '/savings';

  static const String reports = '/reports';
  static const String guide = '/guide';
  static const String settings = '/settings';
  static const String wallets = '/settings/wallets';
  static const String categories = '/settings/categories';
  static const String recurring = '/settings/recurring';

  static const String installments = '/installments';
  static const String installmentDetailPattern = '/installments/:recurringId';

  static String installmentDetail(String recurringId) =>
      '/installments/$recurringId';

  static const String goalDetailPattern = '/goals/:goalId';

  static String goalDetail(String goalId) => '/goals/$goalId';
}
