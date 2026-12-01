// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_task_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkTaskResponse {

 String get id; String get siteId; String? get clientId;/// Numéro du chantier (`T-001`).
 String get number; WorkTaskZone get zone; String get tierId; String get workerName; String get tradeId; String get tradeNameFr; String? get tradeNameAr;/// Quantité à réaliser ou réalisée, avec son unité.
 Quantity get quantity; DateTime get plannedDate;/// Date de fin réelle.
 DateTime? get completedOn; WorkTaskStatus get status;/// Avancement en % (0 à 100).
 int get progress;/// La tâche est sur une fiche de paie : elle ne se modifie ni ne s'annule.
 bool get inPayslip;/// Part déjà payée, en % ; 100 : la tâche est payée.
 int get paidPercent; String? get note; String? get cancelReason; List<WorkTaskHistory> get history; String get version; DateTime get createdAt; String? get createdByName; DateTime? get updatedAt; String? get updatedByName;
/// Create a copy of WorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkTaskResponseCopyWith<WorkTaskResponse> get copyWith => _$WorkTaskResponseCopyWithImpl<WorkTaskResponse>(this as WorkTaskResponse, _$identity);

  /// Serializes this WorkTaskResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkTaskResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.number, number) || other.number == number)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.inPayslip, inPayslip) || other.inPayslip == inPayslip)&&(identical(other.paidPercent, paidPercent) || other.paidPercent == paidPercent)&&(identical(other.note, note) || other.note == note)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&const DeepCollectionEquality().equals(other.history, history)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,siteId,clientId,number,zone,tierId,workerName,tradeId,tradeNameFr,tradeNameAr,quantity,plannedDate,completedOn,status,progress,inPayslip,paidPercent,note,cancelReason,const DeepCollectionEquality().hash(history),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'WorkTaskResponse(id: $id, siteId: $siteId, clientId: $clientId, number: $number, zone: $zone, tierId: $tierId, workerName: $workerName, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, plannedDate: $plannedDate, completedOn: $completedOn, status: $status, progress: $progress, inPayslip: $inPayslip, paidPercent: $paidPercent, note: $note, cancelReason: $cancelReason, history: $history, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class $WorkTaskResponseCopyWith<$Res>  {
  factory $WorkTaskResponseCopyWith(WorkTaskResponse value, $Res Function(WorkTaskResponse) _then) = _$WorkTaskResponseCopyWithImpl;
