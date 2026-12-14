// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attendance_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendanceRow {

 String get tierId; PayrollPersonKind get kind; String get fullName; bool get isActive;/// Jours d'absence du mois (une demi-journée compte 0,5).
 double get absenceDays;/// Nombre de retards.
 int get lateCount;/// Jours qui ne sont pas des jours de présence.
 List<AttendanceMarkResponse> get marks;
/// Create a copy of AttendanceRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendanceRowCopyWith<AttendanceRow> get copyWith => _$AttendanceRowCopyWithImpl<AttendanceRow>(this as AttendanceRow, _$identity);

  /// Serializes this AttendanceRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendanceRow&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.lateCount, lateCount) || other.lateCount == lateCount)&&const DeepCollectionEquality().equals(other.marks, marks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,kind,fullName,isActive,absenceDays,lateCount,const DeepCollectionEquality().hash(marks));

@override
String toString() {
  return 'AttendanceRow(tierId: $tierId, kind: $kind, fullName: $fullName, isActive: $isActive, absenceDays: $absenceDays, lateCount: $lateCount, marks: $marks)';
}


}

/// @nodoc
abstract mixin class $AttendanceRowCopyWith<$Res>  {
  factory $AttendanceRowCopyWith(AttendanceRow value, $Res Function(AttendanceRow) _then) = _$AttendanceRowCopyWithImpl;
@useResult
$Res call({
 String tierId, PayrollPersonKind kind, String fullName, bool isActive, double absenceDays, int lateCount, List<AttendanceMarkResponse> marks
});



}
/// @nodoc
class _$AttendanceRowCopyWithImpl<$Res>
    implements $AttendanceRowCopyWith<$Res> {
  _$AttendanceRowCopyWithImpl(this._self, this._then);

  final AttendanceRow _self;
  final $Res Function(AttendanceRow) _then;

/// Create a copy of AttendanceRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? kind = null,Object? fullName = null,Object? isActive = null,Object? absenceDays = null,Object? lateCount = null,Object? marks = null,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollPersonKind,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,absenceDays: null == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double,lateCount: null == lateCount ? _self.lateCount : lateCount // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<AttendanceMarkResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _AttendanceRow implements AttendanceRow {
  const _AttendanceRow({required this.tierId, required this.kind, required this.fullName, required this.isActive, required this.absenceDays, required this.lateCount, required final  List<AttendanceMarkResponse> marks}): _marks = marks;
  factory _AttendanceRow.fromJson(Map<String, dynamic> json) => _$AttendanceRowFromJson(json);

@override final  String tierId;
@override final  PayrollPersonKind kind;
@override final  String fullName;
@override final  bool isActive;
/// Jours d'absence du mois (une demi-journée compte 0,5).
@override final  double absenceDays;
/// Nombre de retards.
@override final  int lateCount;
/// Jours qui ne sont pas des jours de présence.
 final  List<AttendanceMarkResponse> _marks;
/// Jours qui ne sont pas des jours de présence.
@override List<AttendanceMarkResponse> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}


/// Create a copy of AttendanceRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendanceRowCopyWith<_AttendanceRow> get copyWith => __$AttendanceRowCopyWithImpl<_AttendanceRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendanceRowToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendanceRow&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.lateCount, lateCount) || other.lateCount == lateCount)&&const DeepCollectionEquality().equals(other._marks, _marks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,kind,fullName,isActive,absenceDays,lateCount,const DeepCollectionEquality().hash(_marks));

@override
String toString() {
  return 'AttendanceRow(tierId: $tierId, kind: $kind, fullName: $fullName, isActive: $isActive, absenceDays: $absenceDays, lateCount: $lateCount, marks: $marks)';
}


}

/// @nodoc
abstract mixin class _$AttendanceRowCopyWith<$Res> implements $AttendanceRowCopyWith<$Res> {
  factory _$AttendanceRowCopyWith(_AttendanceRow value, $Res Function(_AttendanceRow) _then) = __$AttendanceRowCopyWithImpl;
@override @useResult
$Res call({
 String tierId, PayrollPersonKind kind, String fullName, bool isActive, double absenceDays, int lateCount, List<AttendanceMarkResponse> marks
});



}
/// @nodoc
class __$AttendanceRowCopyWithImpl<$Res>
    implements _$AttendanceRowCopyWith<$Res> {
  __$AttendanceRowCopyWithImpl(this._self, this._then);

  final _AttendanceRow _self;
  final $Res Function(_AttendanceRow) _then;

/// Create a copy of AttendanceRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? kind = null,Object? fullName = null,Object? isActive = null,Object? absenceDays = null,Object? lateCount = null,Object? marks = null,}) {
  return _then(_AttendanceRow(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollPersonKind,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,absenceDays: null == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double,lateCount: null == lateCount ? _self.lateCount : lateCount // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<AttendanceMarkResponse>,
  ));
}


}

// dart format on
