// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payslip_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayslipResponse {

 String get id; String get tierId; String get fullName;/// Mois payé (`AAAA-MM`).
 String get month; PayMode get mode; double get baseSalary; double get absenceDays; double get absenceAmount; double get taskAmount; double get bonus; double get deduction; double get netAmount; String? get note; bool get isPaid; DateTime? get paidOn; String? get paidByName; List<PayslipLineResponse> get lines; String get version; DateTime get createdAt; String? get createdByName; DateTime? get updatedAt; String? get updatedByName;
/// Create a copy of PayslipResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayslipResponseCopyWith<PayslipResponse> get copyWith => _$PayslipResponseCopyWithImpl<PayslipResponse>(this as PayslipResponse, _$identity);

  /// Serializes this PayslipResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayslipResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.month, month) || other.month == month)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.baseSalary, baseSalary) || other.baseSalary == baseSalary)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.absenceAmount, absenceAmount) || other.absenceAmount == absenceAmount)&&(identical(other.taskAmount, taskAmount) || other.taskAmount == taskAmount)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount)&&(identical(other.note, note) || other.note == note)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn)&&(identical(other.paidByName, paidByName) || other.paidByName == paidByName)&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tierId,fullName,month,mode,baseSalary,absenceDays,absenceAmount,taskAmount,bonus,deduction,netAmount,note,isPaid,paidOn,paidByName,const DeepCollectionEquality().hash(lines),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'PayslipResponse(id: $id, tierId: $tierId, fullName: $fullName, month: $month, mode: $mode, baseSalary: $baseSalary, absenceDays: $absenceDays, absenceAmount: $absenceAmount, taskAmount: $taskAmount, bonus: $bonus, deduction: $deduction, netAmount: $netAmount, note: $note, isPaid: $isPaid, paidOn: $paidOn, paidByName: $paidByName, lines: $lines, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class $PayslipResponseCopyWith<$Res>  {
  factory $PayslipResponseCopyWith(PayslipResponse value, $Res Function(PayslipResponse) _then) = _$PayslipResponseCopyWithImpl;
