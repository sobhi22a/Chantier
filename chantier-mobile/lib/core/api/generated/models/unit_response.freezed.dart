// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UnitResponse {

 String get id;/// Code du contrat (`m2`, `t`...) ; ne change jamais.
 String get code; String get nameFr; String? get nameAr;/// Symbole à côté d'une quantité (`m²`, `T`).
 String get symbolFr; String? get symbolAr; bool get isActive; String get version;
/// Create a copy of UnitResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnitResponseCopyWith<UnitResponse> get copyWith => _$UnitResponseCopyWithImpl<UnitResponse>(this as UnitResponse, _$identity);

  /// Serializes this UnitResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnitResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.symbolFr, symbolFr) || other.symbolFr == symbolFr)&&(identical(other.symbolAr, symbolAr) || other.symbolAr == symbolAr)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,nameFr,nameAr,symbolFr,symbolAr,isActive,version);

@override
String toString() {
  return 'UnitResponse(id: $id, code: $code, nameFr: $nameFr, nameAr: $nameAr, symbolFr: $symbolFr, symbolAr: $symbolAr, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class $UnitResponseCopyWith<$Res>  {
  factory $UnitResponseCopyWith(UnitResponse value, $Res Function(UnitResponse) _then) = _$UnitResponseCopyWithImpl;
@useResult
$Res call({
 String id, String code, String nameFr, String? nameAr, String symbolFr, String? symbolAr, bool isActive, String version
});



}
/// @nodoc
class _$UnitResponseCopyWithImpl<$Res>
    implements $UnitResponseCopyWith<$Res> {
  _$UnitResponseCopyWithImpl(this._self, this._then);

  final UnitResponse _self;
  final $Res Function(UnitResponse) _then;

/// Create a copy of UnitResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? nameFr = null,Object? nameAr = freezed,Object? symbolFr = null,Object? symbolAr = freezed,Object? isActive = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,symbolFr: null == symbolFr ? _self.symbolFr : symbolFr // ignore: cast_nullable_to_non_nullable
as String,symbolAr: freezed == symbolAr ? _self.symbolAr : symbolAr // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UnitResponse implements UnitResponse {
  const _UnitResponse({required this.id, required this.code, required this.nameFr, required this.nameAr, required this.symbolFr, required this.symbolAr, required this.isActive, required this.version});
  factory _UnitResponse.fromJson(Map<String, dynamic> json) => _$UnitResponseFromJson(json);

@override final  String id;
/// Code du contrat (`m2`, `t`...) ; ne change jamais.
@override final  String code;
@override final  String nameFr;
@override final  String? nameAr;
/// Symbole à côté d'une quantité (`m²`, `T`).
@override final  String symbolFr;
@override final  String? symbolAr;
@override final  bool isActive;
@override final  String version;

/// Create a copy of UnitResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UnitResponseCopyWith<_UnitResponse> get copyWith => __$UnitResponseCopyWithImpl<_UnitResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnitResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UnitResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.symbolFr, symbolFr) || other.symbolFr == symbolFr)&&(identical(other.symbolAr, symbolAr) || other.symbolAr == symbolAr)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,code,nameFr,nameAr,symbolFr,symbolAr,isActive,version);

@override
String toString() {
  return 'UnitResponse(id: $id, code: $code, nameFr: $nameFr, nameAr: $nameAr, symbolFr: $symbolFr, symbolAr: $symbolAr, isActive: $isActive, version: $version)';
}


}

/// @nodoc
abstract mixin class _$UnitResponseCopyWith<$Res> implements $UnitResponseCopyWith<$Res> {
  factory _$UnitResponseCopyWith(_UnitResponse value, $Res Function(_UnitResponse) _then) = __$UnitResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String code, String nameFr, String? nameAr, String symbolFr, String? symbolAr, bool isActive, String version
});



}
/// @nodoc
class __$UnitResponseCopyWithImpl<$Res>
    implements _$UnitResponseCopyWith<$Res> {
  __$UnitResponseCopyWithImpl(this._self, this._then);

  final _UnitResponse _self;
  final $Res Function(_UnitResponse) _then;

/// Create a copy of UnitResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? nameFr = null,Object? nameAr = freezed,Object? symbolFr = null,Object? symbolAr = freezed,Object? isActive = null,Object? version = null,}) {
  return _then(_UnitResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,symbolFr: null == symbolFr ? _self.symbolFr : symbolFr // ignore: cast_nullable_to_non_nullable
as String,symbolAr: freezed == symbolAr ? _self.symbolAr : symbolAr // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
