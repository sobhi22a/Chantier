// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'duplicate_zone_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DuplicateZoneRequest {

/// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recopie rien.
 String? get clientId;/// Nom de la copie d'un bloc (zone de premier niveau) ; ignoré pour une sous-zone, qui reste dans son bloc.
 String? get block;/// Nombre de copies d'une sous-zone, numérotées à la suite (1 par défaut, 50 au plus).
 int? get count;/// Cote en mètres de la copie (et de ses sous-zones qui avaient la même cote que l'original).
 double? get elevation;
/// Create a copy of DuplicateZoneRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DuplicateZoneRequestCopyWith<DuplicateZoneRequest> get copyWith => _$DuplicateZoneRequestCopyWithImpl<DuplicateZoneRequest>(this as DuplicateZoneRequest, _$identity);

  /// Serializes this DuplicateZoneRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DuplicateZoneRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.block, block) || other.block == block)&&(identical(other.count, count) || other.count == count)&&(identical(other.elevation, elevation) || other.elevation == elevation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,block,count,elevation);

@override
String toString() {
  return 'DuplicateZoneRequest(clientId: $clientId, block: $block, count: $count, elevation: $elevation)';
}


}

/// @nodoc
abstract mixin class $DuplicateZoneRequestCopyWith<$Res>  {
  factory $DuplicateZoneRequestCopyWith(DuplicateZoneRequest value, $Res Function(DuplicateZoneRequest) _then) = _$DuplicateZoneRequestCopyWithImpl;
@useResult
$Res call({
 String? clientId, String? block, int? count, double? elevation
});



}
/// @nodoc
class _$DuplicateZoneRequestCopyWithImpl<$Res>
    implements $DuplicateZoneRequestCopyWith<$Res> {
  _$DuplicateZoneRequestCopyWithImpl(this._self, this._then);

  final DuplicateZoneRequest _self;
  final $Res Function(DuplicateZoneRequest) _then;

/// Create a copy of DuplicateZoneRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientId = freezed,Object? block = freezed,Object? count = freezed,Object? elevation = freezed,}) {
  return _then(_self.copyWith(
clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,block: freezed == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,elevation: freezed == elevation ? _self.elevation : elevation // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _DuplicateZoneRequest implements DuplicateZoneRequest {
  const _DuplicateZoneRequest({this.clientId, this.block, this.count, this.elevation});
  factory _DuplicateZoneRequest.fromJson(Map<String, dynamic> json) => _$DuplicateZoneRequestFromJson(json);

/// Identifiant généré par le téléphone : un renvoi avec le même `clientId` ne recopie rien.
@override final  String? clientId;
/// Nom de la copie d'un bloc (zone de premier niveau) ; ignoré pour une sous-zone, qui reste dans son bloc.
@override final  String? block;
/// Nombre de copies d'une sous-zone, numérotées à la suite (1 par défaut, 50 au plus).
@override final  int? count;
/// Cote en mètres de la copie (et de ses sous-zones qui avaient la même cote que l'original).
@override final  double? elevation;

/// Create a copy of DuplicateZoneRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DuplicateZoneRequestCopyWith<_DuplicateZoneRequest> get copyWith => __$DuplicateZoneRequestCopyWithImpl<_DuplicateZoneRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DuplicateZoneRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DuplicateZoneRequest&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.block, block) || other.block == block)&&(identical(other.count, count) || other.count == count)&&(identical(other.elevation, elevation) || other.elevation == elevation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,clientId,block,count,elevation);

@override
String toString() {
  return 'DuplicateZoneRequest(clientId: $clientId, block: $block, count: $count, elevation: $elevation)';
}


}

/// @nodoc
abstract mixin class _$DuplicateZoneRequestCopyWith<$Res> implements $DuplicateZoneRequestCopyWith<$Res> {
  factory _$DuplicateZoneRequestCopyWith(_DuplicateZoneRequest value, $Res Function(_DuplicateZoneRequest) _then) = __$DuplicateZoneRequestCopyWithImpl;
@override @useResult
$Res call({
 String? clientId, String? block, int? count, double? elevation
});



}
/// @nodoc
class __$DuplicateZoneRequestCopyWithImpl<$Res>
    implements _$DuplicateZoneRequestCopyWith<$Res> {
  __$DuplicateZoneRequestCopyWithImpl(this._self, this._then);

  final _DuplicateZoneRequest _self;
  final $Res Function(_DuplicateZoneRequest) _then;

/// Create a copy of DuplicateZoneRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientId = freezed,Object? block = freezed,Object? count = freezed,Object? elevation = freezed,}) {
  return _then(_DuplicateZoneRequest(
clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,block: freezed == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,elevation: freezed == elevation ? _self.elevation : elevation // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
