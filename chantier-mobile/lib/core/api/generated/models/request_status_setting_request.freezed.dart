// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_status_setting_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestStatusSettingRequest {

 String? get labelFr; String? get labelAr;/// `gray blue cyan teal green yellow orange red grape violet`.
 String? get color;
/// Create a copy of RequestStatusSettingRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestStatusSettingRequestCopyWith<RequestStatusSettingRequest> get copyWith => _$RequestStatusSettingRequestCopyWithImpl<RequestStatusSettingRequest>(this as RequestStatusSettingRequest, _$identity);

  /// Serializes this RequestStatusSettingRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestStatusSettingRequest&&(identical(other.labelFr, labelFr) || other.labelFr == labelFr)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,labelFr,labelAr,color);

@override
String toString() {
  return 'RequestStatusSettingRequest(labelFr: $labelFr, labelAr: $labelAr, color: $color)';
}


}

/// @nodoc
abstract mixin class $RequestStatusSettingRequestCopyWith<$Res>  {
  factory $RequestStatusSettingRequestCopyWith(RequestStatusSettingRequest value, $Res Function(RequestStatusSettingRequest) _then) = _$RequestStatusSettingRequestCopyWithImpl;
@useResult
$Res call({
 String? labelFr, String? labelAr, String? color
});



}
/// @nodoc
class _$RequestStatusSettingRequestCopyWithImpl<$Res>
    implements $RequestStatusSettingRequestCopyWith<$Res> {
  _$RequestStatusSettingRequestCopyWithImpl(this._self, this._then);

  final RequestStatusSettingRequest _self;
  final $Res Function(RequestStatusSettingRequest) _then;

/// Create a copy of RequestStatusSettingRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? labelFr = freezed,Object? labelAr = freezed,Object? color = freezed,}) {
  return _then(_self.copyWith(
labelFr: freezed == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String?,labelAr: freezed == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestStatusSettingRequest implements RequestStatusSettingRequest {
  const _RequestStatusSettingRequest({this.labelFr, this.labelAr, this.color});
  factory _RequestStatusSettingRequest.fromJson(Map<String, dynamic> json) => _$RequestStatusSettingRequestFromJson(json);

@override final  String? labelFr;
@override final  String? labelAr;
/// `gray blue cyan teal green yellow orange red grape violet`.
@override final  String? color;

/// Create a copy of RequestStatusSettingRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestStatusSettingRequestCopyWith<_RequestStatusSettingRequest> get copyWith => __$RequestStatusSettingRequestCopyWithImpl<_RequestStatusSettingRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestStatusSettingRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestStatusSettingRequest&&(identical(other.labelFr, labelFr) || other.labelFr == labelFr)&&(identical(other.labelAr, labelAr) || other.labelAr == labelAr)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,labelFr,labelAr,color);

@override
String toString() {
  return 'RequestStatusSettingRequest(labelFr: $labelFr, labelAr: $labelAr, color: $color)';
}


}

/// @nodoc
abstract mixin class _$RequestStatusSettingRequestCopyWith<$Res> implements $RequestStatusSettingRequestCopyWith<$Res> {
  factory _$RequestStatusSettingRequestCopyWith(_RequestStatusSettingRequest value, $Res Function(_RequestStatusSettingRequest) _then) = __$RequestStatusSettingRequestCopyWithImpl;
@override @useResult
$Res call({
 String? labelFr, String? labelAr, String? color
});



}
/// @nodoc
class __$RequestStatusSettingRequestCopyWithImpl<$Res>
    implements _$RequestStatusSettingRequestCopyWith<$Res> {
  __$RequestStatusSettingRequestCopyWithImpl(this._self, this._then);

  final _RequestStatusSettingRequest _self;
  final $Res Function(_RequestStatusSettingRequest) _then;

/// Create a copy of RequestStatusSettingRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? labelFr = freezed,Object? labelAr = freezed,Object? color = freezed,}) {
  return _then(_RequestStatusSettingRequest(
labelFr: freezed == labelFr ? _self.labelFr : labelFr // ignore: cast_nullable_to_non_nullable
as String?,labelAr: freezed == labelAr ? _self.labelAr : labelAr // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
