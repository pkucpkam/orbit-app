// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurring_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecurringTransaction {

 String get id; String get type;// 'income', 'expense'
 int get amount; String get walletId; String get categoryId; String get note; String get frequency;// 'weekly', 'monthly', 'yearly'
 DateTime get startDate; DateTime get nextDate; bool get active; int? get dueDay;// 1–31: khoản cố định, chờ người dùng tick thay vì tự ghi
 bool get isVariableAmount;// hỏi số tiền thực trả khi tick
 int? get installmentTotal;// tổng phải trả: khoản cố định là trả góp
 int get installmentPaidBefore;
/// Create a copy of RecurringTransaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurringTransactionCopyWith<RecurringTransaction> get copyWith => _$RecurringTransactionCopyWithImpl<RecurringTransaction>(this as RecurringTransaction, _$identity);

  /// Serializes this RecurringTransaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurringTransaction&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.note, note) || other.note == note)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.nextDate, nextDate) || other.nextDate == nextDate)&&(identical(other.active, active) || other.active == active)&&(identical(other.dueDay, dueDay) || other.dueDay == dueDay)&&(identical(other.isVariableAmount, isVariableAmount) || other.isVariableAmount == isVariableAmount)&&(identical(other.installmentTotal, installmentTotal) || other.installmentTotal == installmentTotal)&&(identical(other.installmentPaidBefore, installmentPaidBefore) || other.installmentPaidBefore == installmentPaidBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,amount,walletId,categoryId,note,frequency,startDate,nextDate,active,dueDay,isVariableAmount,installmentTotal,installmentPaidBefore);

@override
String toString() {
  return 'RecurringTransaction(id: $id, type: $type, amount: $amount, walletId: $walletId, categoryId: $categoryId, note: $note, frequency: $frequency, startDate: $startDate, nextDate: $nextDate, active: $active, dueDay: $dueDay, isVariableAmount: $isVariableAmount, installmentTotal: $installmentTotal, installmentPaidBefore: $installmentPaidBefore)';
}


}

