// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_unit_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateUnitRequest {

/// Version lue avec l'unité ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Nom en français.
 String get nameFr;/// Symbole affiché à côté d'une quantité.
 String get symbolFr;/// Nom en arabe (facultatif).
 String? get nameAr;/// Symbole en arabe (facultatif).
 String? get symbolAr;
/// Create a copy of UpdateUnitRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateUnitRequestCopyWith<UpdateUnitRequest> get copyWith => _$UpdateUnitRequestCopyWithImpl<UpdateUnitRequest>(this as UpdateUnitRequest, _$identity);

  /// Serializes this UpdateUnitRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateUnitRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.symbolFr, symbolFr) || other.symbolFr == symbolFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.symbolAr, symbolAr) || other.symbolAr == symbolAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,symbolFr,nameAr,symbolAr);

@override
String toString() {
  return 'UpdateUnitRequest(version: $version, nameFr: $nameFr, symbolFr: $symbolFr, nameAr: $nameAr, symbolAr: $symbolAr)';
}


}

/// @nodoc
abstract mixin class $UpdateUnitRequestCopyWith<$Res>  {
  factory $UpdateUnitRequestCopyWith(UpdateUnitRequest value, $Res Function(UpdateUnitRequest) _then) = _$UpdateUnitRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String symbolFr, String? nameAr, String? symbolAr
});



}
/// @nodoc
class _$UpdateUnitRequestCopyWithImpl<$Res>
    implements $UpdateUnitRequestCopyWith<$Res> {
  _$UpdateUnitRequestCopyWithImpl(this._self, this._then);

  final UpdateUnitRequest _self;
  final $Res Function(UpdateUnitRequest) _then;

/// Create a copy of UpdateUnitRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? nameFr = null,Object? symbolFr = null,Object? nameAr = freezed,Object? symbolAr = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,symbolFr: null == symbolFr ? _self.symbolFr : symbolFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,symbolAr: freezed == symbolAr ? _self.symbolAr : symbolAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateUnitRequest implements UpdateUnitRequest {
  const _UpdateUnitRequest({required this.version, required this.nameFr, required this.symbolFr, this.nameAr, this.symbolAr});
  factory _UpdateUnitRequest.fromJson(Map<String, dynamic> json) => _$UpdateUnitRequestFromJson(json);

/// Version lue avec l'unité ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Nom en français.
@override final  String nameFr;
/// Symbole affiché à côté d'une quantité.
@override final  String symbolFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;
/// Symbole en arabe (facultatif).
@override final  String? symbolAr;

/// Create a copy of UpdateUnitRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateUnitRequestCopyWith<_UpdateUnitRequest> get copyWith => __$UpdateUnitRequestCopyWithImpl<_UpdateUnitRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateUnitRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateUnitRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.symbolFr, symbolFr) || other.symbolFr == symbolFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.symbolAr, symbolAr) || other.symbolAr == symbolAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,symbolFr,nameAr,symbolAr);

@override
String toString() {
  return 'UpdateUnitRequest(version: $version, nameFr: $nameFr, symbolFr: $symbolFr, nameAr: $nameAr, symbolAr: $symbolAr)';
}


}

/// @nodoc
abstract mixin class _$UpdateUnitRequestCopyWith<$Res> implements $UpdateUnitRequestCopyWith<$Res> {
  factory _$UpdateUnitRequestCopyWith(_UpdateUnitRequest value, $Res Function(_UpdateUnitRequest) _then) = __$UpdateUnitRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String symbolFr, String? nameAr, String? symbolAr
});



}
/// @nodoc
class __$UpdateUnitRequestCopyWithImpl<$Res>
    implements _$UpdateUnitRequestCopyWith<$Res> {
  __$UpdateUnitRequestCopyWithImpl(this._self, this._then);

  final _UpdateUnitRequest _self;
  final $Res Function(_UpdateUnitRequest) _then;

/// Create a copy of UpdateUnitRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? symbolFr = null,Object? nameAr = freezed,Object? symbolAr = freezed,}) {
  return _then(_UpdateUnitRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,symbolFr: null == symbolFr ? _self.symbolFr : symbolFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,symbolAr: freezed == symbolAr ? _self.symbolAr : symbolAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
