// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_batch_item_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashBatchItemResult {

 String get expenseId; String get status; String? get code;
/// Create a copy of CashBatchItemResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashBatchItemResultCopyWith<CashBatchItemResult> get copyWith => _$CashBatchItemResultCopyWithImpl<CashBatchItemResult>(this as CashBatchItemResult, _$identity);

  /// Serializes this CashBatchItemResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashBatchItemResult&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.status, status) || other.status == status)&&(identical(other.code, code) || other.code == code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,status,code);

@override
String toString() {
  return 'CashBatchItemResult(expenseId: $expenseId, status: $status, code: $code)';
}


}

/// @nodoc
abstract mixin class $CashBatchItemResultCopyWith<$Res>  {
  factory $CashBatchItemResultCopyWith(CashBatchItemResult value, $Res Function(CashBatchItemResult) _then) = _$CashBatchItemResultCopyWithImpl;
@useResult
$Res call({
 String expenseId, String status, String? code
});



}
/// @nodoc
class _$CashBatchItemResultCopyWithImpl<$Res>
    implements $CashBatchItemResultCopyWith<$Res> {
  _$CashBatchItemResultCopyWithImpl(this._self, this._then);

  final CashBatchItemResult _self;
  final $Res Function(CashBatchItemResult) _then;

/// Create a copy of CashBatchItemResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expenseId = null,Object? status = null,Object? code = freezed,}) {
  return _then(_self.copyWith(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashBatchItemResult implements CashBatchItemResult {
  const _CashBatchItemResult({required this.expenseId, required this.status, required this.code});
  factory _CashBatchItemResult.fromJson(Map<String, dynamic> json) => _$CashBatchItemResultFromJson(json);

@override final  String expenseId;
@override final  String status;
@override final  String? code;

/// Create a copy of CashBatchItemResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashBatchItemResultCopyWith<_CashBatchItemResult> get copyWith => __$CashBatchItemResultCopyWithImpl<_CashBatchItemResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashBatchItemResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashBatchItemResult&&(identical(other.expenseId, expenseId) || other.expenseId == expenseId)&&(identical(other.status, status) || other.status == status)&&(identical(other.code, code) || other.code == code));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expenseId,status,code);

@override
String toString() {
  return 'CashBatchItemResult(expenseId: $expenseId, status: $status, code: $code)';
}


}

/// @nodoc
abstract mixin class _$CashBatchItemResultCopyWith<$Res> implements $CashBatchItemResultCopyWith<$Res> {
  factory _$CashBatchItemResultCopyWith(_CashBatchItemResult value, $Res Function(_CashBatchItemResult) _then) = __$CashBatchItemResultCopyWithImpl;
@override @useResult
$Res call({
 String expenseId, String status, String? code
});



}
/// @nodoc
class __$CashBatchItemResultCopyWithImpl<$Res>
    implements _$CashBatchItemResultCopyWith<$Res> {
  __$CashBatchItemResultCopyWithImpl(this._self, this._then);

  final _CashBatchItemResult _self;
  final $Res Function(_CashBatchItemResult) _then;

/// Create a copy of CashBatchItemResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expenseId = null,Object? status = null,Object? code = freezed,}) {
  return _then(_CashBatchItemResult(
expenseId: null == expenseId ? _self.expenseId : expenseId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
