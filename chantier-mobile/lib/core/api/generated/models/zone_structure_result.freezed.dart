// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'zone_structure_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ZoneStructureResult {

 List<ZoneResponse> get zones; bool get created;
/// Create a copy of ZoneStructureResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneStructureResultCopyWith<ZoneStructureResult> get copyWith => _$ZoneStructureResultCopyWithImpl<ZoneStructureResult>(this as ZoneStructureResult, _$identity);

  /// Serializes this ZoneStructureResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ZoneStructureResult&&const DeepCollectionEquality().equals(other.zones, zones)&&(identical(other.created, created) || other.created == created));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(zones),created);

@override
String toString() {
  return 'ZoneStructureResult(zones: $zones, created: $created)';
}


}

/// @nodoc
abstract mixin class $ZoneStructureResultCopyWith<$Res>  {
  factory $ZoneStructureResultCopyWith(ZoneStructureResult value, $Res Function(ZoneStructureResult) _then) = _$ZoneStructureResultCopyWithImpl;
@useResult
$Res call({
 List<ZoneResponse> zones, bool created
});



}
/// @nodoc
class _$ZoneStructureResultCopyWithImpl<$Res>
    implements $ZoneStructureResultCopyWith<$Res> {
  _$ZoneStructureResultCopyWithImpl(this._self, this._then);

  final ZoneStructureResult _self;
  final $Res Function(ZoneStructureResult) _then;

/// Create a copy of ZoneStructureResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zones = null,Object? created = null,}) {
  return _then(_self.copyWith(
zones: null == zones ? _self.zones : zones // ignore: cast_nullable_to_non_nullable
as List<ZoneResponse>,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ZoneStructureResult implements ZoneStructureResult {
  const _ZoneStructureResult({required final  List<ZoneResponse> zones, required this.created}): _zones = zones;
  factory _ZoneStructureResult.fromJson(Map<String, dynamic> json) => _$ZoneStructureResultFromJson(json);

 final  List<ZoneResponse> _zones;
@override List<ZoneResponse> get zones {
  if (_zones is EqualUnmodifiableListView) return _zones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_zones);
}

@override final  bool created;

/// Create a copy of ZoneStructureResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ZoneStructureResultCopyWith<_ZoneStructureResult> get copyWith => __$ZoneStructureResultCopyWithImpl<_ZoneStructureResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ZoneStructureResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ZoneStructureResult&&const DeepCollectionEquality().equals(other._zones, _zones)&&(identical(other.created, created) || other.created == created));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_zones),created);

@override
String toString() {
  return 'ZoneStructureResult(zones: $zones, created: $created)';
}


}

/// @nodoc
abstract mixin class _$ZoneStructureResultCopyWith<$Res> implements $ZoneStructureResultCopyWith<$Res> {
  factory _$ZoneStructureResultCopyWith(_ZoneStructureResult value, $Res Function(_ZoneStructureResult) _then) = __$ZoneStructureResultCopyWithImpl;
@override @useResult
$Res call({
 List<ZoneResponse> zones, bool created
});



}
/// @nodoc
class __$ZoneStructureResultCopyWithImpl<$Res>
    implements _$ZoneStructureResultCopyWith<$Res> {
  __$ZoneStructureResultCopyWithImpl(this._self, this._then);

  final _ZoneStructureResult _self;
  final $Res Function(_ZoneStructureResult) _then;

/// Create a copy of ZoneStructureResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zones = null,Object? created = null,}) {
  return _then(_ZoneStructureResult(
zones: null == zones ? _self._zones : zones // ignore: cast_nullable_to_non_nullable
as List<ZoneResponse>,created: null == created ? _self.created : created // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
