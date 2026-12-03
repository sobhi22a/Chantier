// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_cancellation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashCancellationResponse {

 String? get reasonCode; String? get note; String? get byName; DateTime get at;
/// Create a copy of CashCancellationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashCancellationResponseCopyWith<CashCancellationResponse> get copyWith => _$CashCancellationResponseCopyWithImpl<CashCancellationResponse>(this as CashCancellationResponse, _$identity);

  /// Serializes this CashCancellationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashCancellationResponse&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.note, note) || other.note == note)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,note,byName,at);

@override
String toString() {
  return 'CashCancellationResponse(reasonCode: $reasonCode, note: $note, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class $CashCancellationResponseCopyWith<$Res>  {
  factory $CashCancellationResponseCopyWith(CashCancellationResponse value, $Res Function(CashCancellationResponse) _then) = _$CashCancellationResponseCopyWithImpl;
@useResult
$Res call({
 String? reasonCode, String? note, String? byName, DateTime at
});



}
/// @nodoc
class _$CashCancellationResponseCopyWithImpl<$Res>
    implements $CashCancellationResponseCopyWith<$Res> {
  _$CashCancellationResponseCopyWithImpl(this._self, this._then);

  final CashCancellationResponse _self;
  final $Res Function(CashCancellationResponse) _then;

/// Create a copy of CashCancellationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonCode = freezed,Object? note = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_self.copyWith(
reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashCancellationResponse implements CashCancellationResponse {
  const _CashCancellationResponse({required this.reasonCode, required this.note, required this.byName, required this.at});
  factory _CashCancellationResponse.fromJson(Map<String, dynamic> json) => _$CashCancellationResponseFromJson(json);

@override final  String? reasonCode;
@override final  String? note;
@override final  String? byName;
@override final  DateTime at;

/// Create a copy of CashCancellationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashCancellationResponseCopyWith<_CashCancellationResponse> get copyWith => __$CashCancellationResponseCopyWithImpl<_CashCancellationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashCancellationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashCancellationResponse&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.note, note) || other.note == note)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,note,byName,at);

@override
String toString() {
  return 'CashCancellationResponse(reasonCode: $reasonCode, note: $note, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class _$CashCancellationResponseCopyWith<$Res> implements $CashCancellationResponseCopyWith<$Res> {
  factory _$CashCancellationResponseCopyWith(_CashCancellationResponse value, $Res Function(_CashCancellationResponse) _then) = __$CashCancellationResponseCopyWithImpl;
@override @useResult
$Res call({
 String? reasonCode, String? note, String? byName, DateTime at
});



}
/// @nodoc
class __$CashCancellationResponseCopyWithImpl<$Res>
    implements _$CashCancellationResponseCopyWith<$Res> {
  __$CashCancellationResponseCopyWithImpl(this._self, this._then);

  final _CashCancellationResponse _self;
  final $Res Function(_CashCancellationResponse) _then;

/// Create a copy of CashCancellationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonCode = freezed,Object? note = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_CashCancellationResponse(
reasonCode: freezed == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
