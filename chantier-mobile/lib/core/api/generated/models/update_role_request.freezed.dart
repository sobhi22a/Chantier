// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_role_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateRoleRequest {

/// Version lue avec le rôle ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Liste complète des permissions du rôle.
 List<String> get permissions;/// Description facultative.
 String? get description;
/// Create a copy of UpdateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateRoleRequestCopyWith<UpdateRoleRequest> get copyWith => _$UpdateRoleRequestCopyWithImpl<UpdateRoleRequest>(this as UpdateRoleRequest, _$identity);

  /// Serializes this UpdateRoleRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateRoleRequest&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.permissions, permissions)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,const DeepCollectionEquality().hash(permissions),description);

@override
String toString() {
  return 'UpdateRoleRequest(version: $version, permissions: $permissions, description: $description)';
}


}

/// @nodoc
abstract mixin class $UpdateRoleRequestCopyWith<$Res>  {
  factory $UpdateRoleRequestCopyWith(UpdateRoleRequest value, $Res Function(UpdateRoleRequest) _then) = _$UpdateRoleRequestCopyWithImpl;
@useResult
$Res call({
 String version, List<String> permissions, String? description
});



}
/// @nodoc
class _$UpdateRoleRequestCopyWithImpl<$Res>
    implements $UpdateRoleRequestCopyWith<$Res> {
  _$UpdateRoleRequestCopyWithImpl(this._self, this._then);

  final UpdateRoleRequest _self;
  final $Res Function(UpdateRoleRequest) _then;

/// Create a copy of UpdateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? permissions = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateRoleRequest implements UpdateRoleRequest {
  const _UpdateRoleRequest({required this.version, required final  List<String> permissions, this.description}): _permissions = permissions;
  factory _UpdateRoleRequest.fromJson(Map<String, dynamic> json) => _$UpdateRoleRequestFromJson(json);

/// Version lue avec le rôle ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Liste complète des permissions du rôle.
 final  List<String> _permissions;
/// Liste complète des permissions du rôle.
@override List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}

/// Description facultative.
@override final  String? description;

/// Create a copy of UpdateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateRoleRequestCopyWith<_UpdateRoleRequest> get copyWith => __$UpdateRoleRequestCopyWithImpl<_UpdateRoleRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateRoleRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateRoleRequest&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other._permissions, _permissions)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,const DeepCollectionEquality().hash(_permissions),description);

@override
String toString() {
  return 'UpdateRoleRequest(version: $version, permissions: $permissions, description: $description)';
}


}

/// @nodoc
abstract mixin class _$UpdateRoleRequestCopyWith<$Res> implements $UpdateRoleRequestCopyWith<$Res> {
  factory _$UpdateRoleRequestCopyWith(_UpdateRoleRequest value, $Res Function(_UpdateRoleRequest) _then) = __$UpdateRoleRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, List<String> permissions, String? description
});



}
/// @nodoc
class __$UpdateRoleRequestCopyWithImpl<$Res>
    implements _$UpdateRoleRequestCopyWith<$Res> {
  __$UpdateRoleRequestCopyWithImpl(this._self, this._then);

  final _UpdateRoleRequest _self;
  final $Res Function(_UpdateRoleRequest) _then;

/// Create a copy of UpdateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? permissions = null,Object? description = freezed,}) {
  return _then(_UpdateRoleRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
