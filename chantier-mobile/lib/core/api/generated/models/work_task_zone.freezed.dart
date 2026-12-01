// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_task_zone.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkTaskZone {

 String get zoneId; String get block; double? get elevation; String? get roomType; int? get roomNumber; String? get roomLabel;/// Superficie de la zone en m².
 double? get area;
/// Create a copy of WorkTaskZone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkTaskZoneCopyWith<WorkTaskZone> get copyWith => _$WorkTaskZoneCopyWithImpl<WorkTaskZone>(this as WorkTaskZone, _$identity);

  /// Serializes this WorkTaskZone to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkTaskZone&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.block, block) || other.block == block)&&(identical(other.elevation, elevation) || other.elevation == elevation)&&(identical(other.roomType, roomType) || other.roomType == roomType)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.roomLabel, roomLabel) || other.roomLabel == roomLabel)&&(identical(other.area, area) || other.area == area));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,block,elevation,roomType,roomNumber,roomLabel,area);

@override
String toString() {
  return 'WorkTaskZone(zoneId: $zoneId, block: $block, elevation: $elevation, roomType: $roomType, roomNumber: $roomNumber, roomLabel: $roomLabel, area: $area)';
}


}

/// @nodoc
abstract mixin class $WorkTaskZoneCopyWith<$Res>  {
  factory $WorkTaskZoneCopyWith(WorkTaskZone value, $Res Function(WorkTaskZone) _then) = _$WorkTaskZoneCopyWithImpl;
@useResult
$Res call({
 String zoneId, String block, double? elevation, String? roomType, int? roomNumber, String? roomLabel, double? area
});



}
/// @nodoc
class _$WorkTaskZoneCopyWithImpl<$Res>
    implements $WorkTaskZoneCopyWith<$Res> {
  _$WorkTaskZoneCopyWithImpl(this._self, this._then);

  final WorkTaskZone _self;
  final $Res Function(WorkTaskZone) _then;

/// Create a copy of WorkTaskZone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zoneId = null,Object? block = null,Object? elevation = freezed,Object? roomType = freezed,Object? roomNumber = freezed,Object? roomLabel = freezed,Object? area = freezed,}) {
  return _then(_self.copyWith(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,block: null == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String,elevation: freezed == elevation ? _self.elevation : elevation // ignore: cast_nullable_to_non_nullable
as double?,roomType: freezed == roomType ? _self.roomType : roomType // ignore: cast_nullable_to_non_nullable
as String?,roomNumber: freezed == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as int?,roomLabel: freezed == roomLabel ? _self.roomLabel : roomLabel // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkTaskZone implements WorkTaskZone {
  const _WorkTaskZone({required this.zoneId, required this.block, required this.elevation, required this.roomType, required this.roomNumber, required this.roomLabel, required this.area});
  factory _WorkTaskZone.fromJson(Map<String, dynamic> json) => _$WorkTaskZoneFromJson(json);

@override final  String zoneId;
@override final  String block;
@override final  double? elevation;
@override final  String? roomType;
@override final  int? roomNumber;
@override final  String? roomLabel;
/// Superficie de la zone en m².
@override final  double? area;

/// Create a copy of WorkTaskZone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkTaskZoneCopyWith<_WorkTaskZone> get copyWith => __$WorkTaskZoneCopyWithImpl<_WorkTaskZone>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkTaskZoneToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkTaskZone&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.block, block) || other.block == block)&&(identical(other.elevation, elevation) || other.elevation == elevation)&&(identical(other.roomType, roomType) || other.roomType == roomType)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.roomLabel, roomLabel) || other.roomLabel == roomLabel)&&(identical(other.area, area) || other.area == area));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,block,elevation,roomType,roomNumber,roomLabel,area);

@override
String toString() {
  return 'WorkTaskZone(zoneId: $zoneId, block: $block, elevation: $elevation, roomType: $roomType, roomNumber: $roomNumber, roomLabel: $roomLabel, area: $area)';
}


}

/// @nodoc
abstract mixin class _$WorkTaskZoneCopyWith<$Res> implements $WorkTaskZoneCopyWith<$Res> {
  factory _$WorkTaskZoneCopyWith(_WorkTaskZone value, $Res Function(_WorkTaskZone) _then) = __$WorkTaskZoneCopyWithImpl;
@override @useResult
$Res call({
 String zoneId, String block, double? elevation, String? roomType, int? roomNumber, String? roomLabel, double? area
});



}
/// @nodoc
class __$WorkTaskZoneCopyWithImpl<$Res>
    implements _$WorkTaskZoneCopyWith<$Res> {
  __$WorkTaskZoneCopyWithImpl(this._self, this._then);

  final _WorkTaskZone _self;
  final $Res Function(_WorkTaskZone) _then;

/// Create a copy of WorkTaskZone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zoneId = null,Object? block = null,Object? elevation = freezed,Object? roomType = freezed,Object? roomNumber = freezed,Object? roomLabel = freezed,Object? area = freezed,}) {
  return _then(_WorkTaskZone(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,block: null == block ? _self.block : block // ignore: cast_nullable_to_non_nullable
as String,elevation: freezed == elevation ? _self.elevation : elevation // ignore: cast_nullable_to_non_nullable
as double?,roomType: freezed == roomType ? _self.roomType : roomType // ignore: cast_nullable_to_non_nullable
as String?,roomNumber: freezed == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as int?,roomLabel: freezed == roomLabel ? _self.roomLabel : roomLabel // ignore: cast_nullable_to_non_nullable
as String?,area: freezed == area ? _self.area : area // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
