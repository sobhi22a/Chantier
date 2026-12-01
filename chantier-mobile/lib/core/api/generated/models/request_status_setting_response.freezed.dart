// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_status_setting_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestStatusSettingResponse {

 RequestStatus get status; String? get labelFr; String? get labelAr; String? get color;
/// Create a copy of RequestStatusSettingResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestStatusSettingResponseCopyWith<RequestStatusSettingResponse> get copyWith => _$RequestStatusSettingResponseCopyWithImpl<RequestStatusSettingResponse>(this as RequestStatusSettingResponse, _$identity);

  /// Serializes this RequestStatusSettingResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestStatusSettingResponse&&(identical(other.status, status) || other.status == status)&&(identical(other.labelFr, labelFr) || other.labelFr == labelFr)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,labelFr,labelAr,color);

@override
String toString() {
  return 'RequestStatusSettingResponse(status: $status, labelFr: $labelFr, labelAr: $labelAr, color: $color)';
}


}

/// @nodoc
abstract mixin class $RequestStatusSettingResponseCopyWith<$Res>  {
  factory $RequestStatusSettingResponseCopyWith(RequestStatusSettingResponse value, $Res Function(RequestStatusSettingResponse) _then) = _$RequestStatusSettingResponseCopyWithImpl;
@useResult
$Res call({
 RequestStatus status, String? labelFr, String? labelAr, String? color
});



}
/// @nodoc
class _$RequestStatusSettingResponseCopyWithImpl<$Res>
    implements $RequestStatusSettingResponseCopyWith<$Res> {
  _$RequestStatusSettingResponseCopyWithImpl(this._self, this._then);

  final RequestStatusSettingResponse _self;
  final $Res Function(RequestStatusSettingResponse) _then;

/// Create a copy of RequestStatusSettingResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? labelFr = freezed,Object? labelAr = freezed,Object? color = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,labelFr: freezed == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String?,labelAr: freezed == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestStatusSettingResponse implements RequestStatusSettingResponse {
  const _RequestStatusSettingResponse({required this.status, this.labelFr, this.labelAr, this.color});
  factory _RequestStatusSettingResponse.fromJson(Map<String, dynamic> json) => _$RequestStatusSettingResponseFromJson(json);

@override final  RequestStatus status;
@override final  String? labelFr;
@override final  String? labelAr;
@override final  String? color;

/// Create a copy of RequestStatusSettingResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestStatusSettingResponseCopyWith<_RequestStatusSettingResponse> get copyWith => __$RequestStatusSettingResponseCopyWithImpl<_RequestStatusSettingResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestStatusSettingResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestStatusSettingResponse&&(identical(other.status, status) || other.status == status)&&(identical(other.labelFr, labelFr) || other.labelFr == labelFr)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,labelFr,labelAr,color);

@override
String toString() {
  return 'RequestStatusSettingResponse(status: $status, labelFr: $labelFr, labelAr: $labelAr, color: $color)';
}


}

/// @nodoc
abstract mixin class _$RequestStatusSettingResponseCopyWith<$Res> implements $RequestStatusSettingResponseCopyWith<$Res> {
  factory _$RequestStatusSettingResponseCopyWith(_RequestStatusSettingResponse value, $Res Function(_RequestStatusSettingResponse) _then) = __$RequestStatusSettingResponseCopyWithImpl;
@override @useResult
$Res call({
 RequestStatus status, String? labelFr, String? labelAr, String? color
});



}
/// @nodoc
class __$RequestStatusSettingResponseCopyWithImpl<$Res>
    implements _$RequestStatusSettingResponseCopyWith<$Res> {
  __$RequestStatusSettingResponseCopyWithImpl(this._self, this._then);

  final _RequestStatusSettingResponse _self;
  final $Res Function(_RequestStatusSettingResponse) _then;

/// Create a copy of RequestStatusSettingResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? labelFr = freezed,Object? labelAr = freezed,Object? color = freezed,}) {
  return _then(_RequestStatusSettingResponse(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,labelFr: freezed == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String?,labelAr: freezed == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
