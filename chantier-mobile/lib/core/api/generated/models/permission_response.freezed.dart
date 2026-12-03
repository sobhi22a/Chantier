// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'permission_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PermissionResponse {

 String get code; String get resource; String get action;/// Réservée au rôle Admin : ne peut être donnée à aucun autre.
 bool get reservedToAdmin;/// Réservée au rôle Direction (et Admin) : ne peut être donnée à aucun autre rôle.
 bool get reservedToDirection;
/// Create a copy of PermissionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PermissionResponseCopyWith<PermissionResponse> get copyWith => _$PermissionResponseCopyWithImpl<PermissionResponse>(this as PermissionResponse, _$identity);

  /// Serializes this PermissionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionResponse&&(identical(other.code, code) || other.code == code)&&(identical(other.resource, resource) || other.resource == resource)&&(identical(other.action, action) || other.action == action)&&(identical(other.reservedToAdmin, reservedToAdmin) || other.reservedToAdmin == reservedToAdmin)&&(identical(other.reservedToDirection, reservedToDirection) || other.reservedToDirection == reservedToDirection));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,resource,action,reservedToAdmin,reservedToDirection);

@override
String toString() {
  return 'PermissionResponse(code: $code, resource: $resource, action: $action, reservedToAdmin: $reservedToAdmin, reservedToDirection: $reservedToDirection)';
}


}

/// @nodoc
abstract mixin class $PermissionResponseCopyWith<$Res>  {
  factory $PermissionResponseCopyWith(PermissionResponse value, $Res Function(PermissionResponse) _then) = _$PermissionResponseCopyWithImpl;
@useResult
$Res call({
 String code, String resource, String action, bool reservedToAdmin, bool reservedToDirection
});



}
/// @nodoc
class _$PermissionResponseCopyWithImpl<$Res>
    implements $PermissionResponseCopyWith<$Res> {
  _$PermissionResponseCopyWithImpl(this._self, this._then);

  final PermissionResponse _self;
  final $Res Function(PermissionResponse) _then;

/// Create a copy of PermissionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? resource = null,Object? action = null,Object? reservedToAdmin = null,Object? reservedToDirection = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,resource: null == resource ? _self.resource : resource // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,reservedToAdmin: null == reservedToAdmin ? _self.reservedToAdmin : reservedToAdmin // ignore: cast_nullable_to_non_nullable
as bool,reservedToDirection: null == reservedToDirection ? _self.reservedToDirection : reservedToDirection // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PermissionResponse implements PermissionResponse {
  const _PermissionResponse({required this.code, required this.resource, required this.action, required this.reservedToAdmin, required this.reservedToDirection});
  factory _PermissionResponse.fromJson(Map<String, dynamic> json) => _$PermissionResponseFromJson(json);

@override final  String code;
@override final  String resource;
@override final  String action;
/// Réservée au rôle Admin : ne peut être donnée à aucun autre.
@override final  bool reservedToAdmin;
/// Réservée au rôle Direction (et Admin) : ne peut être donnée à aucun autre rôle.
@override final  bool reservedToDirection;

/// Create a copy of PermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PermissionResponseCopyWith<_PermissionResponse> get copyWith => __$PermissionResponseCopyWithImpl<_PermissionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PermissionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PermissionResponse&&(identical(other.code, code) || other.code == code)&&(identical(other.resource, resource) || other.resource == resource)&&(identical(other.action, action) || other.action == action)&&(identical(other.reservedToAdmin, reservedToAdmin) || other.reservedToAdmin == reservedToAdmin)&&(identical(other.reservedToDirection, reservedToDirection) || other.reservedToDirection == reservedToDirection));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,resource,action,reservedToAdmin,reservedToDirection);

@override
String toString() {
  return 'PermissionResponse(code: $code, resource: $resource, action: $action, reservedToAdmin: $reservedToAdmin, reservedToDirection: $reservedToDirection)';
}


}

/// @nodoc
abstract mixin class _$PermissionResponseCopyWith<$Res> implements $PermissionResponseCopyWith<$Res> {
  factory _$PermissionResponseCopyWith(_PermissionResponse value, $Res Function(_PermissionResponse) _then) = __$PermissionResponseCopyWithImpl;
@override @useResult
$Res call({
 String code, String resource, String action, bool reservedToAdmin, bool reservedToDirection
});



}
/// @nodoc
class __$PermissionResponseCopyWithImpl<$Res>
    implements _$PermissionResponseCopyWith<$Res> {
  __$PermissionResponseCopyWithImpl(this._self, this._then);

  final _PermissionResponse _self;
  final $Res Function(_PermissionResponse) _then;

/// Create a copy of PermissionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? resource = null,Object? action = null,Object? reservedToAdmin = null,Object? reservedToDirection = null,}) {
  return _then(_PermissionResponse(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,resource: null == resource ? _self.resource : resource // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,reservedToAdmin: null == reservedToAdmin ? _self.reservedToAdmin : reservedToAdmin // ignore: cast_nullable_to_non_nullable
as bool,reservedToDirection: null == reservedToDirection ? _self.reservedToDirection : reservedToDirection // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
