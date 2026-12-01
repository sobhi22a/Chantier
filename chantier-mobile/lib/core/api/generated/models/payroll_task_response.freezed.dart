// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_task_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollTaskResponse {

 String get taskId; String get taskNumber; String get siteId; String get siteName; WorkTaskZone get zone; String get tradeId; String get tradeNameFr; String? get tradeNameAr; Quantity get quantity; WorkTaskStatus get status; int get progress; DateTime? get completedOn;/// Part payée (fiches payées), en %.
 int get paidPercent; bool get isPaid;/// Part portée par les autres fiches, payées ou non : elle ne peut plus être choisie.
 int get otherPercent;/// Prix de la fiche du mois, sinon du dernier paiement, sinon du réglage.
 double? get suggestedUnitPrice;/// La tâche est déjà sur la fiche du mois.
 TaskOnPayslip? get onPayslip;/// Paiements, du plus ancien au plus récent.
 List<TaskPaymentHistory> get history;
/// Create a copy of PayrollTaskResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollTaskResponseCopyWith<PayrollTaskResponse> get copyWith => _$PayrollTaskResponseCopyWithImpl<PayrollTaskResponse>(this as PayrollTaskResponse, _$identity);

  /// Serializes this PayrollTaskResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollTaskResponse&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.paidPercent, paidPercent) || other.paidPercent == paidPercent)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.otherPercent, otherPercent) || other.otherPercent == otherPercent)&&(identical(other.suggestedUnitPrice, suggestedUnitPrice) || other.suggestedUnitPrice == suggestedUnitPrice)&&(identical(other.onPayslip, onPayslip) || other.onPayslip == onPayslip)&&const DeepCollectionEquality().equals(other.history, history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,taskNumber,siteId,siteName,zone,tradeId,tradeNameFr,tradeNameAr,quantity,status,progress,completedOn,paidPercent,isPaid,otherPercent,suggestedUnitPrice,onPayslip,const DeepCollectionEquality().hash(history));

@override
String toString() {
  return 'PayrollTaskResponse(taskId: $taskId, taskNumber: $taskNumber, siteId: $siteId, siteName: $siteName, zone: $zone, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, status: $status, progress: $progress, completedOn: $completedOn, paidPercent: $paidPercent, isPaid: $isPaid, otherPercent: $otherPercent, suggestedUnitPrice: $suggestedUnitPrice, onPayslip: $onPayslip, history: $history)';
}


}

