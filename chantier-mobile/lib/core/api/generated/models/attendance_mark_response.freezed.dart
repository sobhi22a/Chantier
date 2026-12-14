// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_mark_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceMarkResponse {

 DateTime get date; AttendanceType get type; String? get note;/// Auteur de la dernière saisie.
 String? get recordedByName;/// Date de la dernière saisie.
 DateTime get recordedAt;
/// Create a copy of AttendanceMarkResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMarkResponseCopyWith<AttendanceMarkResponse> get copyWith => _$AttendanceMarkResponseCopyWithImpl<AttendanceMarkResponse>(this as AttendanceMarkResponse, _$identity);

  /// Serializes this AttendanceMarkResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMarkResponse&&(identical(other.date, date) || other.date == date)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note)&&(identical(other.recordedByName, recordedByName) || other.recordedByName == recordedByName)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,type,note,recordedByName,recordedAt);

@override
String toString() {
  return 'AttendanceMarkResponse(date: $date, type: $type, note: $note, recordedByName: $recordedByName, recordedAt: $recordedAt)';
}


}

/// @nodoc
abstract mixin class $AttendanceMarkResponseCopyWith<$Res>  {
  factory $AttendanceMarkResponseCopyWith(AttendanceMarkResponse value, $Res Function(AttendanceMarkResponse) _then) = _$AttendanceMarkResponseCopyWithImpl;
@useResult
$Res call({
 DateTime date, AttendanceType type, String? note, String? recordedByName, DateTime recordedAt
});



}
/// @nodoc
class _$AttendanceMarkResponseCopyWithImpl<$Res>
    implements $AttendanceMarkResponseCopyWith<$Res> {
  _$AttendanceMarkResponseCopyWithImpl(this._self, this._then);

  final AttendanceMarkResponse _self;
  final $Res Function(AttendanceMarkResponse) _then;

/// Create a copy of AttendanceMarkResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? type = null,Object? note = freezed,Object? recordedByName = freezed,Object? recordedAt = null,}) {
  return _then(_self.copyWith(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttendanceType,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _AttendanceMarkResponse implements AttendanceMarkResponse {
  const _AttendanceMarkResponse({required this.date, required this.type, required this.note, required this.recordedByName, required this.recordedAt});
  factory _AttendanceMarkResponse.fromJson(Map<String, dynamic> json) => _$AttendanceMarkResponseFromJson(json);

@override final  DateTime date;
@override final  AttendanceType type;
@override final  String? note;
/// Auteur de la dernière saisie.
@override final  String? recordedByName;
/// Date de la dernière saisie.
@override final  DateTime recordedAt;

/// Create a copy of AttendanceMarkResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMarkResponseCopyWith<_AttendanceMarkResponse> get copyWith => __$AttendanceMarkResponseCopyWithImpl<_AttendanceMarkResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceMarkResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMarkResponse&&(identical(other.date, date) || other.date == date)&&(identical(other.type, type) || other.type == type)&&(identical(other.note, note) || other.note == note)&&(identical(other.recordedByName, recordedByName) || other.recordedByName == recordedByName)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,date,type,note,recordedByName,recordedAt);

@override
String toString() {
  return 'AttendanceMarkResponse(date: $date, type: $type, note: $note, recordedByName: $recordedByName, recordedAt: $recordedAt)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMarkResponseCopyWith<$Res> implements $AttendanceMarkResponseCopyWith<$Res> {
  factory _$AttendanceMarkResponseCopyWith(_AttendanceMarkResponse value, $Res Function(_AttendanceMarkResponse) _then) = __$AttendanceMarkResponseCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, AttendanceType type, String? note, String? recordedByName, DateTime recordedAt
});



}
/// @nodoc
class __$AttendanceMarkResponseCopyWithImpl<$Res>
    implements _$AttendanceMarkResponseCopyWith<$Res> {
  __$AttendanceMarkResponseCopyWithImpl(this._self, this._then);

  final _AttendanceMarkResponse _self;
  final $Res Function(_AttendanceMarkResponse) _then;

/// Create a copy of AttendanceMarkResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? type = null,Object? note = freezed,Object? recordedByName = freezed,Object? recordedAt = null,}) {
  return _then(_AttendanceMarkResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as AttendanceType,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
