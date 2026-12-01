// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'missing_rate_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MissingRateResponse {

 String get tradeId; String get tradeNameFr; String? get tradeNameAr; MeasureUnit get unit;
/// Create a copy of MissingRateResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MissingRateResponseCopyWith<MissingRateResponse> get copyWith => _$MissingRateResponseCopyWithImpl<MissingRateResponse>(this as MissingRateResponse, _$identity);

  /// Serializes this MissingRateResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MissingRateResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.unit, unit) || other.unit == unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,unit);

@override
String toString() {
  return 'MissingRateResponse(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, unit: $unit)';
}


}

/// @nodoc
abstract mixin class $MissingRateResponseCopyWith<$Res>  {
  factory $MissingRateResponseCopyWith(MissingRateResponse value, $Res Function(MissingRateResponse) _then) = _$MissingRateResponseCopyWithImpl;
@useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, MeasureUnit unit
});



}
/// @nodoc
class _$MissingRateResponseCopyWithImpl<$Res>
    implements $MissingRateResponseCopyWith<$Res> {
  _$MissingRateResponseCopyWithImpl(this._self, this._then);

  final MissingRateResponse _self;
  final $Res Function(MissingRateResponse) _then;

/// Create a copy of MissingRateResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? unit = null,}) {
  return _then(_self.copyWith(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _MissingRateResponse implements MissingRateResponse {
  const _MissingRateResponse({required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.unit});
  factory _MissingRateResponse.fromJson(Map<String, dynamic> json) => _$MissingRateResponseFromJson(json);

@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
@override final  MeasureUnit unit;

/// Create a copy of MissingRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MissingRateResponseCopyWith<_MissingRateResponse> get copyWith => __$MissingRateResponseCopyWithImpl<_MissingRateResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MissingRateResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MissingRateResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.unit, unit) || other.unit == unit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,unit);

@override
String toString() {
  return 'MissingRateResponse(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, unit: $unit)';
}


}

/// @nodoc
abstract mixin class _$MissingRateResponseCopyWith<$Res> implements $MissingRateResponseCopyWith<$Res> {
  factory _$MissingRateResponseCopyWith(_MissingRateResponse value, $Res Function(_MissingRateResponse) _then) = __$MissingRateResponseCopyWithImpl;
@override @useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, MeasureUnit unit
});



}
/// @nodoc
class __$MissingRateResponseCopyWithImpl<$Res>
    implements _$MissingRateResponseCopyWith<$Res> {
  __$MissingRateResponseCopyWithImpl(this._self, this._then);

  final _MissingRateResponse _self;
  final $Res Function(_MissingRateResponse) _then;

/// Create a copy of MissingRateResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? unit = null,}) {
  return _then(_MissingRateResponse(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit,
  ));
}


}

// dart format on
