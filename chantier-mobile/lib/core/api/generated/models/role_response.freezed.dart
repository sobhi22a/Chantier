// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'role_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RoleResponse {

 String get id; String get name; String? get description;/// Rôle fixe fourni par l'application.
 bool get isSystem;/// Droits non modifiables (administrateur).
 bool get isLocked;/// Nombre de comptes qui ont ce rôle.
 int get userCount; List<String> get permissions; String get version;
/// Create a copy of RoleResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoleResponseCopyWith<RoleResponse> get copyWith => _$RoleResponseCopyWithImpl<RoleResponse>(this as RoleResponse, _$identity);

  /// Serializes this RoleResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoleResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.userCount, userCount) || other.userCount == userCount)&&const DeepCollectionEquality().equals(other.permissions, permissions)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,isSystem,isLocked,userCount,const DeepCollectionEquality().hash(permissions),version);

@override
String toString() {
  return 'RoleResponse(id: $id, name: $name, description: $description, isSystem: $isSystem, isLocked: $isLocked, userCount: $userCount, permissions: $permissions, version: $version)';
}


}

/// @nodoc
abstract mixin class $RoleResponseCopyWith<$Res>  {
  factory $RoleResponseCopyWith(RoleResponse value, $Res Function(RoleResponse) _then) = _$RoleResponseCopyWithImpl;
@useResult
$Res call({
 String id, String name, String? description, bool isSystem, bool isLocked, int userCount, List<String> permissions, String version
});



}
/// @nodoc
class _$RoleResponseCopyWithImpl<$Res>
    implements $RoleResponseCopyWith<$Res> {
  _$RoleResponseCopyWithImpl(this._self, this._then);

  final RoleResponse _self;
  final $Res Function(RoleResponse) _then;

/// Create a copy of RoleResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? isSystem = null,Object? isLocked = null,Object? userCount = null,Object? permissions = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,userCount: null == userCount ? _self.userCount : userCount // ignore: cast_nullable_to_non_nullable
as int,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RoleResponse implements RoleResponse {
  const _RoleResponse({required this.id, required this.name, required this.description, required this.isSystem, required this.isLocked, required this.userCount, required final  List<String> permissions, required this.version}): _permissions = permissions;
  factory _RoleResponse.fromJson(Map<String, dynamic> json) => _$RoleResponseFromJson(json);

@override final  String id;
@override final  String name;
@override final  String? description;
/// Rôle fixe fourni par l'application.
@override final  bool isSystem;
/// Droits non modifiables (administrateur).
@override final  bool isLocked;
/// Nombre de comptes qui ont ce rôle.
@override final  int userCount;
 final  List<String> _permissions;
@override List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}

@override final  String version;

/// Create a copy of RoleResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoleResponseCopyWith<_RoleResponse> get copyWith => __$RoleResponseCopyWithImpl<_RoleResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoleResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoleResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.userCount, userCount) || other.userCount == userCount)&&const DeepCollectionEquality().equals(other._permissions, _permissions)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,description,isSystem,isLocked,userCount,const DeepCollectionEquality().hash(_permissions),version);

@override
String toString() {
  return 'RoleResponse(id: $id, name: $name, description: $description, isSystem: $isSystem, isLocked: $isLocked, userCount: $userCount, permissions: $permissions, version: $version)';
}


}

/// @nodoc
abstract mixin class _$RoleResponseCopyWith<$Res> implements $RoleResponseCopyWith<$Res> {
  factory _$RoleResponseCopyWith(_RoleResponse value, $Res Function(_RoleResponse) _then) = __$RoleResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String? description, bool isSystem, bool isLocked, int userCount, List<String> permissions, String version
});



}
/// @nodoc
class __$RoleResponseCopyWithImpl<$Res>
    implements _$RoleResponseCopyWith<$Res> {
  __$RoleResponseCopyWithImpl(this._self, this._then);

  final _RoleResponse _self;
  final $Res Function(_RoleResponse) _then;

/// Create a copy of RoleResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? isSystem = null,Object? isLocked = null,Object? userCount = null,Object? permissions = null,Object? version = null,}) {
  return _then(_RoleResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,userCount: null == userCount ? _self.userCount : userCount // ignore: cast_nullable_to_non_nullable
as int,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
