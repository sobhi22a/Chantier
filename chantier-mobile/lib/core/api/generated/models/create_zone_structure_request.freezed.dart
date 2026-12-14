// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_zone_structure_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateZoneStructureRequest {

/// Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur).
 List<ZoneLevelRequest> get levels;/// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recrée rien.
 String? get clientId;/// Zone qui reçoit la structure ; sans elle, le bloc `block` la reçoit (il est créé s'il n'existe pas).
 String? get parentId;/// Bloc, obligatoire sans `parentId`.
 String? get block;
/// Create a copy of CreateZoneStructureRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateZoneStructureRequestCopyWith<CreateZoneStructureRequest> get copyWith => _$CreateZoneStructureRequestCopyWithImpl<CreateZoneStructureRequest>(this as CreateZoneStructureRequest, _$identity);

  /// Serializes this CreateZoneStructureRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateZoneStructureRequest&&const DeepCollectionEquality().equals(other.levels, levels)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.block, block) || other.block == block));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(levels),clientId,parentId,block);

@override
String toString() {
  return 'CreateZoneStructureRequest(levels: $levels, clientId: $clientId, parentId: $parentId, block: $block)';
}


}

/// @nodoc
abstract mixin class $CreateZoneStructureRequestCopyWith<$Res>  {
  factory $CreateZoneStructureRequestCopyWith(CreateZoneStructureRequest value, $Res Function(CreateZoneStructureRequest) _then) = _$CreateZoneStructureRequestCopyWithImpl;
@useResult
$Res call({
 List<ZoneLevelRequest> levels, String? clientId, String? parentId, String? block
});



}
/// @nodoc
class _$CreateZoneStructureRequestCopyWithImpl<$Res>
    implements $CreateZoneStructureRequestCopyWith<$Res> {
  _$CreateZoneStructureRequestCopyWithImpl(this._self, this._then);

  final CreateZoneStructureRequest _self;
  final $Res Function(CreateZoneStructureRequest) _then;

/// Create a copy of CreateZoneStructureRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? levels = null,Object? clientId = freezed,Object? parentId = freezed,Object? block = freezed,}) {
  return _then(_self.copyWith(
levels: null == levels ? _self.levels : levels // ignore: cast_nullable_to_non_nullable
as List<ZoneLevelRequest>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,block: freezed == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateZoneStructureRequest implements CreateZoneStructureRequest {
  const _CreateZoneStructureRequest({required final  List<ZoneLevelRequest> levels, this.clientId, this.parentId, this.block}): _levels = levels;
  factory _CreateZoneStructureRequest.fromJson(Map<String, dynamic> json) => _$CreateZoneStructureRequestFromJson(json);

/// Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur).
 final  List<ZoneLevelRequest> _levels;
/// Niveaux à créer, du plus haut au plus bas (1 à 4 profondeurs ; des niveaux voisins peuvent partager une profondeur).
@override List<ZoneLevelRequest> get levels {
  if (_levels is EqualUnmodifiableListView) return _levels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_levels);
}

/// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recrée rien.
@override final  String? clientId;
/// Zone qui reçoit la structure ; sans elle, le bloc `block` la reçoit (il est créé s'il n'existe pas).
@override final  String? parentId;
/// Bloc, obligatoire sans `parentId`.
@override final  String? block;

/// Create a copy of CreateZoneStructureRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateZoneStructureRequestCopyWith<_CreateZoneStructureRequest> get copyWith => __$CreateZoneStructureRequestCopyWithImpl<_CreateZoneStructureRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateZoneStructureRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateZoneStructureRequest&&const DeepCollectionEquality().equals(other._levels, _levels)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.block, block) || other.block == block));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_levels),clientId,parentId,block);

@override
String toString() {
  return 'CreateZoneStructureRequest(levels: $levels, clientId: $clientId, parentId: $parentId, block: $block)';
}


}

/// @nodoc
abstract mixin class _$CreateZoneStructureRequestCopyWith<$Res> implements $CreateZoneStructureRequestCopyWith<$Res> {
  factory _$CreateZoneStructureRequestCopyWith(_CreateZoneStructureRequest value, $Res Function(_CreateZoneStructureRequest) _then) = __$CreateZoneStructureRequestCopyWithImpl;
@override @useResult
$Res call({
 List<ZoneLevelRequest> levels, String? clientId, String? parentId, String? block
});



}
/// @nodoc
class __$CreateZoneStructureRequestCopyWithImpl<$Res>
    implements _$CreateZoneStructureRequestCopyWith<$Res> {
  __$CreateZoneStructureRequestCopyWithImpl(this._self, this._then);

  final _CreateZoneStructureRequest _self;
  final $Res Function(_CreateZoneStructureRequest) _then;

/// Create a copy of CreateZoneStructureRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? levels = null,Object? clientId = freezed,Object? parentId = freezed,Object? block = freezed,}) {
  return _then(_CreateZoneStructureRequest(
levels: null == levels ? _self._levels : levels // ignore: cast_nullable_to_non_nullable
as List<ZoneLevelRequest>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,block: freezed == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
