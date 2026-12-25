import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/domain_values.dart';
import 'package:quy_dao/data/models/transaction.dart';

/// Điều kiện lọc danh sách giao dịch (TXN-4); điều kiện `null` nghĩa là bỏ qua.
class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.categoryId,
    this.walletId,
    this.query = '',
  });

  final String? type;
  final String? categoryId;
  final String? walletId;
  final String query;

  bool get isEmpty =>
      type == null &&
      categoryId == null &&
      walletId == null &&
      query.trim().isEmpty;

  /// [categoryNames] cho phép tìm theo cả tên danh mục, không chỉ ghi chú.
  bool matches(
    Transaction tx, {
    Map<String, String> categoryNames = const <String, String>{},
  }) {
    if (type != null && tx.type != type) return false;
    if (categoryId != null && tx.categoryId != categoryId) return false;
    if (walletId != null &&
        tx.walletId != walletId &&
        tx.toWalletId != walletId) {
      return false;
    }
    final needle = normalizeForSearch(query);
    if (needle.isEmpty) return true;
    return normalizeForSearch(tx.note).contains(needle) ||
        normalizeForSearch(categoryNames[tx.categoryId] ?? '').contains(needle);
  }
}

/// Các giao dịch trong cùng một ngày kèm tổng thu trừ chi của ngày đó.
class TransactionDay {
  TransactionDay(this.date);

  final DateTime date;
  final List<Transaction> transactions = <Transaction>[];

  int get netAmount => transactions.fold(
    0,
    (total, tx) => switch (tx.type) {
      TransactionType.income => total + tx.amount,
      TransactionType.expense => total - tx.amount,
      _ => total,
    },
  );
}

/// Nhóm [transactions] (đã sắp xếp mới nhất trước) theo ngày.
List<TransactionDay> groupByDay(Iterable<Transaction> transactions) {
  final days = <String, TransactionDay>{};
  for (final tx in transactions) {
    days
        .putIfAbsent(dayKeyFor(tx.date), () => TransactionDay(tx.date))
        .transactions
        .add(tx);
  }
  return days.values.toList();
}

const Map<String, String> _accentGroups = <String, String>{
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final Map<String, String> _baseLetters = <String, String>{
  for (final MapEntry(key: base, value: accented) in _accentGroups.entries)
    for (final letter in accented.split('')) letter: base,
};

/// Bỏ dấu tiếng Việt và viết thường để "an uong" tìm ra "Ăn uống".
String normalizeForSearch(String text) => text
    .trim()
    .toLowerCase()
    .split('')
    .map((letter) => _baseLetters[letter] ?? letter)
    .join();
