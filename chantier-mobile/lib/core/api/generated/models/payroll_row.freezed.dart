// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_row.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollRow {

 String get tierId; PayrollPersonKind get kind; String get fullName; bool get isActive; PayMode? get mode; double? get monthlySalary;/// Tâches terminées jusqu'à la fin du mois et sur aucune fiche (paiement à la tâche).
 int get pendingTaskCount;/// Leur montant, pour celles qui ont un prix.
 double get pendingAmount;/// Tâches en attente sans prix unitaire.
 int get missingRateCount;/// Avances payées par les caisses ce mois-ci (date de la dépense ; ni rejetées ni annulées). Lecture seule : rien n'est retenu sur la fiche.
 double get cashAdvanceAmount;/// Jours d'absence pointés ce mois-ci (26 au plus) : ceux que reprend une nouvelle fiche au mois.
 double get attendanceAbsenceDays; PayslipResponse? get payslip;
/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollRowCopyWith<PayrollRow> get copyWith => _$PayrollRowCopyWithImpl<PayrollRow>(this as PayrollRow, _$identity);

  /// Serializes this PayrollRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollRow&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.pendingTaskCount, pendingTaskCount) || other.pendingTaskCount == pendingTaskCount)&&(identical(other.pendingAmount, pendingAmount) || other.pendingAmount == pendingAmount)&&(identical(other.missingRateCount, missingRateCount) || other.missingRateCount == missingRateCount)&&(identical(other.cashAdvanceAmount, cashAdvanceAmount) || other.cashAdvanceAmount == cashAdvanceAmount)&&(identical(other.attendanceAbsenceDays, attendanceAbsenceDays) || other.attendanceAbsenceDays == attendanceAbsenceDays)&&(identical(other.payslip, payslip) || other.payslip == payslip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,kind,fullName,isActive,mode,monthlySalary,pendingTaskCount,pendingAmount,missingRateCount,cashAdvanceAmount,attendanceAbsenceDays,payslip);

@override
String toString() {
  return 'PayrollRow(tierId: $tierId, kind: $kind, fullName: $fullName, isActive: $isActive, mode: $mode, monthlySalary: $monthlySalary, pendingTaskCount: $pendingTaskCount, pendingAmount: $pendingAmount, missingRateCount: $missingRateCount, cashAdvanceAmount: $cashAdvanceAmount, attendanceAbsenceDays: $attendanceAbsenceDays, payslip: $payslip)';
}


}

/// @nodoc
abstract mixin class $PayrollRowCopyWith<$Res>  {
  factory $PayrollRowCopyWith(PayrollRow value, $Res Function(PayrollRow) _then) = _$PayrollRowCopyWithImpl;
@useResult
$Res call({
 String tierId, PayrollPersonKind kind, String fullName, bool isActive, PayMode? mode, double? monthlySalary, int pendingTaskCount, double pendingAmount, int missingRateCount, double cashAdvanceAmount, double attendanceAbsenceDays, PayslipResponse? payslip
});



}
/// @nodoc
class _$PayrollRowCopyWithImpl<$Res>
    implements $PayrollRowCopyWith<$Res> {
  _$PayrollRowCopyWithImpl(this._self, this._then);

  final PayrollRow _self;
  final $Res Function(PayrollRow) _then;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? kind = null,Object? fullName = null,Object? isActive = null,Object? mode = freezed,Object? monthlySalary = freezed,Object? pendingTaskCount = null,Object? pendingAmount = null,Object? missingRateCount = null,Object? cashAdvanceAmount = null,Object? attendanceAbsenceDays = null,Object? payslip = freezed,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollPersonKind,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,pendingTaskCount: null == pendingTaskCount ? _self.pendingTaskCount : pendingTaskCount // ignore: cast_nullable_to_non_nullable
as int,pendingAmount: null == pendingAmount ? _self.pendingAmount : pendingAmount // ignore: cast_nullable_to_non_nullable
as double,missingRateCount: null == missingRateCount ? _self.missingRateCount : missingRateCount // ignore: cast_nullable_to_non_nullable
as int,cashAdvanceAmount: null == cashAdvanceAmount ? _self.cashAdvanceAmount : cashAdvanceAmount // ignore: cast_nullable_to_non_nullable
as double,attendanceAbsenceDays: null == attendanceAbsenceDays ? _self.attendanceAbsenceDays : attendanceAbsenceDays // ignore: cast_nullable_to_non_nullable
as double,payslip: freezed == payslip ? _self.payslip : payslip // ignore: cast_nullable_to_non_nullable
as PayslipResponse?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollRow implements PayrollRow {
  const _PayrollRow({required this.tierId, required this.kind, required this.fullName, required this.isActive, required this.mode, required this.monthlySalary, required this.pendingTaskCount, required this.pendingAmount, required this.missingRateCount, required this.cashAdvanceAmount, required this.attendanceAbsenceDays, required this.payslip});
  factory _PayrollRow.fromJson(Map<String, dynamic> json) => _$PayrollRowFromJson(json);

@override final  String tierId;
@override final  PayrollPersonKind kind;
@override final  String fullName;
@override final  bool isActive;
@override final  PayMode? mode;
@override final  double? monthlySalary;
/// Tâches terminées jusqu'à la fin du mois et sur aucune fiche (paiement à la tâche).
@override final  int pendingTaskCount;
/// Leur montant, pour celles qui ont un prix.
@override final  double pendingAmount;
/// Tâches en attente sans prix unitaire.
@override final  int missingRateCount;
/// Avances payées par les caisses ce mois-ci (date de la dépense ; ni rejetées ni annulées). Lecture seule : rien n'est retenu sur la fiche.
@override final  double cashAdvanceAmount;
/// Jours d'absence pointés ce mois-ci (26 au plus) : ceux que reprend une nouvelle fiche au mois.
@override final  double attendanceAbsenceDays;
@override final  PayslipResponse? payslip;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollRowCopyWith<_PayrollRow> get copyWith => __$PayrollRowCopyWithImpl<_PayrollRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollRowToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollRow&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.monthlySalary, monthlySalary) || other.monthlySalary == monthlySalary)&&(identical(other.pendingTaskCount, pendingTaskCount) || other.pendingTaskCount == pendingTaskCount)&&(identical(other.pendingAmount, pendingAmount) || other.pendingAmount == pendingAmount)&&(identical(other.missingRateCount, missingRateCount) || other.missingRateCount == missingRateCount)&&(identical(other.cashAdvanceAmount, cashAdvanceAmount) || other.cashAdvanceAmount == cashAdvanceAmount)&&(identical(other.attendanceAbsenceDays, attendanceAbsenceDays) || other.attendanceAbsenceDays == attendanceAbsenceDays)&&(identical(other.payslip, payslip) || other.payslip == payslip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,kind,fullName,isActive,mode,monthlySalary,pendingTaskCount,pendingAmount,missingRateCount,cashAdvanceAmount,attendanceAbsenceDays,payslip);

