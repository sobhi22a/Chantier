// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payslip_line_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayslipLineResponse {

 String get taskId; String get taskNumber; String get siteId; String get siteName; String get tradeNameFr; String? get tradeNameAr; Quantity get quantity; double get unitPrice;/// Avancement de la tâche à la saisie, en %.
 int get progress;/// Part du salaire de la tâche sur cette fiche, en %.
 int get percent; double get amount; DateTime? get completedOn;
/// Create a copy of PayslipLineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayslipLineResponseCopyWith<PayslipLineResponse> get copyWith => _$PayslipLineResponseCopyWithImpl<PayslipLineResponse>(this as PayslipLineResponse, _$identity);

  /// Serializes this PayslipLineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayslipLineResponse&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,taskNumber,siteId,siteName,tradeNameFr,tradeNameAr,quantity,unitPrice,progress,percent,amount,completedOn);

@override
String toString() {
  return 'PayslipLineResponse(taskId: $taskId, taskNumber: $taskNumber, siteId: $siteId, siteName: $siteName, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, unitPrice: $unitPrice, progress: $progress, percent: $percent, amount: $amount, completedOn: $completedOn)';
}


}

/// @nodoc
abstract mixin class $PayslipLineResponseCopyWith<$Res>  {
  factory $PayslipLineResponseCopyWith(PayslipLineResponse value, $Res Function(PayslipLineResponse) _then) = _$PayslipLineResponseCopyWithImpl;
@useResult
$Res call({
 String taskId, String taskNumber, String siteId, String siteName, String tradeNameFr, String? tradeNameAr, Quantity quantity, double unitPrice, int progress, int percent, double amount, DateTime? completedOn
});



}
/// @nodoc
class _$PayslipLineResponseCopyWithImpl<$Res>
    implements $PayslipLineResponseCopyWith<$Res> {
  _$PayslipLineResponseCopyWithImpl(this._self, this._then);

  final PayslipLineResponse _self;
  final $Res Function(PayslipLineResponse) _then;

/// Create a copy of PayslipLineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? taskId = null,Object? taskNumber = null,Object? siteId = null,Object? siteName = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? unitPrice = null,Object? progress = null,Object? percent = null,Object? amount = null,Object? completedOn = freezed,}) {
  return _then(_self.copyWith(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayslipLineResponse implements PayslipLineResponse {
  const _PayslipLineResponse({required this.taskId, required this.taskNumber, required this.siteId, required this.siteName, required this.tradeNameFr, required this.tradeNameAr, required this.quantity, required this.unitPrice, required this.progress, required this.percent, required this.amount, required this.completedOn});
  factory _PayslipLineResponse.fromJson(Map<String, dynamic> json) => _$PayslipLineResponseFromJson(json);

@override final  String taskId;
@override final  String taskNumber;
@override final  String siteId;
@override final  String siteName;
@override final  String tradeNameFr;
@override final  String? tradeNameAr;
@override final  Quantity quantity;
@override final  double unitPrice;
/// Avancement de la tâche à la saisie, en %.
@override final  int progress;
/// Part du salaire de la tâche sur cette fiche, en %.
@override final  int percent;
@override final  double amount;
@override final  DateTime? completedOn;

/// Create a copy of PayslipLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayslipLineResponseCopyWith<_PayslipLineResponse> get copyWith => __$PayslipLineResponseCopyWithImpl<_PayslipLineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayslipLineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayslipLineResponse&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.taskNumber, taskNumber) || other.taskNumber == taskNumber)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.tradeNameFr, tradeNameFr) || other.tradeNameFr == tradeNameFr)&&(identical(other.tradeNameAr, tradeNameAr) || other.tradeNameAr == tradeNameAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.progress, progress) || other.progress == progress)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.completedOn, completedOn) || other.completedOn == completedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,taskId,taskNumber,siteId,siteName,tradeNameFr,tradeNameAr,quantity,unitPrice,progress,percent,amount,completedOn);

@override
String toString() {
  return 'PayslipLineResponse(taskId: $taskId, taskNumber: $taskNumber, siteId: $siteId, siteName: $siteName, tradeNameFr: $tradeNameFr, tradeNameAr: $tradeNameAr, quantity: $quantity, unitPrice: $unitPrice, progress: $progress, percent: $percent, amount: $amount, completedOn: $completedOn)';
}


}

/// @nodoc
abstract mixin class _$PayslipLineResponseCopyWith<$Res> implements $PayslipLineResponseCopyWith<$Res> {
  factory _$PayslipLineResponseCopyWith(_PayslipLineResponse value, $Res Function(_PayslipLineResponse) _then) = __$PayslipLineResponseCopyWithImpl;
@override @useResult
$Res call({
 String taskId, String taskNumber, String siteId, String siteName, String tradeNameFr, String? tradeNameAr, Quantity quantity, double unitPrice, int progress, int percent, double amount, DateTime? completedOn
});



}
/// @nodoc
class __$PayslipLineResponseCopyWithImpl<$Res>
    implements _$PayslipLineResponseCopyWith<$Res> {
  __$PayslipLineResponseCopyWithImpl(this._self, this._then);

  final _PayslipLineResponse _self;
  final $Res Function(_PayslipLineResponse) _then;

/// Create a copy of PayslipLineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? taskId = null,Object? taskNumber = null,Object? siteId = null,Object? siteName = null,Object? tradeNameFr = null,Object? tradeNameAr = freezed,Object? quantity = null,Object? unitPrice = null,Object? progress = null,Object? percent = null,Object? amount = null,Object? completedOn = freezed,}) {
  return _then(_PayslipLineResponse(
taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,taskNumber: null == taskNumber ? _self.taskNumber : taskNumber // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,tradeNameFr: null == tradeNameFr ? _self.tradeNameFr : tradeNameFr // ignore: cast_nullable_to_non_nullable
as String,tradeNameAr: freezed == tradeNameAr ? _self.tradeNameAr : tradeNameAr // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,progress: null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as int,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,completedOn: freezed == completedOn ? _self.completedOn : completedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
