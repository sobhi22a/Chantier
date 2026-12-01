// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_month_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollMonthResponse {

 String get month; double get total; double get paid; double get remaining;/// Fiches non payées du mois, toutes personnes confondues (celles qu'une prime touche).
 int get unpaidCount; List<PayrollRow> get rows;
/// Create a copy of PayrollMonthResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollMonthResponseCopyWith<PayrollMonthResponse> get copyWith => _$PayrollMonthResponseCopyWithImpl<PayrollMonthResponse>(this as PayrollMonthResponse, _$identity);

  /// Serializes this PayrollMonthResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollMonthResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.total, total) || other.total == total)&&(identical(other.paid, paid) || other.paid == paid)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.unpaidCount, unpaidCount) || other.unpaidCount == unpaidCount)&&const DeepCollectionEquality().equals(other.rows, rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,total,paid,remaining,unpaidCount,const DeepCollectionEquality().hash(rows));

@override
String toString() {
  return 'PayrollMonthResponse(month: $month, total: $total, paid: $paid, remaining: $remaining, unpaidCount: $unpaidCount, rows: $rows)';
}


}

/// @nodoc
abstract mixin class $PayrollMonthResponseCopyWith<$Res>  {
  factory $PayrollMonthResponseCopyWith(PayrollMonthResponse value, $Res Function(PayrollMonthResponse) _then) = _$PayrollMonthResponseCopyWithImpl;
@useResult
$Res call({
 String month, double total, double paid, double remaining, int unpaidCount, List<PayrollRow> rows
});



}
/// @nodoc
class _$PayrollMonthResponseCopyWithImpl<$Res>
    implements $PayrollMonthResponseCopyWith<$Res> {
  _$PayrollMonthResponseCopyWithImpl(this._self, this._then);

  final PayrollMonthResponse _self;
  final $Res Function(PayrollMonthResponse) _then;

/// Create a copy of PayrollMonthResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? total = null,Object? paid = null,Object? remaining = null,Object? unpaidCount = null,Object? rows = null,}) {
  return _then(_self.copyWith(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,paid: null == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as double,unpaidCount: null == unpaidCount ? _self.unpaidCount : unpaidCount // ignore: cast_nullable_to_non_nullable
as int,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollRow>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollMonthResponse implements PayrollMonthResponse {
  const _PayrollMonthResponse({required this.month, required this.total, required this.paid, required this.remaining, required this.unpaidCount, required final  List<PayrollRow> rows}): _rows = rows;
  factory _PayrollMonthResponse.fromJson(Map<String, dynamic> json) => _$PayrollMonthResponseFromJson(json);

@override final  String month;
@override final  double total;
@override final  double paid;
@override final  double remaining;
/// Fiches non payées du mois, toutes personnes confondues (celles qu'une prime touche).
@override final  int unpaidCount;
 final  List<PayrollRow> _rows;
@override List<PayrollRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}


/// Create a copy of PayrollMonthResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollMonthResponseCopyWith<_PayrollMonthResponse> get copyWith => __$PayrollMonthResponseCopyWithImpl<_PayrollMonthResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollMonthResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollMonthResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.total, total) || other.total == total)&&(identical(other.paid, paid) || other.paid == paid)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.unpaidCount, unpaidCount) || other.unpaidCount == unpaidCount)&&const DeepCollectionEquality().equals(other._rows, _rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,total,paid,remaining,unpaidCount,const DeepCollectionEquality().hash(_rows));

@override
String toString() {
  return 'PayrollMonthResponse(month: $month, total: $total, paid: $paid, remaining: $remaining, unpaidCount: $unpaidCount, rows: $rows)';
}


}

/// @nodoc
abstract mixin class _$PayrollMonthResponseCopyWith<$Res> implements $PayrollMonthResponseCopyWith<$Res> {
  factory _$PayrollMonthResponseCopyWith(_PayrollMonthResponse value, $Res Function(_PayrollMonthResponse) _then) = __$PayrollMonthResponseCopyWithImpl;
@override @useResult
$Res call({
 String month, double total, double paid, double remaining, int unpaidCount, List<PayrollRow> rows
});



}
/// @nodoc
class __$PayrollMonthResponseCopyWithImpl<$Res>
    implements _$PayrollMonthResponseCopyWith<$Res> {
  __$PayrollMonthResponseCopyWithImpl(this._self, this._then);

  final _PayrollMonthResponse _self;
  final $Res Function(_PayrollMonthResponse) _then;

/// Create a copy of PayrollMonthResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? total = null,Object? paid = null,Object? remaining = null,Object? unpaidCount = null,Object? rows = null,}) {
  return _then(_PayrollMonthResponse(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,paid: null == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as double,unpaidCount: null == unpaidCount ? _self.unpaidCount : unpaidCount // ignore: cast_nullable_to_non_nullable
as int,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollRow>,
  ));
}


}

// dart format on
