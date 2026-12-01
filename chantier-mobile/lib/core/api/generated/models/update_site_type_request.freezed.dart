// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_site_type_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateSiteTypeRequest {

/// Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of UpdateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateSiteTypeRequestCopyWith<UpdateSiteTypeRequest> get copyWith => _$UpdateSiteTypeRequestCopyWithImpl<UpdateSiteTypeRequest>(this as UpdateSiteTypeRequest, _$identity);

  /// Serializes this UpdateSiteTypeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateSiteTypeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateSiteTypeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $UpdateSiteTypeRequestCopyWith<$Res>  {
  factory $UpdateSiteTypeRequestCopyWith(UpdateSiteTypeRequest value, $Res Function(UpdateSiteTypeRequest) _then) = _$UpdateSiteTypeRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class _$UpdateSiteTypeRequestCopyWithImpl<$Res>
    implements $UpdateSiteTypeRequestCopyWith<$Res> {
  _$UpdateSiteTypeRequestCopyWithImpl(this._self, this._then);

  final UpdateSiteTypeRequest _self;
  final $Res Function(UpdateSiteTypeRequest) _then;

/// Create a copy of UpdateSiteTypeRequest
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

class _UpdateSiteTypeRequest implements UpdateSiteTypeRequest {
  const _UpdateSiteTypeRequest({required this.version, required this.nameFr, this.nameAr});
  factory _UpdateSiteTypeRequest.fromJson(Map<String, dynamic> json) => _$UpdateSiteTypeRequestFromJson(json);

/// Version lue avec le type ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Nom en français.
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of UpdateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateSiteTypeRequestCopyWith<_UpdateSiteTypeRequest> get copyWith => __$UpdateSiteTypeRequestCopyWithImpl<_UpdateSiteTypeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateSiteTypeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateSiteTypeRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,nameAr);

@override
String toString() {
  return 'UpdateSiteTypeRequest(version: $version, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$UpdateSiteTypeRequestCopyWith<$Res> implements $UpdateSiteTypeRequestCopyWith<$Res> {
  factory _$UpdateSiteTypeRequestCopyWith(_UpdateSiteTypeRequest value, $Res Function(_UpdateSiteTypeRequest) _then) = __$UpdateSiteTypeRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String? nameAr
});



}
/// @nodoc
class __$UpdateSiteTypeRequestCopyWithImpl<$Res>
    implements _$UpdateSiteTypeRequestCopyWith<$Res> {
  __$UpdateSiteTypeRequestCopyWithImpl(this._self, this._then);

  final _UpdateSiteTypeRequest _self;
  final $Res Function(_UpdateSiteTypeRequest) _then;

/// Create a copy of UpdateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_UpdateSiteTypeRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
