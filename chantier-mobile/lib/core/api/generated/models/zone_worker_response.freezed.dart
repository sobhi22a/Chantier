// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'zone_worker_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ZoneWorkerResponse {

 String get zoneId; String get taskId; String get taskNumber; String get tierId; String get workerName; String get tradeId; String get tradeNameFr; String? get tradeNameAr; Quantity get quantity; WorkTaskStatus get status; int get progress;
/// Create a copy of ZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneWorkerResponseCopyWith<ZoneWorkerResponse> get copyWith => _$ZoneWorkerResponseCopyWithImpl<ZoneWorkerResponse>(this as ZoneWorkerResponse, _$identity);

  /// Serializes this ZoneWorkerResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ZoneWorkerResponse&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,taskId,taskNumber,tierId,workerName,tradeId,tradeNameFr,tradeNameAr,quantity,status,progress);

@override
String toString() {
  return 'ZoneWorkerResponse(zoneId: $zoneId, taskId: $taskId, taskNumber: $taskNumber, tierId: $tierId, workerName: $workerName, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, status: $status, progress: $progress)';
}


}

/// @nodoc
abstract mixin class $ZoneWorkerResponseCopyWith<$Res>  {
  factory $ZoneWorkerResponseCopyWith(ZoneWorkerResponse value, $Res Function(ZoneWorkerResponse) _then) = _$ZoneWorkerResponseCopyWithImpl;
@useResult
$Res call({
 String zoneId, String taskId, String taskNumber, String tierId, String workerName, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, WorkTaskStatus status, int progress
});



}
/// @nodoc
class _$ZoneWorkerResponseCopyWithImpl<$Res>
    implements $ZoneWorkerResponseCopyWith<$Res> {
  _$ZoneWorkerResponseCopyWithImpl(this._self, this._then);

  final ZoneWorkerResponse _self;
  final $Res Function(ZoneWorkerResponse) _then;

/// Create a copy of ZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zoneId = null,Object? taskId = null,Object? taskNumber = null,Object? tierId = null,Object? workerName = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? status = null,Object? progress = null,}) {
  return _then(_self.copyWith(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,workerName: null == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ZoneWorkerResponse implements ZoneWorkerResponse {
  const _ZoneWorkerResponse({required this.zoneId, required this.taskId, required this.taskNumber, required this.tierId, required this.workerName, required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.quantity, required this.status, required this.progress});
  factory _ZoneWorkerResponse.fromJson(Map<String, dynamic> json) => _$ZoneWorkerResponseFromJson(json);

@override final  String zoneId;
@override final  String taskId;
@override final  String taskNumber;
@override final  String tierId;
@override final  String workerName;
@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
@override final  Quantity quantity;
@override final  WorkTaskStatus status;
@override final  int progress;

/// Create a copy of ZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ZoneWorkerResponseCopyWith<_ZoneWorkerResponse> get copyWith => __$ZoneWorkerResponseCopyWithImpl<_ZoneWorkerResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ZoneWorkerResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ZoneWorkerResponse&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.progress, progress) || other.progress == progress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,taskId,taskNumber,tierId,workerName,tradeId,tradeNameFr,tradeNameAr,quantity,status,progress);

@override
String toString() {
  return 'ZoneWorkerResponse(zoneId: $zoneId, taskId: $taskId, taskNumber: $taskNumber, tierId: $tierId, workerName: $workerName, tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, status: $status, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$ZoneWorkerResponseCopyWith<$Res> implements $ZoneWorkerResponseCopyWith<$Res> {
  factory _$ZoneWorkerResponseCopyWith(_ZoneWorkerResponse value, $Res Function(_ZoneWorkerResponse) _then) = __$ZoneWorkerResponseCopyWithImpl;
@override @useResult
$Res call({
 String zoneId, String taskId, String taskNumber, String tierId, String workerName, String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, WorkTaskStatus status, int progress
});



}
/// @nodoc
class __$ZoneWorkerResponseCopyWithImpl<$Res>
    implements _$ZoneWorkerResponseCopyWith<$Res> {
  __$ZoneWorkerResponseCopyWithImpl(this._self, this._then);

  final _ZoneWorkerResponse _self;
  final $Res Function(_ZoneWorkerResponse) _then;

/// Create a copy of ZoneWorkerResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zoneId = null,Object? taskId = null,Object? taskNumber = null,Object? tierId = null,Object? workerName = null,Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? status = null,Object? progress = null,}) {
  return _then(_ZoneWorkerResponse(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,workerName: null == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WorkTaskStatus,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