@override
String toString() {
  return 'PayrollRow(tierId: $tierId, kind: $kind, fullName: $fullName, isActive: $isActive, mode: $mode, monthlySalary: $monthlySalary, pendingTaskCount: $pendingTaskCount, pendingAmount: $pendingAmount, missingRateCount: $missingRateCount, cashAdvanceAmount: $cashAdvanceAmount, attendanceAbsenceDays: $attendanceAbsenceDays, payslip: $payslip)';
}


}

/// @nodoc
abstract mixin class _$PayrollRowCopyWith<$Res> implements $PayrollRowCopyWith<$Res> {
  factory _$PayrollRowCopyWith(_PayrollRow value, $Res Function(_PayrollRow) _then) = __$PayrollRowCopyWithImpl;
@override @useResult
$Res call({
 String tierId, PayrollPersonKind kind, String fullName, bool isActive, PayMode? mode, double? monthlySalary, int pendingTaskCount, double pendingAmount, int missingRateCount, double cashAdvanceAmount, double attendanceAbsenceDays, PayslipResponse? payslip
});



}
/// @nodoc
class __$PayrollRowCopyWithImpl<$Res>
    implements _$PayrollRowCopyWith<$Res> {
  __$PayrollRowCopyWithImpl(this._self, this._then);

  final _PayrollRow _self;
  final $Res Function(_PayrollRow) _then;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? kind = null,Object? fullName = null,Object? isActive = null,Object? mode = freezed,Object? monthlySalary = freezed,Object? pendingTaskCount = null,Object? pendingAmount = null,Object? missingRateCount = null,Object? cashAdvanceAmount = null,Object? attendanceAbsenceDays = null,Object? payslip = freezed,}) {
  return _then(_PayrollRow(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PayrollPersonKind,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,mode: freezed == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode?,monthlySalary: freezed == monthlySalary ? _self.monthlySalary : monthlySalary // ignore: cast_nullable_to_non_nullable
as double?,pendingTaskCount: null == pendingTaskCount ? _self.pendingTaskCount : pendingTaskCount // ignore: cast_nullable_to_non_nullable
as int,pendingAmount: null == pendingAmount ? _self.pendingAmount : pendingAmount // ignore: cast_nullable_to_non_nullable
as double,missingRateCount: null == missingRateCount ? _self.missingRateCount : missingRateCount // ignore: cast_nullable_to_non_nullable
as int,cashAdvanceAmount: null == cashAdvanceAmount ? _self.cashAdvanceAmount : cashAdvanceAmount // ignore: cast_nullable_to_non_nullable
as double,attendanceAbsenceDays: null == attendanceAbsenceDays ? _self.attendanceAbsenceDays : attendanceAbsenceDays // ignore: cast_nullable_to_non_nullable
as double,payslip: freezed == payslip ? _self.payslip : payslip // ignore: cast_nullable_to_non_nullable
as PayslipResponse?,
  ));
}


}

// dart format on
