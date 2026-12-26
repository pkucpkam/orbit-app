// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecurringTransaction _$RecurringTransactionFromJson(
  Map<String, dynamic> json,
) => _RecurringTransaction(
  id: json['id'] as String,
  type: json['type'] as String,
  amount: (json['amount'] as num).toInt(),
  walletId: json['walletId'] as String,
  categoryId: json['categoryId'] as String,
  note: json['note'] as String? ?? '',
  frequency: json['frequency'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  nextDate: DateTime.parse(json['nextDate'] as String),
  active: json['active'] as bool? ?? true,
  dueDay: (json['dueDay'] as num?)?.toInt(),
  isVariableAmount: json['isVariableAmount'] as bool? ?? false,
  installmentTotal: (json['installmentTotal'] as num?)?.toInt(),
  installmentPaidBefore: (json['installmentPaidBefore'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$RecurringTransactionToJson(
  _RecurringTransaction instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'amount': instance.amount,
  'walletId': instance.walletId,
  'categoryId': instance.categoryId,
  'note': instance.note,
  'frequency': instance.frequency,
  'startDate': instance.startDate.toIso8601String(),
  'nextDate': instance.nextDate.toIso8601String(),
  'active': instance.active,
  'dueDay': instance.dueDay,
  'isVariableAmount': instance.isVariableAmount,
  'installmentTotal': instance.installmentTotal,
  'installmentPaidBefore': instance.installmentPaidBefore,
};
