// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_work_task_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateWorkTaskRequest {

/// Version lue avec la tâche ; une version périmée donne 409 `CONFLIT_VERSION`.
 String get version;/// Zone.
 String get zoneId;/// Personne.
 String get tierId;/// Métier.
 String get tradeId;/// Quantité.
 double get quantity;/// Unité.
 MeasureUnit? get unit;/// Date prévue.
 DateTime? get plannedDate;/// Date de fin (tâche terminée seulement) ; absente : inchangée.
 DateTime? get completedOn;/// Remarque.
 String? get note;
/// Create a copy of UpdateWorkTaskRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateWorkTaskRequestCopyWith<UpdateWorkTaskRequest> get copyWith => _$UpdateWorkTaskRequestCopyWithImpl<UpdateWorkTaskRequest>(this as UpdateWorkTaskRequest, _$identity);

  /// Serializes this UpdateWorkTaskRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateWorkTaskRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,zoneId,tierId,tradeId,quantity,unit,plannedDate,completedOn,note);

@override
String toString() {
  return 'UpdateWorkTaskRequest(version: $version, zoneId: $zoneId, tierId: $tierId, tradeId: $tradeId, quantity: $quantity, unit: $unit, plannedDate: $plannedDate, completedOn: $completedOn, note: $note)';
}


}

/// @nodoc
abstract mixin class $UpdateWorkTaskRequestCopyWith<$Res>  {
  factory $UpdateWorkTaskRequestCopyWith(UpdateWorkTaskRequest value, $Res Function(UpdateWorkTaskRequest) _then) = _$UpdateWorkTaskRequestCopyWithImpl;
@useResult
$Res call({
 String version, String zoneId, String tierId, String tradeId, double quantity, MeasureUnit? unit, DateTime? plannedDate, DateTime? completedOn, String? note
});



}
/// @nodoc
class _$UpdateWorkTaskRequestCopyWithImpl<$Res>
    implements $UpdateWorkTaskRequestCopyWith<$Res> {
  _$UpdateWorkTaskRequestCopyWithImpl(this._self, this._then);

  final UpdateWorkTaskRequest _self;
  final $Res Function(UpdateWorkTaskRequest) _then;

/// Create a copy of UpdateWorkTaskRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? zoneId = null,Object? tierId = null,Object? tradeId = null,Object? quantity = null,Object? unit = freezed,Object? plannedDate = freezed,Object? completedOn = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateWorkTaskRequest implements UpdateWorkTaskRequest {
  const _UpdateWorkTaskRequest({required this.version, required this.zoneId, required this.tierId, required this.tradeId, required this.quantity, required this.unit, required this.plannedDate, this.completedOn, this.note});
  factory _UpdateWorkTaskRequest.fromJson(Map<String, dynamic> json) => _$UpdateWorkTaskRequestFromJson(json);

/// Version lue avec la tâche ; une version périmée donne 409 `CONFLIT_VERSION`.
@override final  String version;
/// Zone.
@override final  String zoneId;
/// Personne.
@override final  String tierId;
/// Métier.
@override final  String tradeId;
/// Quantité.
@override final  double quantity;
/// Unité.
@override final  MeasureUnit? unit;
/// Date prévue.
@override final  DateTime? plannedDate;
/// Date de fin (tâche terminée seulement) ; absente : inchangée.
@override final  DateTime? completedOn;
/// Remarque.
@override final  String? note;

/// Create a copy of UpdateWorkTaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateWorkTaskRequestCopyWith<_UpdateWorkTaskRequest> get copyWith => __$UpdateWorkTaskRequestCopyWithImpl<_UpdateWorkTaskRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateWorkTaskRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateWorkTaskRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,zoneId,tierId,tradeId,quantity,unit,plannedDate,completedOn,note);

@override
String toString() {
  return 'UpdateWorkTaskRequest(version: $version, zoneId: $zoneId, tierId: $tierId, tradeId: $tradeId, quantity: $quantity, unit: $unit, plannedDate: $plannedDate, completedOn: $completedOn, note: $note)';
}


}

/// @nodoc
abstract mixin class _$UpdateWorkTaskRequestCopyWith<$Res> implements $UpdateWorkTaskRequestCopyWith<$Res> {
  factory _$UpdateWorkTaskRequestCopyWith(_UpdateWorkTaskRequest value, $Res Function(_UpdateWorkTaskRequest) _then) = __$UpdateWorkTaskRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, String zoneId, String tierId, String tradeId, double quantity, MeasureUnit? unit, DateTime? plannedDate, DateTime? completedOn, String? note
});



}
/// @nodoc
class __$UpdateWorkTaskRequestCopyWithImpl<$Res>
    implements _$UpdateWorkTaskRequestCopyWith<$Res> {
  __$UpdateWorkTaskRequestCopyWithImpl(this._self, this._then);

  final _UpdateWorkTaskRequest _self;
  final $Res Function(_UpdateWorkTaskRequest) _then;

/// Create a copy of UpdateWorkTaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? zoneId = null,Object? tierId = null,Object? tradeId = null,Object? quantity = null,Object? unit = freezed,Object? plannedDate = freezed,Object? completedOn = freezed,Object? note = freezed,}) {
  return _then(_UpdateWorkTaskRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
