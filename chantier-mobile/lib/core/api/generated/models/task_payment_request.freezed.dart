// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_payment_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskPaymentRequest {

/// Mois (`AAAA-MM`).
 String? get month;/// Tâches de la fiche.
 List<TaskPaymentBody>? get tasks;/// Version de la fiche du mois ; absente s'il n'y en a pas.
 String? get slipVersion;
/// Create a copy of TaskPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskPaymentRequestCopyWith<TaskPaymentRequest> get copyWith => _$TaskPaymentRequestCopyWithImpl<TaskPaymentRequest>(this as TaskPaymentRequest, _$identity);

  /// Serializes this TaskPaymentRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskPaymentRequest&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.tasks, tasks)&&(identical(other.slipVersion, slipVersion) || other.slipVersion == slipVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,const DeepCollectionEquality().hash(tasks),slipVersion);

@override
String toString() {
  return 'TaskPaymentRequest(month: $month, tasks: $tasks, slipVersion: $slipVersion)';
}


}

/// @nodoc
abstract mixin class $TaskPaymentRequestCopyWith<$Res>  {
  factory $TaskPaymentRequestCopyWith(TaskPaymentRequest value, $Res Function(TaskPaymentRequest) _then) = _$TaskPaymentRequestCopyWithImpl;
@useResult
$Res call({
 String? month, List<TaskPaymentBody>? tasks, String? slipVersion
});



}
/// @nodoc
class _$TaskPaymentRequestCopyWithImpl<$Res>
    implements $TaskPaymentRequestCopyWith<$Res> {
  _$TaskPaymentRequestCopyWithImpl(this._self, this._then);

  final TaskPaymentRequest _self;
  final $Res Function(TaskPaymentRequest) _then;

/// Create a copy of TaskPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = freezed,Object? tasks = freezed,Object? slipVersion = freezed,}) {
  return _then(_self.copyWith(
month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String?,tasks: freezed == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskPaymentBody>?,slipVersion: freezed == slipVersion ? _self.slipVersion : slipVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TaskPaymentRequest implements TaskPaymentRequest {
  const _TaskPaymentRequest({required this.month, required final  List<TaskPaymentBody>? tasks, this.slipVersion}): _tasks = tasks;
  factory _TaskPaymentRequest.fromJson(Map<String, dynamic> json) => _$TaskPaymentRequestFromJson(json);

/// Mois (`AAAA-MM`).
@override final  String? month;
/// Tâches de la fiche.
 final  List<TaskPaymentBody>? _tasks;
/// Tâches de la fiche.
@override List<TaskPaymentBody>? get tasks {
  final value = _tasks;
  if (value == null) return null;
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Version de la fiche du mois ; absente s'il n'y en a pas.
@override final  String? slipVersion;

/// Create a copy of TaskPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskPaymentRequestCopyWith<_TaskPaymentRequest> get copyWith => __$TaskPaymentRequestCopyWithImpl<_TaskPaymentRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskPaymentRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskPaymentRequest&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other._tasks, _tasks)&&(identical(other.slipVersion, slipVersion) || other.slipVersion == slipVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,const DeepCollectionEquality().hash(_tasks),slipVersion);

@override
String toString() {
  return 'TaskPaymentRequest(month: $month, tasks: $tasks, slipVersion: $slipVersion)';
}


}

/// @nodoc
abstract mixin class _$TaskPaymentRequestCopyWith<$Res> implements $TaskPaymentRequestCopyWith<$Res> {
  factory _$TaskPaymentRequestCopyWith(_TaskPaymentRequest value, $Res Function(_TaskPaymentRequest) _then) = __$TaskPaymentRequestCopyWithImpl;
@override @useResult
$Res call({
 String? month, List<TaskPaymentBody>? tasks, String? slipVersion
});



}
/// @nodoc
class __$TaskPaymentRequestCopyWithImpl<$Res>
    implements _$TaskPaymentRequestCopyWith<$Res> {
  __$TaskPaymentRequestCopyWithImpl(this._self, this._then);

  final _TaskPaymentRequest _self;
  final $Res Function(_TaskPaymentRequest) _then;

/// Create a copy of TaskPaymentRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = freezed,Object? tasks = freezed,Object? slipVersion = freezed,}) {
  return _then(_TaskPaymentRequest(
month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String?,tasks: freezed == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskPaymentBody>?,slipVersion: freezed == slipVersion ? _self.slipVersion : slipVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
