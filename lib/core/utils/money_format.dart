import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final NumberFormat _currencyFormat = NumberFormat.currency(
  locale: 'vi_VN',
  symbol: '₫',
  decimalDigits: 0,
);
final NumberFormat _groupedFormat = NumberFormat('#,###', 'vi_VN');

/// Giới hạn nhập liệu: 12 chữ số (dưới 1.000 tỷ đồng).
const int maxMoneyDigits = 12;

/// Định dạng số nguyên VND, ví dụ 1500000 -> "1.500.000 ₫".
String formatMoneyVnd(int amount, {bool showPositiveSign = false}) {
  final absolute = _currencyFormat.format(amount.abs()).trim();
  if (amount < 0) return '-$absolute';
  return showPositiveSign && amount > 0 ? '+$absolute' : absolute;
}

/// Dạng rút gọn cho trục biểu đồ và nhãn hẹp: "850k", "1,5tr", "2 tỷ".
String formatMoneyCompact(int amount) {
  final sign = amount < 0 ? '-' : '';
  final absolute = amount.abs();
  if (absolute >= 1000000000) return '$sign${_scaled(absolute, 1000000000)} tỷ';
  if (absolute >= 1000000) return '$sign${_scaled(absolute, 1000000)}tr';
  if (absolute >= 1000) return '$sign${absolute ~/ 1000}k';
  return '$sign$absolute';
}

/// Số có dấu phân cách hàng nghìn, không kèm ký hiệu tiền tệ.
String formatGrouped(int amount) => _groupedFormat.format(amount);

/// Đọc số tiền từ chuỗi người dùng nhập; chuỗi không có chữ số trả về 0.
int parseMoney(String text) =>
    int.tryParse(text.replaceAll(RegExp('[^0-9]'), '')) ?? 0;

/// Phần trăm nguyên của [part] trên [whole]; [whole] <= 0 trả về 0.
int percentOf(int part, int whole) => whole <= 0 ? 0 : part * 100 ~/ whole;

String _scaled(int value, int unit) {
  final tenths = value * 10 ~/ unit;
  final fraction = tenths % 10;
  return fraction == 0 ? '${tenths ~/ 10}' : '${tenths ~/ 10},$fraction';
}

/// Tự thêm dấu phân cách hàng nghìn trong lúc người dùng gõ số tiền.
class MoneyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > maxMoneyDigits) return oldValue;
    final text = formatGrouped(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
