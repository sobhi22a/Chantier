// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_duplicate_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashDuplicateItem {

 String get expenseId; String get cashBoxId; String get siteCode; String get number; double get amount; DateTime get date;
/// Create a copy of CashDuplicateItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashDuplicateItemCopyWith<CashDuplicateItem> get copyWith => _$CashDuplicateItemCopyWithImpl<CashDuplicateItem>(this as CashDuplicateItem, _$identity);

  /// Serializes this CashDuplicateItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashDuplicateItem&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,cashBoxId,siteCode,number,amount,date);

@override
String toString() {
  return 'CashDuplicateItem(expenseId: $expenseId, cashBoxId: $cashBoxId, siteCode: $siteCode, number: $number, amount: $amount, date: $date)';
}


}

/// @nodoc
abstract mixin class $CashDuplicateItemCopyWith<$Res>  {
  factory $CashDuplicateItemCopyWith(CashDuplicateItem value, $Res Function(CashDuplicateItem) _then) = _$CashDuplicateItemCopyWithImpl;
@useResult
$Res call({
 String expenseId, String cashBoxId, String siteCode, String number, double amount, DateTime date
});



}
/// @nodoc
class _$CashDuplicateItemCopyWithImpl<$Res>
    implements $CashDuplicateItemCopyWith<$Res> {
  _$CashDuplicateItemCopyWithImpl(this._self, this._then);

  final CashDuplicateItem _self;
  final $Res Function(CashDuplicateItem) _then;

/// Create a copy of CashDuplicateItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expenseId = null,Object? cashBoxId = null,Object? siteCode = null,Object? number = null,Object? amount = null,Object? date = null,}) {
  return _then(_self.copyWith(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashDuplicateItem implements CashDuplicateItem {
  const _CashDuplicateItem({required this.expenseId, required this.cashBoxId, required this.siteCode, required this.number, required this.amount, required this.date});
  factory _CashDuplicateItem.fromJson(Map<String, dynamic> json) => _$CashDuplicateItemFromJson(json);

@override final  String expenseId;
@override final  String cashBoxId;
@override final  String siteCode;
@override final  String number;
@override final  double amount;
@override final  DateTime date;

/// Create a copy of CashDuplicateItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashDuplicateItemCopyWith<_CashDuplicateItem> get copyWith => __$CashDuplicateItemCopyWithImpl<_CashDuplicateItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashDuplicateItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashDuplicateItem&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,cashBoxId,siteCode,number,amount,date);

@override
String toString() {
  return 'CashDuplicateItem(expenseId: $expenseId, cashBoxId: $cashBoxId, siteCode: $siteCode, number: $number, amount: $amount, date: $date)';
}


}

/// @nodoc
abstract mixin class _$CashDuplicateItemCopyWith<$Res> implements $CashDuplicateItemCopyWith<$Res> {
  factory _$CashDuplicateItemCopyWith(_CashDuplicateItem value, $Res Function(_CashDuplicateItem) _then) = __$CashDuplicateItemCopyWithImpl;
@override @useResult
$Res call({
 String expenseId, String cashBoxId, String siteCode, String number, double amount, DateTime date
});



}
/// @nodoc
class __$CashDuplicateItemCopyWithImpl<$Res>
    implements _$CashDuplicateItemCopyWith<$Res> {
  __$CashDuplicateItemCopyWithImpl(this._self, this._then);

  final _CashDuplicateItem _self;
  final $Res Function(_CashDuplicateItem) _then;

/// Create a copy of CashDuplicateItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expenseId = null,Object? cashBoxId = null,Object? siteCode = null,Object? number = null,Object? amount = null,Object? date = null,}) {
  return _then(_CashDuplicateItem(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
