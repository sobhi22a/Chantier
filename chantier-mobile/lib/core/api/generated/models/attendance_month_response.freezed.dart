// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_month_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceMonthResponse {

/// Mois (`AAAA-MM`).
 String get month;/// Date du jour à Alger : aucun pointage après elle.
 DateTime get today; List<AttendanceRow> get rows;
/// Create a copy of AttendanceMonthResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceMonthResponseCopyWith<AttendanceMonthResponse> get copyWith => _$AttendanceMonthResponseCopyWithImpl<AttendanceMonthResponse>(this as AttendanceMonthResponse, _$identity);

  /// Serializes this AttendanceMonthResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceMonthResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.rows, rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,today,const DeepCollectionEquality().hash(rows));

@override
String toString() {
  return 'AttendanceMonthResponse(month: $month, today: $today, rows: $rows)';
}


}

/// @nodoc
abstract mixin class $AttendanceMonthResponseCopyWith<$Res>  {
  factory $AttendanceMonthResponseCopyWith(AttendanceMonthResponse value, $Res Function(AttendanceMonthResponse) _then) = _$AttendanceMonthResponseCopyWithImpl;
@useResult
$Res call({
 String month, DateTime today, List<AttendanceRow> rows
});



}
/// @nodoc
class _$AttendanceMonthResponseCopyWithImpl<$Res>
    implements $AttendanceMonthResponseCopyWith<$Res> {
  _$AttendanceMonthResponseCopyWithImpl(this._self, this._then);

  final AttendanceMonthResponse _self;
  final $Res Function(AttendanceMonthResponse) _then;

/// Create a copy of AttendanceMonthResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? today = null,Object? rows = null,}) {
  return _then(_self.copyWith(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<AttendanceRow>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _AttendanceMonthResponse implements AttendanceMonthResponse {
  const _AttendanceMonthResponse({required this.month, required this.today, required final  List<AttendanceRow> rows}): _rows = rows;
  factory _AttendanceMonthResponse.fromJson(Map<String, dynamic> json) => _$AttendanceMonthResponseFromJson(json);

/// Mois (`AAAA-MM`).
@override final  String month;
/// Date du jour à Alger : aucun pointage après elle.
@override final  DateTime today;
 final  List<AttendanceRow> _rows;
@override List<AttendanceRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}


/// Create a copy of AttendanceMonthResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceMonthResponseCopyWith<_AttendanceMonthResponse> get copyWith => __$AttendanceMonthResponseCopyWithImpl<_AttendanceMonthResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceMonthResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceMonthResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other._rows, _rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,today,const DeepCollectionEquality().hash(_rows));

@override
String toString() {
  return 'AttendanceMonthResponse(month: $month, today: $today, rows: $rows)';
}


}

/// @nodoc
abstract mixin class _$AttendanceMonthResponseCopyWith<$Res> implements $AttendanceMonthResponseCopyWith<$Res> {
  factory _$AttendanceMonthResponseCopyWith(_AttendanceMonthResponse value, $Res Function(_AttendanceMonthResponse) _then) = __$AttendanceMonthResponseCopyWithImpl;
@override @useResult
$Res call({
 String month, DateTime today, List<AttendanceRow> rows
});



}
/// @nodoc
class __$AttendanceMonthResponseCopyWithImpl<$Res>
    implements _$AttendanceMonthResponseCopyWith<$Res> {
  __$AttendanceMonthResponseCopyWithImpl(this._self, this._then);

  final _AttendanceMonthResponse _self;
  final $Res Function(_AttendanceMonthResponse) _then;

/// Create a copy of AttendanceMonthResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? today = null,Object? rows = null,}) {
  return _then(_AttendanceMonthResponse(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as DateTime,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<AttendanceRow>,
  ));
}


}

// dart format on
