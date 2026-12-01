// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_task_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkTaskHistory {

 WorkTaskStatus? get fromStatus; WorkTaskStatus get toStatus; int? get progress; String? get reason; String? get byName; DateTime get at;
/// Create a copy of WorkTaskHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkTaskHistoryCopyWith<WorkTaskHistory> get copyWith => _$WorkTaskHistoryCopyWithImpl<WorkTaskHistory>(this as WorkTaskHistory, _$identity);

  /// Serializes this WorkTaskHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkTaskHistory&&(identical(other.fromStatus, fromStatus) || other.fromStatus == fromStatus)&&(identical(other.toStatus, toStatus) || other.toStatus == toStatus)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromStatus,toStatus,progress,reason,byName,at);

@override
String toString() {
  return 'WorkTaskHistory(fromStatus: $fromStatus, toStatus: $toStatus, progress: $progress, reason: $reason, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class $WorkTaskHistoryCopyWith<$Res>  {
  factory $WorkTaskHistoryCopyWith(WorkTaskHistory value, $Res Function(WorkTaskHistory) _then) = _$WorkTaskHistoryCopyWithImpl;
@useResult
$Res call({
 WorkTaskStatus? fromStatus, WorkTaskStatus toStatus, int? progress, String? reason, String? byName, DateTime at
});



}
/// @nodoc
class _$WorkTaskHistoryCopyWithImpl<$Res>
    implements $WorkTaskHistoryCopyWith<$Res> {
  _$WorkTaskHistoryCopyWithImpl(this._self, this._then);

  final WorkTaskHistory _self;
  final $Res Function(WorkTaskHistory) _then;

/// Create a copy of WorkTaskHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromStatus = freezed,Object? toStatus = null,Object? progress = freezed,Object? reason = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_self.copyWith(
fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkTaskHistory implements WorkTaskHistory {
  const _WorkTaskHistory({required this.fromStatus, required this.toStatus, required this.progress, required this.reason, required this.byName, required this.at});
  factory _WorkTaskHistory.fromJson(Map<String, dynamic> json) => _$WorkTaskHistoryFromJson(json);

@override final  WorkTaskStatus? fromStatus;
@override final  WorkTaskStatus toStatus;
@override final  int? progress;
@override final  String? reason;
@override final  String? byName;
@override final  DateTime at;

/// Create a copy of WorkTaskHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkTaskHistoryCopyWith<_WorkTaskHistory> get copyWith => __$WorkTaskHistoryCopyWithImpl<_WorkTaskHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkTaskHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkTaskHistory&&(identical(other.fromStatus, fromStatus) || other.fromStatus == fromStatus)&&(identical(other.toStatus, toStatus) || other.toStatus == toStatus)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.byName, byName) || other.byName == byName)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromStatus,toStatus,progress,reason,byName,at);

@override
String toString() {
  return 'WorkTaskHistory(fromStatus: $fromStatus, toStatus: $toStatus, progress: $progress, reason: $reason, byName: $byName, at: $at)';
}


}

/// @nodoc
abstract mixin class _$WorkTaskHistoryCopyWith<$Res> implements $WorkTaskHistoryCopyWith<$Res> {
  factory _$WorkTaskHistoryCopyWith(_WorkTaskHistory value, $Res Function(_WorkTaskHistory) _then) = __$WorkTaskHistoryCopyWithImpl;
@override @useResult
$Res call({
 WorkTaskStatus? fromStatus, WorkTaskStatus toStatus, int? progress, String? reason, String? byName, DateTime at
});



}
/// @nodoc
class __$WorkTaskHistoryCopyWithImpl<$Res>
    implements _$WorkTaskHistoryCopyWith<$Res> {
  __$WorkTaskHistoryCopyWithImpl(this._self, this._then);

  final _WorkTaskHistory _self;
  final $Res Function(_WorkTaskHistory) _then;

/// Create a copy of WorkTaskHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromStatus = freezed,Object? toStatus = null,Object? progress = freezed,Object? reason = freezed,Object? byName = freezed,Object? at = null,}) {
  return _then(_WorkTaskHistory(
fromStatus: freezed == fromStatus ? _self.fromStatus : fromStatus // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus?,toStatus: null == toStatus ? _self.toStatus : toStatus // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int?,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,byName: freezed == byName ? _self.byName : byName // ignore: cast_nullable_to_non_nullable
as String?,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
