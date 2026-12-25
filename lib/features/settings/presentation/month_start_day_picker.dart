import 'package:flutter/material.dart';
import 'package:quy_dao/core/strings/app_strings.dart';
import 'package:quy_dao/core/widgets/form_fields.dart';
import 'package:quy_dao/core/widgets/option_sheet.dart';

const int _maxStartDay = 28;

Future<int?> pickMonthStartDay(BuildContext context, int selected) async {
  final option = await showOptionSheet<int>(
    context,
    title: AppStrings.monthStartDay,
    selected: selected,
    options: <SheetOption<int>>[
      for (var day = 1; day <= _maxStartDay; day++)
        SheetOption<int>(value: day, label: AppStrings.dayOfMonth(day)),
    ],
  );
  return option?.value;
}

class MonthStartDayField extends StatelessWidget {
  const MonthStartDayField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => PickerField(
    text: AppStrings.dayOfMonth(value),
    onTap: () async {
      final day = await pickMonthStartDay(context, value);
      if (day != null) onChanged(day);
    },
  );
}
