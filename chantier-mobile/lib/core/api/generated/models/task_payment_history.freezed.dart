// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_payment_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskPaymentHistory {

 String get payslipId; String get month; int get progress; int get percent; double get unitPrice; double get amount;/// `null` : la fiche n'est pas encore payée.
 DateTime? get paidOn; String? get paidByName;
/// Create a copy of TaskPaymentHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskPaymentHistoryCopyWith<TaskPaymentHistory> get copyWith => _$TaskPaymentHistoryCopyWithImpl<TaskPaymentHistory>(this as TaskPaymentHistory, _$identity);

  /// Serializes this TaskPaymentHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskPaymentHistory&&(identical(other.payslipId, payslipId) || other.payslipId == payslipId)&&(identical(other.month, month) || other.month == month)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn)&&(identical(other.paidByName, paidByName) || other.paidByName == paidByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,payslipId,month,progress,percent,unitPrice,amount,paidOn,paidByName);

@override
String toString() {
  return 'TaskPaymentHistory(payslipId: $payslipId, month: $month, progress: $progress, percent: $percent, unitPrice: $unitPrice, amount: $amount, paidOn: $paidOn, paidByName: $paidByName)';
}


}

/// @nodoc
abstract mixin class $TaskPaymentHistoryCopyWith<$Res>  {
  factory $TaskPaymentHistoryCopyWith(TaskPaymentHistory value, $Res Function(TaskPaymentHistory) _then) = _$TaskPaymentHistoryCopyWithImpl;
@useResult
$Res call({
 String payslipId, String month, int progress, int percent, double unitPrice, double amount, DateTime? paidOn, String? paidByName
});



}
/// @nodoc
class _$TaskPaymentHistoryCopyWithImpl<$Res>
    implements $TaskPaymentHistoryCopyWith<$Res> {
  _$TaskPaymentHistoryCopyWithImpl(this._self, this._then);

  final TaskPaymentHistory _self;
  final $Res Function(TaskPaymentHistory) _then;

/// Create a copy of TaskPaymentHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? payslipId = null,Object? month = null,Object? progress = null,Object? percent = null,Object? unitPrice = null,Object? amount = null,Object? paidOn = freezed,Object? paidByName = freezed,}) {
  return _then(_self.copyWith(
payslipId: null == payslipId ? _self.payslipId : payslipId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidByName: freezed == paidByName ? _self.paidByName : paidByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TaskPaymentHistory implements TaskPaymentHistory {
  const _TaskPaymentHistory({required this.payslipId, required this.month, required this.progress, required this.percent, required this.unitPrice, required this.amount, required this.paidOn, required this.paidByName});
  factory _TaskPaymentHistory.fromJson(Map<String, dynamic> json) => _$TaskPaymentHistoryFromJson(json);

@override final  String payslipId;
@override final  String month;
@override final  int progress;
@override final  int percent;
@override final  double unitPrice;
@override final  double amount;
/// `null` : la fiche n'est pas encore payée.
@override final  DateTime? paidOn;
@override final  String? paidByName;

/// Create a copy of TaskPaymentHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskPaymentHistoryCopyWith<_TaskPaymentHistory> get copyWith => __$TaskPaymentHistoryCopyWithImpl<_TaskPaymentHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskPaymentHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskPaymentHistory&&(identical(other.payslipId, payslipId) || other.payslipId == payslipId)&&(identical(other.month, month) || other.month == month)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paidOn, paidOn) || other.paidOn == paidOn)&&(identical(other.paidByName, paidByName) || other.paidByName == paidByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,payslipId,month,progress,percent,unitPrice,amount,paidOn,paidByName);

@override
String toString() {
  return 'TaskPaymentHistory(payslipId: $payslipId, month: $month, progress: $progress, percent: $percent, unitPrice: $unitPrice, amount: $amount, paidOn: $paidOn, paidByName: $paidByName)';
}


}

/// @nodoc
abstract mixin class _$TaskPaymentHistoryCopyWith<$Res> implements $TaskPaymentHistoryCopyWith<$Res> {
  factory _$TaskPaymentHistoryCopyWith(_TaskPaymentHistory value, $Res Function(_TaskPaymentHistory) _then) = __$TaskPaymentHistoryCopyWithImpl;
@override @useResult
$Res call({
 String payslipId, String month, int progress, int percent, double unitPrice, double amount, DateTime? paidOn, String? paidByName
});



}
/// @nodoc
class __$TaskPaymentHistoryCopyWithImpl<$Res>
    implements _$TaskPaymentHistoryCopyWith<$Res> {
  __$TaskPaymentHistoryCopyWithImpl(this._self, this._then);

  final _TaskPaymentHistory _self;
  final $Res Function(_TaskPaymentHistory) _then;

/// Create a copy of TaskPaymentHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? payslipId = null,Object? month = null,Object? progress = null,Object? percent = null,Object? unitPrice = null,Object? amount = null,Object? paidOn = freezed,Object? paidByName = freezed,}) {
  return _then(_TaskPaymentHistory(
payslipId: null == payslipId ? _self.payslipId : payslipId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paidOn: freezed == paidOn ? _self.paidOn : paidOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidByName: freezed == paidByName ? _self.paidByName : paidByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
