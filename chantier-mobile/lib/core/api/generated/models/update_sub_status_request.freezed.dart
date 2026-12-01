// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_sub_status_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateSubStatusRequest {

/// Version lue avec le sous-statut.
 String get version; String get nameFr;/// `gray blue cyan teal green yellow orange red grape violet`.
 String get color; String? get nameAr;/// Ordre d'affichage (0 à 999).
 int? get sortOrder;
/// Create a copy of UpdateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateSubStatusRequestCopyWith<UpdateSubStatusRequest> get copyWith => _$UpdateSubStatusRequestCopyWithImpl<UpdateSubStatusRequest>(this as UpdateSubStatusRequest, _$identity);

  /// Serializes this UpdateSubStatusRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateSubStatusRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,color,nameAr,sortOrder);

@override
String toString() {
  return 'UpdateSubStatusRequest(version: $version, nameFr: $nameFr, color: $color, nameAr: $nameAr, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $UpdateSubStatusRequestCopyWith<$Res>  {
  factory $UpdateSubStatusRequestCopyWith(UpdateSubStatusRequest value, $Res Function(UpdateSubStatusRequest) _then) = _$UpdateSubStatusRequestCopyWithImpl;
@useResult
$Res call({
 String version, String nameFr, String color, String? nameAr, int? sortOrder
});



}
/// @nodoc
class _$UpdateSubStatusRequestCopyWithImpl<$Res>
    implements $UpdateSubStatusRequestCopyWith<$Res> {
  _$UpdateSubStatusRequestCopyWithImpl(this._self, this._then);

  final UpdateSubStatusRequest _self;
  final $Res Function(UpdateSubStatusRequest) _then;

/// Create a copy of UpdateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? nameFr = null,Object? color = null,Object? nameAr = freezed,Object? sortOrder = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateSubStatusRequest implements UpdateSubStatusRequest {
  const _UpdateSubStatusRequest({required this.version, required this.nameFr, required this.color, this.nameAr, this.sortOrder});
  factory _UpdateSubStatusRequest.fromJson(Map<String, dynamic> json) => _$UpdateSubStatusRequestFromJson(json);

/// Version lue avec le sous-statut.
@override final  String version;
@override final  String nameFr;
/// `gray blue cyan teal green yellow orange red grape violet`.
@override final  String color;
@override final  String? nameAr;
/// Ordre d'affichage (0 à 999).
@override final  int? sortOrder;

/// Create a copy of UpdateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateSubStatusRequestCopyWith<_UpdateSubStatusRequest> get copyWith => __$UpdateSubStatusRequestCopyWithImpl<_UpdateSubStatusRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateSubStatusRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateSubStatusRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.color, color) || other.color == color)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,nameFr,color,nameAr,sortOrder);

@override
String toString() {
  return 'UpdateSubStatusRequest(version: $version, nameFr: $nameFr, color: $color, nameAr: $nameAr, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$UpdateSubStatusRequestCopyWith<$Res> implements $UpdateSubStatusRequestCopyWith<$Res> {
  factory _$UpdateSubStatusRequestCopyWith(_UpdateSubStatusRequest value, $Res Function(_UpdateSubStatusRequest) _then) = __$UpdateSubStatusRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String nameFr, String color, String? nameAr, int? sortOrder
});



}
/// @nodoc
class __$UpdateSubStatusRequestCopyWithImpl<$Res>
    implements _$UpdateSubStatusRequestCopyWith<$Res> {
  __$UpdateSubStatusRequestCopyWithImpl(this._self, this._then);

  final _UpdateSubStatusRequest _self;
  final $Res Function(_UpdateSubStatusRequest) _then;

/// Create a copy of UpdateSubStatusRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? nameFr = null,Object? color = null,Object? nameAr = freezed,Object? sortOrder = freezed,}) {
  return _then(_UpdateSubStatusRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,sortOrder: freezed == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
