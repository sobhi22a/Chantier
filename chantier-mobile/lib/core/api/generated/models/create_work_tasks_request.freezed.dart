// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_work_tasks_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateWorkTasksRequest {

/// Personne, affectée au chantier.
 String get tierId;/// Métier de la tâche, parmi ceux de la personne.
 String get tradeId;/// Unité des quantités.
 MeasureUnit? get unit;/// Date prévue (complète).
 DateTime? get plannedDate;/// Une ligne par zone (1 à 100).
 List<WorkTaskLineBody> get lines;/// Date de fin, si le travail est déjà fait ; jamais dans le futur.
 DateTime? get completedOn;/// Remarque.
 String? get note;
/// Create a copy of CreateWorkTasksRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateWorkTasksRequestCopyWith<CreateWorkTasksRequest> get copyWith => _$CreateWorkTasksRequestCopyWithImpl<CreateWorkTasksRequest>(this as CreateWorkTasksRequest, _$identity);

  /// Serializes this CreateWorkTasksRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateWorkTasksRequest&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&const DeepCollectionEquality().equals(other.lines, lines)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,tradeId,unit,plannedDate,const DeepCollectionEquality().hash(lines),completedOn,note);

@override
String toString() {
  return 'CreateWorkTasksRequest(tierId: $tierId, tradeId: $tradeId, unit: $unit, plannedDate: $plannedDate, lines: $lines, completedOn: $completedOn, note: $note)';
}


}

/// @nodoc
abstract mixin class $CreateWorkTasksRequestCopyWith<$Res>  {
  factory $CreateWorkTasksRequestCopyWith(CreateWorkTasksRequest value, $Res Function(CreateWorkTasksRequest) _then) = _$CreateWorkTasksRequestCopyWithImpl;
@useResult
$Res call({
 String tierId, String tradeId, MeasureUnit? unit, DateTime? plannedDate, List<WorkTaskLineBody> lines, DateTime? completedOn, String? note
});



}
/// @nodoc
class _$CreateWorkTasksRequestCopyWithImpl<$Res>
    implements $CreateWorkTasksRequestCopyWith<$Res> {
  _$CreateWorkTasksRequestCopyWithImpl(this._self, this._then);

  final CreateWorkTasksRequest _self;
  final $Res Function(CreateWorkTasksRequest) _then;

/// Create a copy of CreateWorkTasksRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? tradeId = null,Object? unit = freezed,Object? plannedDate = freezed,Object? lines = null,Object? completedOn = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<WorkTaskLineBody>,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateWorkTasksRequest implements CreateWorkTasksRequest {
  const _CreateWorkTasksRequest({required this.tierId, required this.tradeId, required this.unit, required this.plannedDate, required final  List<WorkTaskLineBody> lines, this.completedOn, this.note}): _lines = lines;
  factory _CreateWorkTasksRequest.fromJson(Map<String, dynamic> json) => _$CreateWorkTasksRequestFromJson(json);

/// Personne, affectée au chantier.
@override final  String tierId;
/// Métier de la tâche, parmi ceux de la personne.
@override final  String tradeId;
/// Unité des quantités.
@override final  MeasureUnit? unit;
/// Date prévue (complète).
@override final  DateTime? plannedDate;
/// Une ligne par zone (1 à 100).
 final  List<WorkTaskLineBody> _lines;
/// Une ligne par zone (1 à 100).
@override List<WorkTaskLineBody> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Date de fin, si le travail est déjà fait ; jamais dans le futur.
@override final  DateTime? completedOn;
/// Remarque.
@override final  String? note;

/// Create a copy of CreateWorkTasksRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateWorkTasksRequestCopyWith<_CreateWorkTasksRequest> get copyWith => __$CreateWorkTasksRequestCopyWithImpl<_CreateWorkTasksRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateWorkTasksRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateWorkTasksRequest&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.plannedDate, plannedDate) || other.plannedDate == plannedDate)&&const DeepCollectionEquality().equals(other._lines, _lines)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,tradeId,unit,plannedDate,const DeepCollectionEquality().hash(_lines),completedOn,note);

@override
String toString() {
  return 'CreateWorkTasksRequest(tierId: $tierId, tradeId: $tradeId, unit: $unit, plannedDate: $plannedDate, lines: $lines, completedOn: $completedOn, note: $note)';
}


}

/// @nodoc
abstract mixin class _$CreateWorkTasksRequestCopyWith<$Res> implements $CreateWorkTasksRequestCopyWith<$Res> {
  factory _$CreateWorkTasksRequestCopyWith(_CreateWorkTasksRequest value, $Res Function(_CreateWorkTasksRequest) _then) = __$CreateWorkTasksRequestCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String tradeId, MeasureUnit? unit, DateTime? plannedDate, List<WorkTaskLineBody> lines, DateTime? completedOn, String? note
});



}
/// @nodoc
class __$CreateWorkTasksRequestCopyWithImpl<$Res>
    implements _$CreateWorkTasksRequestCopyWith<$Res> {
  __$CreateWorkTasksRequestCopyWithImpl(this._self, this._then);

  final _CreateWorkTasksRequest _self;
  final $Res Function(_CreateWorkTasksRequest) _then;

/// Create a copy of CreateWorkTasksRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? tradeId = null,Object? unit = freezed,Object? plannedDate = freezed,Object? lines = null,Object? completedOn = freezed,Object? note = freezed,}) {
  return _then(_CreateWorkTasksRequest(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as MeasureUnit?,plannedDate: freezed == plannedDate ? _self.plannedDate : plannedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<WorkTaskLineBody>,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
