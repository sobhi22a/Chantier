// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_attendance_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SetAttendanceRequest {

/// Absent, demi-journée ou retard.
 AttendanceType? get type;/// Motif ou remarque.
 String? get note;
/// Create a copy of SetAttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetAttendanceRequestCopyWith<SetAttendanceRequest> get copyWith => _$SetAttendanceRequestCopyWithImpl<SetAttendanceRequest>(this as SetAttendanceRequest, _$identity);

  /// Serializes this SetAttendanceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetAttendanceRequest&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,note);

@override
String toString() {
  return 'SetAttendanceRequest(type: $type, note: $note)';
}


}

/// @nodoc
abstract mixin class $SetAttendanceRequestCopyWith<$Res>  {
  factory $SetAttendanceRequestCopyWith(SetAttendanceRequest value, $Res Function(SetAttendanceRequest) _then) = _$SetAttendanceRequestCopyWithImpl;
@useResult
$Res call({
 AttendanceType? type, String? note
});



}
/// @nodoc
class _$SetAttendanceRequestCopyWithImpl<$Res>
    implements $SetAttendanceRequestCopyWith<$Res> {
  _$SetAttendanceRequestCopyWithImpl(this._self, this._then);

  final SetAttendanceRequest _self;
  final $Res Function(SetAttendanceRequest) _then;

/// Create a copy of SetAttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttendanceType?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _SetAttendanceRequest implements SetAttendanceRequest {
  const _SetAttendanceRequest({required this.type, this.note});
  factory _SetAttendanceRequest.fromJson(Map<String, dynamic> json) => _$SetAttendanceRequestFromJson(json);

/// Absent, demi-journée ou retard.
@override final  AttendanceType? type;
/// Motif ou remarque.
@override final  String? note;

/// Create a copy of SetAttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetAttendanceRequestCopyWith<_SetAttendanceRequest> get copyWith => __$SetAttendanceRequestCopyWithImpl<_SetAttendanceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetAttendanceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetAttendanceRequest&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,note);

@override
String toString() {
  return 'SetAttendanceRequest(type: $type, note: $note)';
}


}

/// @nodoc
abstract mixin class _$SetAttendanceRequestCopyWith<$Res> implements $SetAttendanceRequestCopyWith<$Res> {
  factory _$SetAttendanceRequestCopyWith(_SetAttendanceRequest value, $Res Function(_SetAttendanceRequest) _then) = __$SetAttendanceRequestCopyWithImpl;
@override @useResult
$Res call({
 AttendanceType? type, String? note
});



}
/// @nodoc
class __$SetAttendanceRequestCopyWithImpl<$Res>
    implements _$SetAttendanceRequestCopyWith<$Res> {
  __$SetAttendanceRequestCopyWithImpl(this._self, this._then);

  final _SetAttendanceRequest _self;
  final $Res Function(_SetAttendanceRequest) _then;

/// Create a copy of SetAttendanceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = freezed,Object? note = freezed,}) {
  return _then(_SetAttendanceRequest(
type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttendanceType?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
