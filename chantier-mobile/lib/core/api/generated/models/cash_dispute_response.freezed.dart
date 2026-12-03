// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_dispute_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashDisputeResponse {

 String get reasonCode; String? get note; double? get receivedAmount; String? get byName; DateTime get at;
/// Create a copy of CashDisputeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashDisputeResponseCopyWith<CashDisputeResponse> get copyWith => _$CashDisputeResponseCopyWithImpl<CashDisputeResponse>(this as CashDisputeResponse, _$identity);

  /// Serializes this CashDisputeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashDisputeResponse&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.note, note) || other.note == note)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,note,receivedAmount,byName,at);

@override
String toString() {
  return 'CashDisputeResponse(reasonCode: $reasonCode, note: $note, receivedAmount: $receivedAmount, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class $CashDisputeResponseCopyWith<$Res>  {
  factory $CashDisputeResponseCopyWith(CashDisputeResponse value, $Res Function(CashDisputeResponse) _then) = _$CashDisputeResponseCopyWithImpl;
@useResult
$Res call({
 String reasonCode, String? note, double? receivedAmount, String? byName, DateTime at
});



}
/// @nodoc
class _$CashDisputeResponseCopyWithImpl<$Res>
    implements $CashDisputeResponseCopyWith<$Res> {
  _$CashDisputeResponseCopyWithImpl(this._self, this._then);

  final CashDisputeResponse _self;
  final $Res Function(CashDisputeResponse) _then;

/// Create a copy of CashDisputeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonCode = null,Object? note = freezed,Object? receivedAmount = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_self.copyWith(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,receivedAmount: freezed == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashDisputeResponse implements CashDisputeResponse {
  const _CashDisputeResponse({required this.reasonCode, required this.note, required this.receivedAmount, required this.byName, required this.at});
  factory _CashDisputeResponse.fromJson(Map<String, dynamic> json) => _$CashDisputeResponseFromJson(json);

@override final  String reasonCode;
@override final  String? note;
@override final  double? receivedAmount;
@override final  String? byName;
@override final  DateTime at;

/// Create a copy of CashDisputeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashDisputeResponseCopyWith<_CashDisputeResponse> get copyWith => __$CashDisputeResponseCopyWithImpl<_CashDisputeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashDisputeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashDisputeResponse&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.note, note) || other.note == note)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,note,receivedAmount,byName,at);

@override
String toString() {
  return 'CashDisputeResponse(reasonCode: $reasonCode, note: $note, receivedAmount: $receivedAmount, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class _$CashDisputeResponseCopyWith<$Res> implements $CashDisputeResponseCopyWith<$Res> {
  factory _$CashDisputeResponseCopyWith(_CashDisputeResponse value, $Res Function(_CashDisputeResponse) _then) = __$CashDisputeResponseCopyWithImpl;
@override @useResult
$Res call({
 String reasonCode, String? note, double? receivedAmount, String? byName, DateTime at
});



}
/// @nodoc
class __$CashDisputeResponseCopyWithImpl<$Res>
    implements _$CashDisputeResponseCopyWith<$Res> {
  __$CashDisputeResponseCopyWithImpl(this._self, this._then);

  final _CashDisputeResponse _self;
  final $Res Function(_CashDisputeResponse) _then;

/// Create a copy of CashDisputeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonCode = null,Object? note = freezed,Object? receivedAmount = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_CashDisputeResponse(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,receivedAmount: freezed == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
