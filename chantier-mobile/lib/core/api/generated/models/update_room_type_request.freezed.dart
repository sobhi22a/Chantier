// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_room_type_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateRoomTypeRequest {

/// Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of UpdateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateRoomTypeRequestCopyWith<UpdateRoomTypeRequest> get copyWith => _$UpdateRoomTypeRequestCopyWithImpl<UpdateRoomTypeRequest>(this as UpdateRoomTypeRequest, _$identity);

  /// Serializes this UpdateRoomTypeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateRoomTypeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateRoomTypeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $UpdateRoomTypeRequestCopyWith<$Res>  {
  factory $UpdateRoomTypeRequestCopyWith(UpdateRoomTypeRequest value, $Res Function(UpdateRoomTypeRequest) _then) = _$UpdateRoomTypeRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class _$UpdateRoomTypeRequestCopyWithImpl<$Res>
    implements $UpdateRoomTypeRequestCopyWith<$Res> {
  _$UpdateRoomTypeRequestCopyWithImpl(this._self, this._then);

  final UpdateRoomTypeRequest _self;
  final $Res Function(UpdateRoomTypeRequest) _then;

/// Create a copy of UpdateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateRoomTypeRequest implements UpdateRoomTypeRequest {
  const _UpdateRoomTypeRequest({required this.version, required this.nameFr, this.nameAr});
  factory _UpdateRoomTypeRequest.fromJson(Map<String, dynamic> json) => _$UpdateRoomTypeRequestFromJson(json);

/// Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Nom en français.
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of UpdateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateRoomTypeRequestCopyWith<_UpdateRoomTypeRequest> get copyWith => __$UpdateRoomTypeRequestCopyWithImpl<_UpdateRoomTypeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateRoomTypeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateRoomTypeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateRoomTypeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$UpdateRoomTypeRequestCopyWith<$Res> implements $UpdateRoomTypeRequestCopyWith<$Res> {
  factory _$UpdateRoomTypeRequestCopyWith(_UpdateRoomTypeRequest value, $Res Function(_UpdateRoomTypeRequest) _then) = __$UpdateRoomTypeRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class __$UpdateRoomTypeRequestCopyWithImpl<$Res>
    implements _$UpdateRoomTypeRequestCopyWith<$Res> {
  __$UpdateRoomTypeRequestCopyWithImpl(this._self, this._then);

  final _UpdateRoomTypeRequest _self;
  final $Res Function(_UpdateRoomTypeRequest) _then;

/// Create a copy of UpdateRoomTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_UpdateRoomTypeRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
