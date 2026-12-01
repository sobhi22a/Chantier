// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_payment_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskPaymentBody {

/// Tâche.
 String get taskId;/// Prix d'une unité en DZD pour cette tâche.
 double get unitPrice;/// Part du salaire de la tâche à payer sur cette fiche, en %.
 int get percent;/// Avancement de la tâche, en % ; absent : inchangé.
 int? get progress;
/// Create a copy of TaskPaymentBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskPaymentBodyCopyWith<TaskPaymentBody> get copyWith => _$TaskPaymentBodyCopyWithImpl<TaskPaymentBody>(this as TaskPaymentBody, _$identity);

  /// Serializes this TaskPaymentBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskPaymentBody&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,unitPrice,percent,progress);

@override
String toString() {
  return 'TaskPaymentBody(taskId: $taskId, unitPrice: $unitPrice, percent: $percent, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $TaskPaymentBodyCopyWith<$Res>  {
  factory $TaskPaymentBodyCopyWith(TaskPaymentBody value, $Res Function(TaskPaymentBody) _then) = _$TaskPaymentBodyCopyWithImpl;
@useResult
$Res call({
 String taskId, double unitPrice, int percent, int? progress
});



}
/// @nodoc
class _$TaskPaymentBodyCopyWithImpl<$Res>
    implements $TaskPaymentBodyCopyWith<$Res> {
  _$TaskPaymentBodyCopyWithImpl(this._self, this._then);

  final TaskPaymentBody _self;
  final $Res Function(TaskPaymentBody) _then;

/// Create a copy of TaskPaymentBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? unitPrice = null,Object? percent = null,Object? progress = freezed,}) {
  return _then(_self.copyWith(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TaskPaymentBody implements TaskPaymentBody {
  const _TaskPaymentBody({required this.taskId, required this.unitPrice, required this.percent, this.progress});
  factory _TaskPaymentBody.fromJson(Map<String, dynamic> json) => _$TaskPaymentBodyFromJson(json);

/// Tâche.
@override final  String taskId;
/// Prix d'une unité en DZD pour cette tâche.
@override final  double unitPrice;
/// Part du salaire de la tâche à payer sur cette fiche, en %.
@override final  int percent;
/// Avancement de la tâche, en % ; absent : inchangé.
@override final  int? progress;

/// Create a copy of TaskPaymentBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskPaymentBodyCopyWith<_TaskPaymentBody> get copyWith => __$TaskPaymentBodyCopyWithImpl<_TaskPaymentBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskPaymentBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskPaymentBody&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,unitPrice,percent,progress);

@override
String toString() {
  return 'TaskPaymentBody(taskId: $taskId, unitPrice: $unitPrice, percent: $percent, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$TaskPaymentBodyCopyWith<$Res> implements $TaskPaymentBodyCopyWith<$Res> {
  factory _$TaskPaymentBodyCopyWith(_TaskPaymentBody value, $Res Function(_TaskPaymentBody) _then) = __$TaskPaymentBodyCopyWithImpl;
@override @useResult
$Res call({
 String taskId, double unitPrice, int percent, int? progress
});



}
/// @nodoc
class __$TaskPaymentBodyCopyWithImpl<$Res>
    implements _$TaskPaymentBodyCopyWith<$Res> {
  __$TaskPaymentBodyCopyWithImpl(this._self, this._then);

  final _TaskPaymentBody _self;
  final $Res Function(_TaskPaymentBody) _then;

/// Create a copy of TaskPaymentBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? unitPrice = null,Object? percent = null,Object? progress = freezed,}) {
  return _then(_TaskPaymentBody(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,progress: freezed == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
