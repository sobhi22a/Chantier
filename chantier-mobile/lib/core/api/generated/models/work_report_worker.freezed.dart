// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_report_worker.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkReportWorker {

 String get tierId; String get fullName; int get taskCount; int get zoneCount; List<WorkReportLine> get lines; List<Quantity> get totals;
/// Create a copy of WorkReportWorker
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkReportWorkerCopyWith<WorkReportWorker> get copyWith => _$WorkReportWorkerCopyWithImpl<WorkReportWorker>(this as WorkReportWorker, _$identity);

  /// Serializes this WorkReportWorker to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkReportWorker&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.zoneCount, zoneCount) || other.zoneCount == zoneCount)&&const DeepCollectionEquality().equals(other.lines, lines)&&const DeepCollectionEquality().equals(other.totals, totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,taskCount,zoneCount,const DeepCollectionEquality().hash(lines),const DeepCollectionEquality().hash(totals));

@override
String toString() {
  return 'WorkReportWorker(tierId: $tierId, fullName: $fullName, taskCount: $taskCount, zoneCount: $zoneCount, lines: $lines, totals: $totals)';
}


}

/// @nodoc
abstract mixin class $WorkReportWorkerCopyWith<$Res>  {
  factory $WorkReportWorkerCopyWith(WorkReportWorker value, $Res Function(WorkReportWorker) _then) = _$WorkReportWorkerCopyWithImpl;
@useResult
$Res call({
 String tierId, String fullName, int taskCount, int zoneCount, List<WorkReportLine> lines, List<Quantity> totals
});



}
/// @nodoc
class _$WorkReportWorkerCopyWithImpl<$Res>
    implements $WorkReportWorkerCopyWith<$Res> {
  _$WorkReportWorkerCopyWithImpl(this._self, this._then);

  final WorkReportWorker _self;
  final $Res Function(WorkReportWorker) _then;

/// Create a copy of WorkReportWorker
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? fullName = null,Object? taskCount = null,Object? zoneCount = null,Object? lines = null,Object? totals = null,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,zoneCount: null == zoneCount ? _self.zoneCount : zoneCount // ignore: cast_nullable_to_non_nullable
as int,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<WorkReportLine>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as List<Quantity>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkReportWorker implements WorkReportWorker {
  const _WorkReportWorker({required this.tierId, required this.fullName, required this.taskCount, required this.zoneCount, required final  List<WorkReportLine> lines, required final  List<Quantity> totals}): _lines = lines,_totals = totals;
  factory _WorkReportWorker.fromJson(Map<String, dynamic> json) => _$WorkReportWorkerFromJson(json);

@override final  String tierId;
@override final  String fullName;
@override final  int taskCount;
@override final  int zoneCount;
 final  List<WorkReportLine> _lines;
@override List<WorkReportLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

 final  List<Quantity> _totals;
@override List<Quantity> get totals {
  if (_totals is EqualUnmodifiableListView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totals);
}


/// Create a copy of WorkReportWorker
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkReportWorkerCopyWith<_WorkReportWorker> get copyWith => __$WorkReportWorkerCopyWithImpl<_WorkReportWorker>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkReportWorkerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkReportWorker&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.zoneCount, zoneCount) || other.zoneCount == zoneCount)&&const DeepCollectionEquality().equals(other._lines, _lines)&&const DeepCollectionEquality().equals(other._totals, _totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,taskCount,zoneCount,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_totals));

@override
String toString() {
  return 'WorkReportWorker(tierId: $tierId, fullName: $fullName, taskCount: $taskCount, zoneCount: $zoneCount, lines: $lines, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$WorkReportWorkerCopyWith<$Res> implements $WorkReportWorkerCopyWith<$Res> {
  factory _$WorkReportWorkerCopyWith(_WorkReportWorker value, $Res Function(_WorkReportWorker) _then) = __$WorkReportWorkerCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String fullName, int taskCount, int zoneCount, List<WorkReportLine> lines, List<Quantity> totals
});



}
/// @nodoc
class __$WorkReportWorkerCopyWithImpl<$Res>
    implements _$WorkReportWorkerCopyWith<$Res> {
  __$WorkReportWorkerCopyWithImpl(this._self, this._then);

  final _WorkReportWorker _self;
  final $Res Function(_WorkReportWorker) _then;

/// Create a copy of WorkReportWorker
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? fullName = null,Object? taskCount = null,Object? zoneCount = null,Object? lines = null,Object? totals = null,}) {
  return _then(_WorkReportWorker(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,zoneCount: null == zoneCount ? _self.zoneCount : zoneCount // ignore: cast_nullable_to_non_nullable
as int,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<WorkReportLine>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as List<Quantity>,
  ));
}


}

// dart format on
