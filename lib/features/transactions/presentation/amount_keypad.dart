import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/money_format.dart';

const String _tripleZero = '000';

/// Bàn phím số có nút 000 để nhập tiền VND nhanh.
class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.amount,
    required this.onChanged,
  });

  static const double _keyHeight = 46.0;

  static const List<List<String>> _digitRows = <List<String>>[
    <String>['1', '2', '3'],
    <String>['4', '5', '6'],
    <String>['7', '8', '9'],
  ];

  final int amount;
  final ValueChanged<int> onChanged;

  void _append(String digits) {
    final next = '$amount$digits';
    if (int.parse(next) == amount || next.length > maxMoneyDigits) return;
    HapticFeedback.selectionClick();
    onChanged(int.parse(next));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final row in _digitRows)
          Row(children: <Widget>[for (final digit in row) _digitKey(digit)]),
        Row(
          children: <Widget>[
            _digitKey(_tripleZero),
            _digitKey('0'),
            _key(
              semanticLabel: AppStrings.deleteDigit,
              onTap: () => onChanged(amount ~/ 10),
              onLongPress: () => onChanged(0),
              child: const Icon(Icons.backspace_outlined, size: 22.0),
            ),
          ],
        ),
      ],
    );
  }

  Widget _digitKey(String digits) => _key(
    onTap: () => _append(digits),
    child: Text(
      digits,
      textScaler: TextScaler.noScaling,
      style: const TextStyle(
        fontSize: 21.0,
        fontWeight: AppTokens.weightMedium,
        color: AppTokens.inkBlack,
      ),
    ),
  );

  Widget _key({
    required Widget child,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    String? semanticLabel,
  }) => Expanded(
    child: Semantics(
      button: true,
      label: semanticLabel,
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Material(
          color: AppTokens.white,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: SizedBox(
              height: _keyHeight,
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  );
}