/// @nodoc
abstract mixin class $RecurringTransactionCopyWith<$Res>  {
  factory $RecurringTransactionCopyWith(RecurringTransaction value, $Res Function(RecurringTransaction) _then) = _$RecurringTransactionCopyWithImpl;
@useResult
$Res call({
 String id, String type, int amount, String walletId, String categoryId, String note, String frequency, DateTime startDate, DateTime nextDate, bool active, int? dueDay, bool isVariableAmount, int? installmentTotal, int installmentPaidBefore
});




}
/// @nodoc
class _$RecurringTransactionCopyWithImpl<$Res>
    implements $RecurringTransactionCopyWith<$Res> {
  _$RecurringTransactionCopyWithImpl(this._self, this._then);

  final RecurringTransaction _self;
  final $Res Function(RecurringTransaction) _then;

/// Create a copy of RecurringTransaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? walletId = null,Object? categoryId = null,Object? note = null,Object? frequency = null,Object? startDate = null,Object? nextDate = null,Object? active = null,Object? dueDay = freezed,Object? isVariableAmount = null,Object? installmentTotal = freezed,Object? installmentPaidBefore = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,nextDate: null == nextDate ? _self.nextDate : nextDate // ignore: cast_nullable_to_non_nullable
as DateTime,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,dueDay: freezed == dueDay ? _self.dueDay : dueDay // ignore: cast_nullable_to_non_nullable
as int?,isVariableAmount: null == isVariableAmount ? _self.isVariableAmount : isVariableAmount // ignore: cast_nullable_to_non_nullable
as bool,installmentTotal: freezed == installmentTotal ? _self.installmentTotal : installmentTotal // ignore: cast_nullable_to_non_nullable
as int?,installmentPaidBefore: null == installmentPaidBefore ? _self.installmentPaidBefore : installmentPaidBefore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurringTransaction].
extension RecurringTransactionPatterns on RecurringTransaction {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurringTransaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurringTransaction() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurringTransaction value)  $default,){
final _that = this;
switch (_that) {
case _RecurringTransaction():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurringTransaction value)?  $default,){
final _that = this;
switch (_that) {
case _RecurringTransaction() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  int amount,  String walletId,  String categoryId,  String note,  String frequency,  DateTime startDate,  DateTime nextDate,  bool active,  int? dueDay,  bool isVariableAmount,  int? installmentTotal,  int installmentPaidBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurringTransaction() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.walletId,_that.categoryId,_that.note,_that.frequency,_that.startDate,_that.nextDate,_that.active,_that.dueDay,_that.isVariableAmount,_that.installmentTotal,_that.installmentPaidBefore);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  int amount,  String walletId,  String categoryId,  String note,  String frequency,  DateTime startDate,  DateTime nextDate,  bool active,  int? dueDay,  bool isVariableAmount,  int? installmentTotal,  int installmentPaidBefore)  $default,) {final _that = this;
switch (_that) {
case _RecurringTransaction():
return $default(_that.id,_that.type,_that.amount,_that.walletId,_that.categoryId,_that.note,_that.frequency,_that.startDate,_that.nextDate,_that.active,_that.dueDay,_that.isVariableAmount,_that.installmentTotal,_that.installmentPaidBefore);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  int amount,  String walletId,  String categoryId,  String note,  String frequency,  DateTime startDate,  DateTime nextDate,  bool active,  int? dueDay,  bool isVariableAmount,  int? installmentTotal,  int installmentPaidBefore)?  $default,) {final _that = this;
switch (_that) {
case _RecurringTransaction() when $default != null:
return $default(_that.id,_that.type,_that.amount,_that.walletId,_that.categoryId,_that.note,_that.frequency,_that.startDate,_that.nextDate,_that.active,_that.dueDay,_that.isVariableAmount,_that.installmentTotal,_that.installmentPaidBefore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecurringTransaction implements RecurringTransaction {
  const _RecurringTransaction({required this.id, required this.type, required this.amount, required this.walletId, required this.categoryId, this.note = '', required this.frequency, required this.startDate, required this.nextDate, this.active = true, this.dueDay, this.isVariableAmount = false, this.installmentTotal, this.installmentPaidBefore = 0});
  factory _RecurringTransaction.fromJson(Map<String, dynamic> json) => _$RecurringTransactionFromJson(json);

@override final  String id;
@override final  String type;
// 'income', 'expense'
@override final  int amount;
@override final  String walletId;
@override final  String categoryId;
@override@JsonKey() final  String note;
@override final  String frequency;
// 'weekly', 'monthly', 'yearly'
@override final  DateTime startDate;
@override final  DateTime nextDate;
@override@JsonKey() final  bool active;
@override final  int? dueDay;
// 1–31: khoản cố định, chờ người dùng tick thay vì tự ghi
@override@JsonKey() final  bool isVariableAmount;
// hỏi số tiền thực trả khi tick
@override final  int? installmentTotal;
// tổng phải trả: khoản cố định là trả góp
@override@JsonKey() final  int installmentPaidBefore;

/// Create a copy of RecurringTransaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurringTransactionCopyWith<_RecurringTransaction> get copyWith => __$RecurringTransactionCopyWithImpl<_RecurringTransaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecurringTransactionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurringTransaction&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.note, note) || other.note == note)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.nextDate, nextDate) || other.nextDate == nextDate)&&(identical(other.active, active) || other.active == active)&&(identical(other.dueDay, dueDay) || other.dueDay == dueDay)&&(identical(other.isVariableAmount, isVariableAmount) || other.isVariableAmount == isVariableAmount)&&(identical(other.installmentTotal, installmentTotal) || other.installmentTotal == installmentTotal)&&(identical(other.installmentPaidBefore, installmentPaidBefore) || other.installmentPaidBefore == installmentPaidBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,amount,walletId,categoryId,note,frequency,startDate,nextDate,active,dueDay,isVariableAmount,installmentTotal,installmentPaidBefore);

@override
String toString() {
  return 'RecurringTransaction(id: $id, type: $type, amount: $amount, walletId: $walletId, categoryId: $categoryId, note: $note, frequency: $frequency, startDate: $startDate, nextDate: $nextDate, active: $active, dueDay: $dueDay, isVariableAmount: $isVariableAmount, installmentTotal: $installmentTotal, installmentPaidBefore: $installmentPaidBefore)';
}


}

/// @nodoc
abstract mixin class _$RecurringTransactionCopyWith<$Res> implements $RecurringTransactionCopyWith<$Res> {
  factory _$RecurringTransactionCopyWith(_RecurringTransaction value, $Res Function(_RecurringTransaction) _then) = __$RecurringTransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, int amount, String walletId, String categoryId, String note, String frequency, DateTime startDate, DateTime nextDate, bool active, int? dueDay, bool isVariableAmount, int? installmentTotal, int installmentPaidBefore
});




}
/// @nodoc
class __$RecurringTransactionCopyWithImpl<$Res>
    implements _$RecurringTransactionCopyWith<$Res> {
  __$RecurringTransactionCopyWithImpl(this._self, this._then);

  final _RecurringTransaction _self;
  final $Res Function(_RecurringTransaction) _then;

/// Create a copy of RecurringTransaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? amount = null,Object? walletId = null,Object? categoryId = null,Object? note = null,Object? frequency = null,Object? startDate = null,Object? nextDate = null,Object? active = null,Object? dueDay = freezed,Object? isVariableAmount = null,Object? installmentTotal = freezed,Object? installmentPaidBefore = null,}) {
  return _then(_RecurringTransaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,nextDate: null == nextDate ? _self.nextDate : nextDate // ignore: cast_nullable_to_non_nullable
as DateTime,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,dueDay: freezed == dueDay ? _self.dueDay : dueDay // ignore: cast_nullable_to_non_nullable
as int?,isVariableAmount: null == isVariableAmount ? _self.isVariableAmount : isVariableAmount // ignore: cast_nullable_to_non_nullable
as bool,installmentTotal: freezed == installmentTotal ? _self.installmentTotal : installmentTotal // ignore: cast_nullable_to_non_nullable
as int?,installmentPaidBefore: null == installmentPaidBefore ? _self.installmentPaidBefore : installmentPaidBefore // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