/// @nodoc
abstract mixin class $PayrollTaskResponseCopyWith<$Res>  {
  factory $PayrollTaskResponseCopyWith(PayrollTaskResponse value, $Res Function(PayrollTaskResponse) _then) = _$PayrollTaskResponseCopyWithImpl;
@useResult
$Res call({
 String taskId, String taskNumber, String siteId, String siteName, WorkTaskZone zone, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, WorkTaskStatus status, int progress, DateTime? completedOn, int paidPercent, bool isPaid, int otherPercent, double? suggestedUnitPrice, TaskOnPayslip? onPayslip, List<TaskPaymentHistory> history
});



}
/// @nodoc
class _$PayrollTaskResponseCopyWithImpl<$Res>
    implements $PayrollTaskResponseCopyWith<$Res> {
  _$PayrollTaskResponseCopyWithImpl(this._self, this._then);

  final PayrollTaskResponse _self;
  final $Res Function(PayrollTaskResponse) _then;

/// Create a copy of PayrollTaskResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? taskNumber = null,Object? siteId = null,Object? siteName = null,Object? zone = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? status = null,Object? progress = null,Object? completedOn = freezed,Object? paidPercent = null,Object? isPaid = null,Object? otherPercent = null,Object? suggestedUnitPrice = freezed,Object? onPayslip = freezed,Object? history = null,}) {
  return _then(_self.copyWith(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as WorkTaskZone,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidPercent: null == paidPercent ? _self.paidPercent : paidPercent // ignore: cast_nullable_to_non_nullable
as int,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,otherPercent: null == otherPercent ? _self.otherPercent : otherPercent // ignore: cast_nullable_to_non_nullable
as int,suggestedUnitPrice: freezed == suggestedUnitPrice ? _self.suggestedUnitPrice : suggestedUnitPrice // ignore: cast_nullable_to_non_nullable
as double?,onPayslip: freezed == onPayslip ? _self.onPayslip : onPayslip // ignore: cast_nullable_to_non_nullable
as TaskOnPayslip?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<TaskPaymentHistory>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollTaskResponse implements PayrollTaskResponse {
  const _PayrollTaskResponse({required this.taskId, required this.taskNumber, required this.siteId, required this.siteName, required this.zone, required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.quantity, required this.status, required this.progress, required this.completedOn, required this.paidPercent, required this.isPaid, required this.otherPercent, required this.suggestedUnitPrice, required this.onPayslip, required final  List<TaskPaymentHistory> history}): _history = history;
  factory _PayrollTaskResponse.fromJson(Map<String, dynamic> json) => _$PayrollTaskResponseFromJson(json);

@override final  String taskId;
@override final  String taskNumber;
@override final  String siteId;
@override final  String siteName;
@override final  WorkTaskZone zone;
@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
@override final  Quantity quantity;
@override final  WorkTaskStatus status;
@override final  int progress;
@override final  DateTime? completedOn;
/// Part payée (fiches payées), en %.
@override final  int paidPercent;
@override final  bool isPaid;
/// Part portée par les autres fiches, payées ou non : elle ne peut plus être choisie.
@override final  int otherPercent;
/// Prix de la fiche du mois, sinon du dernier paiement, sinon du réglage.
@override final  double? suggestedUnitPrice;
/// La tâche est déjà sur la fiche du mois.
@override final  TaskOnPayslip? onPayslip;
/// Paiements, du plus ancien au plus récent.
 final  List<TaskPaymentHistory> _history;
/// Paiements, du plus ancien au plus récent.
@override List<TaskPaymentHistory> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}


/// Create a copy of PayrollTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollTaskResponseCopyWith<_PayrollTaskResponse> get copyWith => __$PayrollTaskResponseCopyWithImpl<_PayrollTaskResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollTaskResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollTaskResponse&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.paidPercent, paidPercent) || other.paidPercent == paidPercent)&&(identical(other.isPaid, isPaid) || other.isPaid == isPaid)&&(identical(other.otherPercent, otherPercent) || other.otherPercent == otherPercent)&&(identical(other.suggestedUnitPrice, suggestedUnitPrice) || other.suggestedUnitPrice == suggestedUnitPrice)&&(identical(other.onPayslip, onPayslip) || other.onPayslip == onPayslip)&&const DeepCollectionEquality().equals(other._history, _history));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,taskNumber,siteId,siteName,zone,tradeId,tradeNameFr,tradeNameAr,quantity,status,progress,completedOn,paidPercent,isPaid,otherPercent,suggestedUnitPrice,onPayslip,const DeepCollectionEquality().hash(_history));

@override
String toString() {
  return 'PayrollTaskResponse(taskId: $taskId, taskNumber: $taskNumber, siteId: $siteId, siteName: $siteName, zone: $zone, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, status: $status, progress: $progress, completedOn: $completedOn, paidPercent: $paidPercent, isPaid: $isPaid, otherPercent: $otherPercent, suggestedUnitPrice: $suggestedUnitPrice, onPayslip: $onPayslip, history: $history)';
}


}

/// @nodoc
abstract mixin class _$PayrollTaskResponseCopyWith<$Res> implements $PayrollTaskResponseCopyWith<$Res> {
  factory _$PayrollTaskResponseCopyWith(_PayrollTaskResponse value, $Res Function(_PayrollTaskResponse) _then) = __$PayrollTaskResponseCopyWithImpl;
@override @useResult
$Res call({
 String taskId, String taskNumber, String siteId, String siteName, WorkTaskZone zone, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, WorkTaskStatus status, int progress, DateTime? completedOn, int paidPercent, bool isPaid, int otherPercent, double? suggestedUnitPrice, TaskOnPayslip? onPayslip, List<TaskPaymentHistory> history
});



}
/// @nodoc
class __$PayrollTaskResponseCopyWithImpl<$Res>
    implements _$PayrollTaskResponseCopyWith<$Res> {
  __$PayrollTaskResponseCopyWithImpl(this._self, this._then);

  final _PayrollTaskResponse _self;
  final $Res Function(_PayrollTaskResponse) _then;

/// Create a copy of PayrollTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? taskNumber = null,Object? siteId = null,Object? siteName = null,Object? zone = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? status = null,Object? progress = null,Object? completedOn = freezed,Object? paidPercent = null,Object? isPaid = null,Object? otherPercent = null,Object? suggestedUnitPrice = freezed,Object? onPayslip = freezed,Object? history = null,}) {
  return _then(_PayrollTaskResponse(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as WorkTaskZone,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,paidPercent: null == paidPercent ? _self.paidPercent : paidPercent // ignore: cast_nullable_to_non_nullable
as int,isPaid: null == isPaid ? _self.isPaid : isPaid // ignore: cast_nullable_to_non_nullable
as bool,otherPercent: null == otherPercent ? _self.otherPercent : otherPercent // ignore: cast_nullable_to_non_nullable
as int,suggestedUnitPrice: freezed == suggestedUnitPrice ? _self.suggestedUnitPrice : suggestedUnitPrice // ignore: cast_nullable_to_non_nullable
as double?,onPayslip: freezed == onPayslip ? _self.onPayslip : onPayslip // ignore: cast_nullable_to_non_nullable
as TaskOnPayslip?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<TaskPaymentHistory>,
  ));
}


}

// dart format on
