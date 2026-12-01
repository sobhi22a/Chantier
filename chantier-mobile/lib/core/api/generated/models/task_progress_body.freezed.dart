// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_progress_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskProgressBody {

/// Pourcentage réalisé, de 0 à 100.
 int get progress;
/// Create a copy of TaskProgressBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskProgressBodyCopyWith<TaskProgressBody> get copyWith => _$TaskProgressBodyCopyWithImpl<TaskProgressBody>(this as TaskProgressBody, _$identity);

  /// Serializes this TaskProgressBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskProgressBody&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,progress);

@override
String toString() {
  return 'TaskProgressBody(progress: $progress)';
}


}

/// @nodoc
abstract mixin class $TaskProgressBodyCopyWith<$Res>  {
  factory $TaskProgressBodyCopyWith(TaskProgressBody value, $Res Function(TaskProgressBody) _then) = _$TaskProgressBodyCopyWithImpl;
@useResult
$Res call({
 int progress
});



}
/// @nodoc
class _$TaskProgressBodyCopyWithImpl<$Res>
    implements $TaskProgressBodyCopyWith<$Res> {
  _$TaskProgressBodyCopyWithImpl(this._self, this._then);

  final TaskProgressBody _self;
  final $Res Function(TaskProgressBody) _then;

/// Create a copy of TaskProgressBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? progress = null,}) {
  return _then(_self.copyWith(
progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TaskProgressBody implements TaskProgressBody {
  const _TaskProgressBody({required this.progress});
  factory _TaskProgressBody.fromJson(Map<String, dynamic> json) => _$TaskProgressBodyFromJson(json);

/// Pourcentage réalisé, de 0 à 100.
@override final  int progress;

/// Create a copy of TaskProgressBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskProgressBodyCopyWith<_TaskProgressBody> get copyWith => __$TaskProgressBodyCopyWithImpl<_TaskProgressBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskProgressBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskProgressBody&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,progress);

@override
String toString() {
  return 'TaskProgressBody(progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$TaskProgressBodyCopyWith<$Res> implements $TaskProgressBodyCopyWith<$Res> {
  factory _$TaskProgressBodyCopyWith(_TaskProgressBody value, $Res Function(_TaskProgressBody) _then) = __$TaskProgressBodyCopyWithImpl;
@override @useResult
$Res call({
 int progress
});



}
/// @nodoc
class __$TaskProgressBodyCopyWithImpl<$Res>
    implements _$TaskProgressBodyCopyWith<$Res> {
  __$TaskProgressBodyCopyWithImpl(this._self, this._then);

  final _TaskProgressBody _self;
  final $Res Function(_TaskProgressBody) _then;

/// Create a copy of TaskProgressBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? progress = null,}) {
  return _then(_TaskProgressBody(
progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
