// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_cash_threshold_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateCashThresholdRequest {

/// Version de la caisse lue.
 String get version;/// `null` retire le seuil.
 double? get lowBalanceThreshold;
/// Create a copy of UpdateCashThresholdRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateCashThresholdRequestCopyWith<UpdateCashThresholdRequest> get copyWith => _$UpdateCashThresholdRequestCopyWithImpl<UpdateCashThresholdRequest>(this as UpdateCashThresholdRequest, _$identity);

  /// Serializes this UpdateCashThresholdRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCashThresholdRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,lowBalanceThreshold);

@override
String toString() {
  return 'UpdateCashThresholdRequest(version: $version, lowBalanceThreshold: $lowBalanceThreshold)';
}


}

/// @nodoc
abstract mixin class $UpdateCashThresholdRequestCopyWith<$Res>  {
  factory $UpdateCashThresholdRequestCopyWith(UpdateCashThresholdRequest value, $Res Function(UpdateCashThresholdRequest) _then) = _$UpdateCashThresholdRequestCopyWithImpl;
@useResult
$Res call({
 String version, double? lowBalanceThreshold
});



}
/// @nodoc
class _$UpdateCashThresholdRequestCopyWithImpl<$Res>
    implements $UpdateCashThresholdRequestCopyWith<$Res> {
  _$UpdateCashThresholdRequestCopyWithImpl(this._self, this._then);

  final UpdateCashThresholdRequest _self;
  final $Res Function(UpdateCashThresholdRequest) _then;

/// Create a copy of UpdateCashThresholdRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? lowBalanceThreshold = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateCashThresholdRequest implements UpdateCashThresholdRequest {
  const _UpdateCashThresholdRequest({required this.version, this.lowBalanceThreshold});
  factory _UpdateCashThresholdRequest.fromJson(Map<String, dynamic> json) => _$UpdateCashThresholdRequestFromJson(json);

/// Version de la caisse lue.
@override final  String version;
/// `null` retire le seuil.
@override final  double? lowBalanceThreshold;

/// Create a copy of UpdateCashThresholdRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateCashThresholdRequestCopyWith<_UpdateCashThresholdRequest> get copyWith => __$UpdateCashThresholdRequestCopyWithImpl<_UpdateCashThresholdRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateCashThresholdRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateCashThresholdRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,lowBalanceThreshold);

@override
String toString() {
  return 'UpdateCashThresholdRequest(version: $version, lowBalanceThreshold: $lowBalanceThreshold)';
}


}

/// @nodoc
abstract mixin class _$UpdateCashThresholdRequestCopyWith<$Res> implements $UpdateCashThresholdRequestCopyWith<$Res> {
  factory _$UpdateCashThresholdRequestCopyWith(_UpdateCashThresholdRequest value, $Res Function(_UpdateCashThresholdRequest) _then) = __$UpdateCashThresholdRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, double? lowBalanceThreshold
});



}
/// @nodoc
class __$UpdateCashThresholdRequestCopyWithImpl<$Res>
    implements _$UpdateCashThresholdRequestCopyWith<$Res> {
  __$UpdateCashThresholdRequestCopyWithImpl(this._self, this._then);

  final _UpdateCashThresholdRequest _self;
  final $Res Function(_UpdateCashThresholdRequest) _then;

/// Create a copy of UpdateCashThresholdRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? lowBalanceThreshold = freezed,}) {
  return _then(_UpdateCashThresholdRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
