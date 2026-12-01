// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_report_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkReportLine {

 String get tradeId; String get tradeNameFr; String? get tradeNameAr;/// Terminé, réception comprise.
 Quantity get quantity;/// Dont réceptionné.
 Quantity get acceptedQuantity; int get taskCount; int get zoneCount;
/// Create a copy of WorkReportLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkReportLineCopyWith<WorkReportLine> get copyWith => _$WorkReportLineCopyWithImpl<WorkReportLine>(this as WorkReportLine, _$identity);

  /// Serializes this WorkReportLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkReportLine&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.acceptedQuantity, acceptedQuantity) || other.acceptedQuantity == acceptedQuantity)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.zoneCount, zoneCount) || other.zoneCount == zoneCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,quantity,acceptedQuantity,taskCount,zoneCount);

@override
String toString() {
  return 'WorkReportLine(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, acceptedQuantity: $acceptedQuantity, taskCount: $taskCount, zoneCount: $zoneCount)';
}


}

/// @nodoc
abstract mixin class $WorkReportLineCopyWith<$Res>  {
  factory $WorkReportLineCopyWith(WorkReportLine value, $Res Function(WorkReportLine) _then) = _$WorkReportLineCopyWithImpl;
@useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, Quantity acceptedQuantity, int taskCount, int zoneCount
});



}
/// @nodoc
class _$WorkReportLineCopyWithImpl<$Res>
    implements $WorkReportLineCopyWith<$Res> {
  _$WorkReportLineCopyWithImpl(this._self, this._then);

  final WorkReportLine _self;
  final $Res Function(WorkReportLine) _then;

/// Create a copy of WorkReportLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? acceptedQuantity = null,Object? taskCount = null,Object? zoneCount = null,}) {
  return _then(_self.copyWith(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,acceptedQuantity: null == acceptedQuantity ? _self.acceptedQuantity : acceptedQuantity // ignore: cast_nullable_to_non_nullable
as Quantity,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,zoneCount: null == zoneCount ? _self.zoneCount : zoneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkReportLine implements WorkReportLine {
  const _WorkReportLine({required this.tradeId, required this.tradeNameFr, required this.tradeNameAr, required this.quantity, required this.acceptedQuantity, required this.taskCount, required this.zoneCount});
  factory _WorkReportLine.fromJson(Map<String, dynamic> json) => _$WorkReportLineFromJson(json);

@override final  String tradeId;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
/// Terminé, réception comprise.
@override final  Quantity quantity;
/// Dont réceptionné.
@override final  Quantity acceptedQuantity;
@override final  int taskCount;
@override final  int zoneCount;

/// Create a copy of WorkReportLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkReportLineCopyWith<_WorkReportLine> get copyWith => __$WorkReportLineCopyWithImpl<_WorkReportLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkReportLineToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkReportLine&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.acceptedQuantity, acceptedQuantity) || other.acceptedQuantity == acceptedQuantity)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.zoneCount, zoneCount) || other.zoneCount == zoneCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,tradeNameFr,tradeNameAr,quantity,acceptedQuantity,taskCount,zoneCount);

@override
String toString() {
  return 'WorkReportLine(tradeId: $tradeId, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, acceptedQuantity: $acceptedQuantity, taskCount: $taskCount, zoneCount: $zoneCount)';
}


}

/// @nodoc
abstract mixin class _$WorkReportLineCopyWith<$Res> implements $WorkReportLineCopyWith<$Res> {
  factory _$WorkReportLineCopyWith(_WorkReportLine value, $Res Function(_WorkReportLine) _then) = __$WorkReportLineCopyWithImpl;
@override @useResult
$Res call({
 String tradeId, String tradeNameFr, String? tradeNameAr, Quantity quantity, Quantity acceptedQuantity, int taskCount, int zoneCount
});



}
/// @nodoc
class __$WorkReportLineCopyWithImpl<$Res>
    implements _$WorkReportLineCopyWith<$Res> {
  __$WorkReportLineCopyWithImpl(this._self, this._then);

  final _WorkReportLine _self;
  final $Res Function(_WorkReportLine) _then;

/// Create a copy of WorkReportLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tradeId = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? acceptedQuantity = null,Object? taskCount = null,Object? zoneCount = null,}) {
  return _then(_WorkReportLine(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,acceptedQuantity: null == acceptedQuantity ? _self.acceptedQuantity : acceptedQuantity // ignore: cast_nullable_to_non_nullable
as Quantity,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,zoneCount: null == zoneCount ? _self.zoneCount : zoneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
