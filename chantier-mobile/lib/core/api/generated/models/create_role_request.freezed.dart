// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_role_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateRoleRequest {

/// Nom unique ; il ne pourra plus être changé.
 String get name;/// Permissions `Ressource.Action` données au rôle.
 List<String> get permissions;/// Description facultative.
 String? get description;
/// Create a copy of CreateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateRoleRequestCopyWith<CreateRoleRequest> get copyWith => _$CreateRoleRequestCopyWithImpl<CreateRoleRequest>(this as CreateRoleRequest, _$identity);

  /// Serializes this CreateRoleRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateRoleRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.permissions, permissions)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(permissions),description);

@override
String toString() {
  return 'CreateRoleRequest(name: $name, permissions: $permissions, description: $description)';
}


}

/// @nodoc
abstract mixin class $CreateRoleRequestCopyWith<$Res>  {
  factory $CreateRoleRequestCopyWith(CreateRoleRequest value, $Res Function(CreateRoleRequest) _then) = _$CreateRoleRequestCopyWithImpl;
@useResult
$Res call({
 String name, List<String> permissions, String? description
});



}
/// @nodoc
class _$CreateRoleRequestCopyWithImpl<$Res>
    implements $CreateRoleRequestCopyWith<$Res> {
  _$CreateRoleRequestCopyWithImpl(this._self, this._then);

  final CreateRoleRequest _self;
  final $Res Function(CreateRoleRequest) _then;

/// Create a copy of CreateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? permissions = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateRoleRequest implements CreateRoleRequest {
  const _CreateRoleRequest({required this.name, required final  List<String> permissions, this.description}): _permissions = permissions;
  factory _CreateRoleRequest.fromJson(Map<String, dynamic> json) => _$CreateRoleRequestFromJson(json);

/// Nom unique ; il ne pourra plus être changé.
@override final  String name;
/// Permissions `Ressource.Action` données au rôle.
 final  List<String> _permissions;
/// Permissions `Ressource.Action` données au rôle.
@override List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}

/// Description facultative.
@override final  String? description;

/// Create a copy of CreateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateRoleRequestCopyWith<_CreateRoleRequest> get copyWith => __$CreateRoleRequestCopyWithImpl<_CreateRoleRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateRoleRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateRoleRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._permissions, _permissions)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_permissions),description);

@override
String toString() {
  return 'CreateRoleRequest(name: $name, permissions: $permissions, description: $description)';
}


}

/// @nodoc
abstract mixin class _$CreateRoleRequestCopyWith<$Res> implements $CreateRoleRequestCopyWith<$Res> {
  factory _$CreateRoleRequestCopyWith(_CreateRoleRequest value, $Res Function(_CreateRoleRequest) _then) = __$CreateRoleRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, List<String> permissions, String? description
});



}
/// @nodoc
class __$CreateRoleRequestCopyWithImpl<$Res>
    implements _$CreateRoleRequestCopyWith<$Res> {
  __$CreateRoleRequestCopyWithImpl(this._self, this._then);

  final _CreateRoleRequest _self;
  final $Res Function(_CreateRoleRequest) _then;

/// Create a copy of CreateRoleRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? permissions = null,Object? description = freezed,}) {
  return _then(_CreateRoleRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
