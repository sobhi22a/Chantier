// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_site_type_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateSiteTypeRequest {

/// Nom en français.
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of CreateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateSiteTypeRequestCopyWith<CreateSiteTypeRequest> get copyWith => _$CreateSiteTypeRequestCopyWithImpl<CreateSiteTypeRequest>(this as CreateSiteTypeRequest, _$identity);

  /// Serializes this CreateSiteTypeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateSiteTypeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateSiteTypeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CreateSiteTypeRequestCopyWith<$Res>  {
  factory $CreateSiteTypeRequestCopyWith(CreateSiteTypeRequest value, $Res Function(CreateSiteTypeRequest) _then) = _$CreateSiteTypeRequestCopyWithImpl;
@useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class _$CreateSiteTypeRequestCopyWithImpl<$Res>
    implements $CreateSiteTypeRequestCopyWith<$Res> {
  _$CreateSiteTypeRequestCopyWithImpl(this._self, this._then);

  final CreateSiteTypeRequest _self;
  final $Res Function(CreateSiteTypeRequest) _then;

/// Create a copy of CreateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateSiteTypeRequest implements CreateSiteTypeRequest {
  const _CreateSiteTypeRequest({required this.nameFr, this.nameAr});
  factory _CreateSiteTypeRequest.fromJson(Map<String, dynamic> json) => _$CreateSiteTypeRequestFromJson(json);

/// Nom en français.
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of CreateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateSiteTypeRequestCopyWith<_CreateSiteTypeRequest> get copyWith => __$CreateSiteTypeRequestCopyWithImpl<_CreateSiteTypeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateSiteTypeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateSiteTypeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateSiteTypeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CreateSiteTypeRequestCopyWith<$Res> implements $CreateSiteTypeRequestCopyWith<$Res> {
  factory _$CreateSiteTypeRequestCopyWith(_CreateSiteTypeRequest value, $Res Function(_CreateSiteTypeRequest) _then) = __$CreateSiteTypeRequestCopyWithImpl;
@override @useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class __$CreateSiteTypeRequestCopyWithImpl<$Res>
    implements _$CreateSiteTypeRequestCopyWith<$Res> {
  __$CreateSiteTypeRequestCopyWithImpl(this._self, this._then);

  final _CreateSiteTypeRequest _self;
  final $Res Function(_CreateSiteTypeRequest) _then;

/// Create a copy of CreateSiteTypeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_CreateSiteTypeRequest(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
