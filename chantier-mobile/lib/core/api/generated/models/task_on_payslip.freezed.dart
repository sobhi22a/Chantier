// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_on_payslip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskOnPayslip {

 int get percent; double get unitPrice; double get amount;
/// Create a copy of TaskOnPayslip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskOnPayslipCopyWith<TaskOnPayslip> get copyWith => _$TaskOnPayslipCopyWithImpl<TaskOnPayslip>(this as TaskOnPayslip, _$identity);

  /// Serializes this TaskOnPayslip to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskOnPayslip&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,percent,unitPrice,amount);

@override
String toString() {
  return 'TaskOnPayslip(percent: $percent, unitPrice: $unitPrice, amount: $amount)';
}


}

/// @nodoc
abstract mixin class $TaskOnPayslipCopyWith<$Res>  {
  factory $TaskOnPayslipCopyWith(TaskOnPayslip value, $Res Function(TaskOnPayslip) _then) = _$TaskOnPayslipCopyWithImpl;
@useResult
$Res call({
 int percent, double unitPrice, double amount
});



}
/// @nodoc
class _$TaskOnPayslipCopyWithImpl<$Res>
    implements $TaskOnPayslipCopyWith<$Res> {
  _$TaskOnPayslipCopyWithImpl(this._self, this._then);

  final TaskOnPayslip _self;
  final $Res Function(TaskOnPayslip) _then;

/// Create a copy of TaskOnPayslip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? percent = null,Object? unitPrice = null,Object? amount = null,}) {
  return _then(_self.copyWith(
percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TaskOnPayslip implements TaskOnPayslip {
  const _TaskOnPayslip({required this.percent, required this.unitPrice, required this.amount});
  factory _TaskOnPayslip.fromJson(Map<String, dynamic> json) => _$TaskOnPayslipFromJson(json);

@override final  int percent;
@override final  double unitPrice;
@override final  double amount;

/// Create a copy of TaskOnPayslip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskOnPayslipCopyWith<_TaskOnPayslip> get copyWith => __$TaskOnPayslipCopyWithImpl<_TaskOnPayslip>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskOnPayslipToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskOnPayslip&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.amount, amount) || other.amount == amount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,percent,unitPrice,amount);

@override
String toString() {
  return 'TaskOnPayslip(percent: $percent, unitPrice: $unitPrice, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$TaskOnPayslipCopyWith<$Res> implements $TaskOnPayslipCopyWith<$Res> {
  factory _$TaskOnPayslipCopyWith(_TaskOnPayslip value, $Res Function(_TaskOnPayslip) _then) = __$TaskOnPayslipCopyWithImpl;
@override @useResult
$Res call({
 int percent, double unitPrice, double amount
});



}
/// @nodoc
class __$TaskOnPayslipCopyWithImpl<$Res>
    implements _$TaskOnPayslipCopyWith<$Res> {
  __$TaskOnPayslipCopyWithImpl(this._self, this._then);

  final _TaskOnPayslip _self;
  final $Res Function(_TaskOnPayslip) _then;

/// Create a copy of TaskOnPayslip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? percent = null,Object? unitPrice = null,Object? amount = null,}) {
  return _then(_TaskOnPayslip(
percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
