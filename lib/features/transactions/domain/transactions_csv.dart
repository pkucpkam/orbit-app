import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/utils/month_key.dart';
import 'package:quy_dao/data/models/transaction.dart';

/// BOM giúp Excel nhận đúng UTF-8 và hiển thị được dấu tiếng Việt.
const String _utf8Bom = '\uFEFF';

/// Ký tự đầu khiến Excel/Sheets hiểu nội dung ô là công thức.
const String _formulaPrefixes = '=+-@';

/// Chuyển [transactions] thành nội dung file CSV (DATA-1).
String buildTransactionsCsv(
  Iterable<Transaction> transactions, {
  required Map<String, String> categoryNames,
  required Map<String, String> walletNames,
  required Map<String, String> goalNames,
}) {
  final rows = <List<String>>[
    AppStrings.csvHeaders,
    for (final tx in transactions)
      <String>[
        dayKeyFor(tx.date),
        AppStrings.transactionTypeLabel(tx.type, isWithdrawal: tx.isWithdrawal),
        '${tx.amount}',
        _text(categoryNames[tx.categoryId]),
        _text(walletNames[tx.walletId]),
        _text(walletNames[tx.toWalletId]),
        _text(goalNames[tx.goalId]),
        _text(tx.note),
      ],
  ];
  return _utf8Bom + rows.map((row) => row.map(_escape).join(',')).join('\r\n');
}

String _text(String? value) {
  if (value == null || value.isEmpty) return '';
  return _formulaPrefixes.contains(value[0]) ? "'$value" : value;
}

String _escape(String cell) => cell.contains(RegExp('[",\r\n]'))
    ? '"${cell.replaceAll('"', '""')}"'
    : cell;
