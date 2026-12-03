// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_moved_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashMovedRef {

 String get expenseId; String get cashBoxId; String get siteCode; String get number;
/// Create a copy of CashMovedRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashMovedRefCopyWith<CashMovedRef> get copyWith => _$CashMovedRefCopyWithImpl<CashMovedRef>(this as CashMovedRef, _$identity);

  /// Serializes this CashMovedRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashMovedRef&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.number, number) || other.number == number));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,cashBoxId,siteCode,number);

@override
String toString() {
  return 'CashMovedRef(expenseId: $expenseId, cashBoxId: $cashBoxId, siteCode: $siteCode, number: $number)';
}


}

/// @nodoc
abstract mixin class $CashMovedRefCopyWith<$Res>  {
  factory $CashMovedRefCopyWith(CashMovedRef value, $Res Function(CashMovedRef) _then) = _$CashMovedRefCopyWithImpl;
@useResult
$Res call({
 String expenseId, String cashBoxId, String siteCode, String number
});



}
/// @nodoc
class _$CashMovedRefCopyWithImpl<$Res>
    implements $CashMovedRefCopyWith<$Res> {
  _$CashMovedRefCopyWithImpl(this._self, this._then);

  final CashMovedRef _self;
  final $Res Function(CashMovedRef) _then;

/// Create a copy of CashMovedRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expenseId = null,Object? cashBoxId = null,Object? siteCode = null,Object? number = null,}) {
  return _then(_self.copyWith(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashMovedRef implements CashMovedRef {
  const _CashMovedRef({required this.expenseId, required this.cashBoxId, required this.siteCode, required this.number});
  factory _CashMovedRef.fromJson(Map<String, dynamic> json) => _$CashMovedRefFromJson(json);

@override final  String expenseId;
@override final  String cashBoxId;
@override final  String siteCode;
@override final  String number;

/// Create a copy of CashMovedRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashMovedRefCopyWith<_CashMovedRef> get copyWith => __$CashMovedRefCopyWithImpl<_CashMovedRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashMovedRefToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashMovedRef&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.number, number) || other.number == number));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,cashBoxId,siteCode,number);

@override
String toString() {
  return 'CashMovedRef(expenseId: $expenseId, cashBoxId: $cashBoxId, siteCode: $siteCode, number: $number)';
}


}

/// @nodoc
abstract mixin class _$CashMovedRefCopyWith<$Res> implements $CashMovedRefCopyWith<$Res> {
  factory _$CashMovedRefCopyWith(_CashMovedRef value, $Res Function(_CashMovedRef) _then) = __$CashMovedRefCopyWithImpl;
@override @useResult
$Res call({
 String expenseId, String cashBoxId, String siteCode, String number
});



}
/// @nodoc
class __$CashMovedRefCopyWithImpl<$Res>
    implements _$CashMovedRefCopyWith<$Res> {
  __$CashMovedRefCopyWithImpl(this._self, this._then);

  final _CashMovedRef _self;
  final $Res Function(_CashMovedRef) _then;

/// Create a copy of CashMovedRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expenseId = null,Object? cashBoxId = null,Object? siteCode = null,Object? number = null,}) {
  return _then(_CashMovedRef(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
