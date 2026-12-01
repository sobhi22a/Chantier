// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_type_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SiteTypeResponse {

 String get id;/// Valeur portée par `type` sur les chantiers ; ne change jamais.
 String get code; String get nameFr; String? get nameAr;/// Type de départ : se renomme et se désactive, ne se supprime pas.
 bool get isSystem; bool get isActive; String get version;
/// Create a copy of SiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteTypeResponseCopyWith<SiteTypeResponse> get copyWith => _$SiteTypeResponseCopyWithImpl<SiteTypeResponse>(this as SiteTypeResponse, _$identity);

  /// Serializes this SiteTypeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteTypeResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,nameFr,nameAr,isSystem,isActive,version);

@override
String toString() {
  return 'SiteTypeResponse(id: $id, code: $code, nameFr: $nameFr, nameAr: $nameAr, isSystem: $isSystem, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class $SiteTypeResponseCopyWith<$Res>  {
  factory $SiteTypeResponseCopyWith(SiteTypeResponse value, $Res Function(SiteTypeResponse) _then) = _$SiteTypeResponseCopyWithImpl;
@useResult
$Res call({
 String id, String code, String nameFr, String? nameAr, bool isSystem, bool isActive, String version
});



}
/// @nodoc
class _$SiteTypeResponseCopyWithImpl<$Res>
    implements $SiteTypeResponseCopyWith<$Res> {
  _$SiteTypeResponseCopyWithImpl(this._self, this._then);

  final SiteTypeResponse _self;
  final $Res Function(SiteTypeResponse) _then;

/// Create a copy of SiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? nameFr = null,Object? nameAr = freezed,Object? isSystem = null,Object? isActive = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _SiteTypeResponse implements SiteTypeResponse {
  const _SiteTypeResponse({required this.id, required this.code, required this.nameFr, required this.nameAr, required this.isSystem, required this.isActive, required this.version});
  factory _SiteTypeResponse.fromJson(Map<String, dynamic> json) => _$SiteTypeResponseFromJson(json);

@override final  String id;
/// Valeur portée par `type` sur les chantiers ; ne change jamais.
@override final  String code;
@override final  String nameFr;
@override final  String? nameAr;
/// Type de départ : se renomme et se désactive, ne se supprime pas.
@override final  bool isSystem;
@override final  bool isActive;
@override final  String version;

/// Create a copy of SiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteTypeResponseCopyWith<_SiteTypeResponse> get copyWith => __$SiteTypeResponseCopyWithImpl<_SiteTypeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteTypeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteTypeResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,nameFr,nameAr,isSystem,isActive,version);

@override
String toString() {
  return 'SiteTypeResponse(id: $id, code: $code, nameFr: $nameFr, nameAr: $nameAr, isSystem: $isSystem, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class _$SiteTypeResponseCopyWith<$Res> implements $SiteTypeResponseCopyWith<$Res> {
  factory _$SiteTypeResponseCopyWith(_SiteTypeResponse value, $Res Function(_SiteTypeResponse) _then) = __$SiteTypeResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String nameFr, String? nameAr, bool isSystem, bool isActive, String version
});



}
/// @nodoc
class __$SiteTypeResponseCopyWithImpl<$Res>
    implements _$SiteTypeResponseCopyWith<$Res> {
  __$SiteTypeResponseCopyWithImpl(this._self, this._then);

  final _SiteTypeResponse _self;
  final $Res Function(_SiteTypeResponse) _then;

/// Create a copy of SiteTypeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? nameFr = null,Object? nameAr = freezed,Object? isSystem = null,Object? isActive = null,Object? version = null,}) {
  return _then(_SiteTypeResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
