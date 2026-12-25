import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/theme/app_text_styles.dart';
import 'package:quy_dao/core/theme/app_tokens.dart';
import 'package:quy_dao/core/utils/date_labels.dart';
import 'package:quy_dao/core/utils/money_format.dart';

/// Nhãn nhỏ phía trên một trường nhập.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AppTokens.space16,
      bottom: AppTokens.space8,
    ),
    child: Text(text, style: AppTextStyles.label),
  );
}

/// Ô nhập số tiền, tự chèn dấu phân cách hàng nghìn.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<int>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      inputFormatters: <MoneyInputFormatter>[MoneyInputFormatter()],
      style: const TextStyle(
        fontSize: 22.0,
        fontWeight: AppTokens.weightMedium,
        color: AppTokens.inkBlack,
      ),
      decoration: const InputDecoration(
        hintText: '0',
        suffixText: AppStrings.currencySymbol,
      ),
      onChanged: (text) => onChanged?.call(parseMoney(text)),
    );
  }
}

/// Ô bấm để mở một bộ chọn (ngày, giờ, danh sách...).
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.text,
    required this.onTap,
    this.icon = Icons.expand_more_rounded,
    this.leading,
  });

  final String text;
  final VoidCallback onTap;
  final IconData icon;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppTokens.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
          side: const BorderSide(color: AppTokens.dustTaupe),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space12,
              ),
              child: Row(
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(width: AppTokens.space8),
                  ],
                  Expanded(
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.itemTitle,
                    ),
                  ),
                  Icon(icon, size: 20.0, color: AppTokens.slateGray),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô chọn ngày trong khoảng [firstDate] đến [lastDate].
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
  });

  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final initialDate = value.isBefore(firstDate)
        ? firstDate
        : (value.isAfter(lastDate) ? lastDate : value);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => PickerField(
    text: formatRelativeDay(value, DateTime.now()),
    icon: Icons.calendar_today_outlined,
    onTap: () => _pick(context),
  );
}

/// Thanh chọn một trong vài lựa chọn ngang nhau.
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: AppTokens.dustTaupe.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        children: <Widget>[
          for (final MapEntry(key: value, value: label) in options.entries)
            Expanded(
              child: _Segment(
                label: label,
                isSelected: value == selected,
                onTap: () => onChanged(value),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 40.0,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
          decoration: BoxDecoration(
            color: isSelected ? AppTokens.inkBlack : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: AppTokens.weightMedium,
                color: isSelected ? AppTokens.canvasCream : AppTokens.charcoal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hàng vòng tròn cuộn ngang để chọn emoji hoặc màu.
class CirclePicker<T> extends StatelessWidget {
  const CirclePicker({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.itemBuilder,
  });

  static const double _size = 48.0;

  final List<T> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final Widget Function(T value) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: values.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.space8),
        itemBuilder: (context, index) {
          final value = values[index];
          final isSelected = value == selected;
          return Semantics(
            button: true,
            selected: isSelected,
            child: GestureDetector(
              onTap: () => onChanged(value),
              child: Container(
                width: _size,
                height: _size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTokens.white,
                  border: Border.all(
                    color: isSelected
                        ? AppTokens.signalOrange
                        : AppTokens.dustTaupe.withValues(alpha: 0.5),
                    width: isSelected ? 2.5 : 1.0,
                  ),
                ),
                child: itemBuilder(value),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Bộ chọn màu nhận diện trong [AppTokens.categoryColors].
class ColorTokenPicker extends StatelessWidget {
  const ColorTokenPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => CirclePicker<String>(
    values: AppTokens.categoryColors.keys.toList(),
    selected: selected,
    onChanged: onChanged,
    itemBuilder: (token) => Container(
      width: 28.0,
      height: 28.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTokens.categoryColor(token),
      ),
    ),
  );
}

/// Bộ chọn emoji làm icon.
class EmojiPicker extends StatelessWidget {
  const EmojiPicker({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => CirclePicker<String>(
    // Icon đang dùng có thể không nằm trong danh sách gợi ý.
    values: <String>[if (!values.contains(selected)) selected, ...values],
    selected: selected,
    onChanged: onChanged,
    itemBuilder: (emoji) => Text(emoji, style: const TextStyle(fontSize: 22.0)),
  );
}
