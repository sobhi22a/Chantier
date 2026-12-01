// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_report_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkReportResponse {

 String get siteId;/// Mois demandé (`AAAA-MM`) ; `null` = tout le chantier.
 String? get month; List<WorkReportWorker> get workers; List<Quantity> get totals;
/// Create a copy of WorkReportResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkReportResponseCopyWith<WorkReportResponse> get copyWith => _$WorkReportResponseCopyWithImpl<WorkReportResponse>(this as WorkReportResponse, _$identity);

  /// Serializes this WorkReportResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkReportResponse&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other.workers, workers)&&const DeepCollectionEquality().equals(other.totals, totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,month,const DeepCollectionEquality().hash(workers),const DeepCollectionEquality().hash(totals));

@override
String toString() {
  return 'WorkReportResponse(siteId: $siteId, month: $month, workers: $workers, totals: $totals)';
}


}

/// @nodoc
abstract mixin class $WorkReportResponseCopyWith<$Res>  {
  factory $WorkReportResponseCopyWith(WorkReportResponse value, $Res Function(WorkReportResponse) _then) = _$WorkReportResponseCopyWithImpl;
@useResult
$Res call({
 String siteId, String? month, List<WorkReportWorker> workers, List<Quantity> totals
});



}
/// @nodoc
class _$WorkReportResponseCopyWithImpl<$Res>
    implements $WorkReportResponseCopyWith<$Res> {
  _$WorkReportResponseCopyWithImpl(this._self, this._then);

  final WorkReportResponse _self;
  final $Res Function(WorkReportResponse) _then;

/// Create a copy of WorkReportResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? siteId = null,Object? month = freezed,Object? workers = null,Object? totals = null,}) {
  return _then(_self.copyWith(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String?,workers: null == workers ? _self.workers : workers // ignore: cast_nullable_to_non_nullable
as List<WorkReportWorker>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as List<Quantity>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkReportResponse implements WorkReportResponse {
  const _WorkReportResponse({required this.siteId, required this.month, required final  List<WorkReportWorker> workers, required final  List<Quantity> totals}): _workers = workers,_totals = totals;
  factory _WorkReportResponse.fromJson(Map<String, dynamic> json) => _$WorkReportResponseFromJson(json);

@override final  String siteId;
/// Mois demandé (`AAAA-MM`) ; `null` = tout le chantier.
@override final  String? month;
 final  List<WorkReportWorker> _workers;
@override List<WorkReportWorker> get workers {
  if (_workers is EqualUnmodifiableListView) return _workers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workers);
}

 final  List<Quantity> _totals;
@override List<Quantity> get totals {
  if (_totals is EqualUnmodifiableListView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_totals);
}


/// Create a copy of WorkReportResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkReportResponseCopyWith<_WorkReportResponse> get copyWith => __$WorkReportResponseCopyWithImpl<_WorkReportResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkReportResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkReportResponse&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.month, month) || other.month == month)&&const DeepCollectionEquality().equals(other._workers, _workers)&&const DeepCollectionEquality().equals(other._totals, _totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,siteId,month,const DeepCollectionEquality().hash(_workers),const DeepCollectionEquality().hash(_totals));

@override
String toString() {
  return 'WorkReportResponse(siteId: $siteId, month: $month, workers: $workers, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$WorkReportResponseCopyWith<$Res> implements $WorkReportResponseCopyWith<$Res> {
  factory _$WorkReportResponseCopyWith(_WorkReportResponse value, $Res Function(_WorkReportResponse) _then) = __$WorkReportResponseCopyWithImpl;
@override @useResult
$Res call({
 String siteId, String? month, List<WorkReportWorker> workers, List<Quantity> totals
});



}
/// @nodoc
class __$WorkReportResponseCopyWithImpl<$Res>
    implements _$WorkReportResponseCopyWith<$Res> {
  __$WorkReportResponseCopyWithImpl(this._self, this._then);

  final _WorkReportResponse _self;
  final $Res Function(_WorkReportResponse) _then;

/// Create a copy of WorkReportResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? siteId = null,Object? month = freezed,Object? workers = null,Object? totals = null,}) {
  return _then(_WorkReportResponse(
siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,month: freezed == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String?,workers: null == workers ? _self._workers : workers // ignore: cast_nullable_to_non_nullable
as List<WorkReportWorker>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as List<Quantity>,
  ));
}


}

// dart format on