@useResult
$Res call({
 String id, String siteId, String? clientId, String number, WorkTaskZone zone, String tierId, String workerName, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, DateTime plannedDate, DateTime? completedOn, WorkTaskStatus status, int progress, bool inPayslip, int paidPercent, String? note, String? cancelReason, List<WorkTaskHistory> history, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class _$WorkTaskResponseCopyWithImpl<$Res>
    implements $WorkTaskResponseCopyWith<$Res> {
  _$WorkTaskResponseCopyWithImpl(this._self, this._then);

  final WorkTaskResponse _self;
  final $Res Function(WorkTaskResponse) _then;

/// Create a copy of WorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? siteId = null,Object? clientId = freezed,Object? number = null,Object? zone = null,Object? tierId = null,Object? workerName = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? plannedDate = null,Object? completedOn = freezed,Object? status = null,Object? progress = null,Object? inPayslip = null,Object? paidPercent = null,Object? note = freezed,Object? cancelReason = freezed,Object? history = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as WorkTaskZone,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,workerName: null == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,plannedDate: null == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,inPayslip: null == inPayslip ? _self.inPayslip : inPayslip // ignore: cast_nullable_to_non_nullable
as bool,paidPercent: null == paidPercent ? _self.paidPercent : paidPercent // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<WorkTaskHistory>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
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

class _WorkTaskResponse implements WorkTaskResponse {
  const _WorkTaskResponse({required this.id, required this.siteId, required this.clientId, required this.number, required this.zone, required this.tierId, required this.workerName, required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.quantity, required this.plannedDate, required this.completedOn, required this.status, required this.progress, required this.inPayslip, required this.paidPercent, required this.note, required this.cancelReason, required final  List<WorkTaskHistory> history, required this.version, required this.createdAt, required this.createdByName, required this.updatedAt, required this.updatedByName}): _history = history;
  factory _WorkTaskResponse.fromJson(Map<String, dynamic> json) => _$WorkTaskResponseFromJson(json);

@override final  String id;
@override final  String siteId;
@override final  String? clientId;
/// Numéro du chantier (`T-001`).
@override final  String number;
@override final  WorkTaskZone zone;
@override final  String tierId;
@override final  String workerName;
@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
/// Quantité à réaliser ou réalisée, avec son unité.
@override final  Quantity quantity;
@override final  DateTime plannedDate;
/// Date de fin réelle.
@override final  DateTime? completedOn;
@override final  WorkTaskStatus status;
/// Avancement en % (0 à 100).
@override final  int progress;
/// La tâche est sur une fiche de paie : elle ne se modifie ni ne s'annule.
@override final  bool inPayslip;
/// Part déjà payée, en % ; 100 : la tâche est payée.
@override final  int paidPercent;
@override final  String? note;
@override final  String? cancelReason;
 final  List<WorkTaskHistory> _history;
@override List<WorkTaskHistory> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;
@override final  DateTime? updatedAt;
@override final  String? updatedByName;

/// Create a copy of WorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkTaskResponseCopyWith<_WorkTaskResponse> get copyWith => __$WorkTaskResponseCopyWithImpl<_WorkTaskResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkTaskResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkTaskResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.number, number) || other.number == number)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.inPayslip, inPayslip) || other.inPayslip == inPayslip)&&(identical(other.paidPercent, paidPercent) || other.paidPercent == paidPercent)&&(identical(other.note, note) || other.note == note)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&const DeepCollectionEquality().equals(other._history, _history)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,siteId,clientId,number,zone,tierId,workerName,tradeId,tradeNameFr,tradeNameAr,quantity,plannedDate,completedOn,status,progress,inPayslip,paidPercent,note,cancelReason,const DeepCollectionEquality().hash(_history),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'WorkTaskResponse(id: $id, siteId: $siteId, clientId: $clientId, number: $number, zone: $zone, tierId: $tierId, workerName: $workerName, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, plannedDate: $plannedDate, completedOn: $completedOn, status: $status, progress: $progress, inPayslip: $inPayslip, paidPercent: $paidPercent, note: $note, cancelReason: $cancelReason, history: $history, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class _$WorkTaskResponseCopyWith<$Res> implements $WorkTaskResponseCopyWith<$Res> {
  factory _$WorkTaskResponseCopyWith(_WorkTaskResponse value, $Res Function(_WorkTaskResponse) _then) = __$WorkTaskResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String siteId, String? clientId, String number, WorkTaskZone zone, String tierId, String workerName, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, DateTime plannedDate, DateTime? completedOn, WorkTaskStatus status, int progress, bool inPayslip, int paidPercent, String? note, String? cancelReason, List<WorkTaskHistory> history, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class __$WorkTaskResponseCopyWithImpl<$Res>
    implements _$WorkTaskResponseCopyWith<$Res> {
  __$WorkTaskResponseCopyWithImpl(this._self, this._then);

  final _WorkTaskResponse _self;
  final $Res Function(_WorkTaskResponse) _then;

/// Create a copy of WorkTaskResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? siteId = null,Object? clientId = freezed,Object? number = null,Object? zone = null,Object? tierId = null,Object? workerName = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? plannedDate = null,Object? completedOn = freezed,Object? status = null,Object? progress = null,Object? inPayslip = null,Object? paidPercent = null,Object? note = freezed,Object? cancelReason = freezed,Object? history = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_WorkTaskResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as WorkTaskZone,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,workerName: null == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,plannedDate: null == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,inPayslip: null == inPayslip ? _self.inPayslip : inPayslip // ignore: cast_nullable_to_non_nullable
as bool,paidPercent: null == paidPercent ? _self.paidPercent : paidPercent // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<WorkTaskHistory>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
