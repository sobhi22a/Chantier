// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_transfer_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashTransferResult {

 CashTransferResponse get transfer; CashBoxResponse get cashBox;
/// Create a copy of CashTransferResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashTransferResultCopyWith<CashTransferResult> get copyWith => _$CashTransferResultCopyWithImpl<CashTransferResult>(this as CashTransferResult, _$identity);

  /// Serializes this CashTransferResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashTransferResult&&(identical(other.transfer, transfer) || other.transfer == transfer)&&(identical(other.cashBox, cashBox) || other.cashBox == cashBox));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,transfer,cashBox);

@override
String toString() {
  return 'CashTransferResult(transfer: $transfer, cashBox: $cashBox)';
}


}

/// @nodoc
abstract mixin class $CashTransferResultCopyWith<$Res>  {
  factory $CashTransferResultCopyWith(CashTransferResult value, $Res Function(CashTransferResult) _then) = _$CashTransferResultCopyWithImpl;
@useResult
$Res call({
 CashTransferResponse transfer, CashBoxResponse cashBox
});



}
/// @nodoc
class _$CashTransferResultCopyWithImpl<$Res>
    implements $CashTransferResultCopyWith<$Res> {
  _$CashTransferResultCopyWithImpl(this._self, this._then);

  final CashTransferResult _self;
  final $Res Function(CashTransferResult) _then;

/// Create a copy of CashTransferResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? transfer = null,Object? cashBox = null,}) {
  return _then(_self.copyWith(
transfer: null == transfer ? _self.transfer : transfer // ignore: cast_nullable_to_non_nullable
as CashTransferResponse,cashBox: null == cashBox ? _self.cashBox : cashBox // ignore: cast_nullable_to_non_nullable
as CashBoxResponse,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashTransferResult implements CashTransferResult {
  const _CashTransferResult({required this.transfer, required this.cashBox});
  factory _CashTransferResult.fromJson(Map<String, dynamic> json) => _$CashTransferResultFromJson(json);

@override final  CashTransferResponse transfer;
@override final  CashBoxResponse cashBox;

/// Create a copy of CashTransferResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashTransferResultCopyWith<_CashTransferResult> get copyWith => __$CashTransferResultCopyWithImpl<_CashTransferResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashTransferResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashTransferResult&&(identical(other.transfer, transfer) || other.transfer == transfer)&&(identical(other.cashBox, cashBox) || other.cashBox == cashBox));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,transfer,cashBox);

@override
String toString() {
  return 'CashTransferResult(transfer: $transfer, cashBox: $cashBox)';
}


}

/// @nodoc
abstract mixin class _$CashTransferResultCopyWith<$Res> implements $CashTransferResultCopyWith<$Res> {
  factory _$CashTransferResultCopyWith(_CashTransferResult value, $Res Function(_CashTransferResult) _then) = __$CashTransferResultCopyWithImpl;
@override @useResult
$Res call({
 CashTransferResponse transfer, CashBoxResponse cashBox
});



}
/// @nodoc
class __$CashTransferResultCopyWithImpl<$Res>
    implements _$CashTransferResultCopyWith<$Res> {
  __$CashTransferResultCopyWithImpl(this._self, this._then);

  final _CashTransferResult _self;
  final $Res Function(_CashTransferResult) _then;

/// Create a copy of CashTransferResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? transfer = null,Object? cashBox = null,}) {
  return _then(_CashTransferResult(
transfer: null == transfer ? _self.transfer : transfer // ignore: cast_nullable_to_non_nullable
as CashTransferResponse,cashBox: null == cashBox ? _self.cashBox : cashBox // ignore: cast_nullable_to_non_nullable
as CashBoxResponse,
  ));
}


}

// dart format on