@useResult
$Res call({
 String id, String tierId, String fullName, String month, PayMode mode, double baseSalary, double absenceDays, double absenceAmount, double taskAmount, double bonus, double deduction, double netAmount, String? note, bool isPaid, DateTime? paidOn, String? paidByName, List<PayslipLineResponse> lines, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class _$PayslipResponseCopyWithImpl<$Res>
    implements $PayslipResponseCopyWith<$Res> {
  _$PayslipResponseCopyWithImpl(this._self, this._then);

  final PayslipResponse _self;
  final $Res Function(PayslipResponse) _then;

/// Create a copy of PayslipResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tierId = null,Object? fullName = null,Object? month = null,Object? mode = null,Object? baseSalary = null,Object? absenceDays = null,Object? absenceAmount = null,Object? taskAmount = null,Object? bonus = null,Object? deduction = null,Object? netAmount = null,Object? note = freezed,Object? isPaid = null,Object? paidOn = freezed,Object? paidByName = freezed,Object? lines = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode,baseSalary: null == baseSalary ? _self.baseSalary : baseSalary // ignore: cast_nullable_to_non_nullable
as double,absenceDays: null == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double,absenceAmount: null == absenceAmount ? _self.absenceAmount : absenceAmount // ignore: cast_nullable_to_non_nullable
as double,taskAmount: null == taskAmount ? _self.taskAmount : taskAmount // ignore: cast_nullable_to_non_nullable
as double,bonus: null == bonus ? _self.bonus : bonus // ignore: cast_nullable_to_non_nullable
as double,deduction: null == deduction ? _self.deduction : deduction // ignore: cast_nullable_to_non_nullable
as double,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as double,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidByName: freezed == paidByName ? _self.paidByName : paidByName // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PayslipLineResponse>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayslipResponse implements PayslipResponse {
  const _PayslipResponse({required this.id, required this.tierId, required this.fullName, required this.month, required this.mode, required this.baseSalary, required this.absenceDays, required this.absenceAmount, required this.taskAmount, required this.bonus, required this.deduction, required this.netAmount, required this.note, required this.isPaid, required this.paidOn, required this.paidByName, required final  List<PayslipLineResponse> lines, required this.version, required this.createdAt, required this.createdByName, required this.updatedAt, required this.updatedByName}): _lines = lines;
  factory _PayslipResponse.fromJson(Map<String, dynamic> json) => _$PayslipResponseFromJson(json);

@override final  String id;
@override final  String tierId;
@override final  String fullName;
/// Mois payé (`AAAA-MM`).
@override final  String month;
@override final  PayMode mode;
@override final  double baseSalary;
@override final  double absenceDays;
@override final  double absenceAmount;
@override final  double taskAmount;
@override final  double bonus;
@override final  double deduction;
@override final  double netAmount;
@override final  String? note;
@override final  bool isPaid;
@override final  DateTime? paidOn;
@override final  String? paidByName;
 final  List<PayslipLineResponse> _lines;
@override List<PayslipLineResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;
@override final  DateTime? updatedAt;
@override final  String? updatedByName;

/// Create a copy of PayslipResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayslipResponseCopyWith<_PayslipResponse> get copyWith => __$PayslipResponseCopyWithImpl<_PayslipResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayslipResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayslipResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.month, month) || other.month == month)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.baseSalary, baseSalary) || other.baseSalary == baseSalary)&&(identical(other.absenceDays, absenceDays) || other.absenceDays == absenceDays)&&(identical(other.absenceAmount, absenceAmount) || other.absenceAmount == absenceAmount)&&(identical(other.taskAmount, taskAmount) || other.taskAmount == taskAmount)&&(identical(other.bonus, bonus) || other.bonus == bonus)&&(identical(other.deduction, deduction) || other.deduction == deduction)&&(identical(other.netAmount, netAmount) || other.netAmount == netAmount)&&(identical(other.note, note) || other.note == note)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn)&&(identical(other.paidByName, paidByName) || other.paidByName == paidByName)&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,tierId,fullName,month,mode,baseSalary,absenceDays,absenceAmount,taskAmount,bonus,deduction,netAmount,note,isPaid,paidOn,paidByName,const DeepCollectionEquality().hash(_lines),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'PayslipResponse(id: $id, tierId: $tierId, fullName: $fullName, month: $month, mode: $mode, baseSalary: $baseSalary, absenceDays: $absenceDays, absenceAmount: $absenceAmount, taskAmount: $taskAmount, bonus: $bonus, deduction: $deduction, netAmount: $netAmount, note: $note, isPaid: $isPaid, paidOn: $paidOn, paidByName: $paidByName, lines: $lines, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class _$PayslipResponseCopyWith<$Res> implements $PayslipResponseCopyWith<$Res> {
  factory _$PayslipResponseCopyWith(_PayslipResponse value, $Res Function(_PayslipResponse) _then) = __$PayslipResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String tierId, String fullName, String month, PayMode mode, double baseSalary, double absenceDays, double absenceAmount, double taskAmount, double bonus, double deduction, double netAmount, String? note, bool isPaid, DateTime? paidOn, String? paidByName, List<PayslipLineResponse> lines, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class __$PayslipResponseCopyWithImpl<$Res>
    implements _$PayslipResponseCopyWith<$Res> {
  __$PayslipResponseCopyWithImpl(this._self, this._then);

  final _PayslipResponse _self;
  final $Res Function(_PayslipResponse) _then;

/// Create a copy of PayslipResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tierId = null,Object? fullName = null,Object? month = null,Object? mode = null,Object? baseSalary = null,Object? absenceDays = null,Object? absenceAmount = null,Object? taskAmount = null,Object? bonus = null,Object? deduction = null,Object? netAmount = null,Object? note = freezed,Object? isPaid = null,Object? paidOn = freezed,Object? paidByName = freezed,Object? lines = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_PayslipResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as PayMode,baseSalary: null == baseSalary ? _self.baseSalary : baseSalary // ignore: cast_nullable_to_non_nullable
as double,absenceDays: null == absenceDays ? _self.absenceDays : absenceDays // ignore: cast_nullable_to_non_nullable
as double,absenceAmount: null == absenceAmount ? _self.absenceAmount : absenceAmount // ignore: cast_nullable_to_non_nullable
as double,taskAmount: null == taskAmount ? _self.taskAmount : taskAmount // ignore: cast_nullable_to_non_nullable
as double,bonus: null == bonus ? _self.bonus : bonus // ignore: cast_nullable_to_non_nullable
as double,deduction: null == deduction ? _self.deduction : deduction // ignore: cast_nullable_to_non_nullable
as double,netAmount: null == netAmount ? _self.netAmount : netAmount // ignore: cast_nullable_to_non_nullable
as double,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidByName: freezed == paidByName ? _self.paidByName : paidByName // ignore: cast_nullable_to_non_nullable
as String?,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PayslipLineResponse>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
