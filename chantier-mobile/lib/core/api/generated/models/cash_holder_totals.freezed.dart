// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_holder_totals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashHolderTotals {

 int get openBoxCount; double get receivedAmount; double get returnedAmount; double get spentAmount; double get balance; double get available; int get toControlCount; double get toControlAmount; double get rejectedAmount;
/// Create a copy of CashHolderTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashHolderTotalsCopyWith<CashHolderTotals> get copyWith => _$CashHolderTotalsCopyWithImpl<CashHolderTotals>(this as CashHolderTotals, _$identity);

  /// Serializes this CashHolderTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashHolderTotals&&(identical(other.openBoxCount, openBoxCount) || other.openBoxCount == openBoxCount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,openBoxCount,receivedAmount,returnedAmount,spentAmount,balance,available,toControlCount,toControlAmount,rejectedAmount);

@override
String toString() {
  return 'CashHolderTotals(openBoxCount: $openBoxCount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, balance: $balance, available: $available, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount)';
}


}

/// @nodoc
abstract mixin class $CashHolderTotalsCopyWith<$Res>  {
  factory $CashHolderTotalsCopyWith(CashHolderTotals value, $Res Function(CashHolderTotals) _then) = _$CashHolderTotalsCopyWithImpl;
@useResult
$Res call({
 int openBoxCount, double receivedAmount, double returnedAmount, double spentAmount, double balance, double available, int toControlCount, double toControlAmount, double rejectedAmount
});



}
/// @nodoc
class _$CashHolderTotalsCopyWithImpl<$Res>
    implements $CashHolderTotalsCopyWith<$Res> {
  _$CashHolderTotalsCopyWithImpl(this._self, this._then);

  final CashHolderTotals _self;
  final $Res Function(CashHolderTotals) _then;

/// Create a copy of CashHolderTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? openBoxCount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? balance = null,Object? available = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,}) {
  return _then(_self.copyWith(
openBoxCount: null == openBoxCount ? _self.openBoxCount : openBoxCount // ignore: cast_nullable_to_non_nullable
as int,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashHolderTotals implements CashHolderTotals {
  const _CashHolderTotals({required this.openBoxCount, required this.receivedAmount, required this.returnedAmount, required this.spentAmount, required this.balance, required this.available, required this.toControlCount, required this.toControlAmount, required this.rejectedAmount});
  factory _CashHolderTotals.fromJson(Map<String, dynamic> json) => _$CashHolderTotalsFromJson(json);

@override final  int openBoxCount;
@override final  double receivedAmount;
@override final  double returnedAmount;
@override final  double spentAmount;
@override final  double balance;
@override final  double available;
@override final  int toControlCount;
@override final  double toControlAmount;
@override final  double rejectedAmount;

/// Create a copy of CashHolderTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashHolderTotalsCopyWith<_CashHolderTotals> get copyWith => __$CashHolderTotalsCopyWithImpl<_CashHolderTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashHolderTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashHolderTotals&&(identical(other.openBoxCount, openBoxCount) || other.openBoxCount == openBoxCount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,openBoxCount,receivedAmount,returnedAmount,spentAmount,balance,available,toControlCount,toControlAmount,rejectedAmount);

@override
String toString() {
  return 'CashHolderTotals(openBoxCount: $openBoxCount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, balance: $balance, available: $available, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount)';
}


}

/// @nodoc
abstract mixin class _$CashHolderTotalsCopyWith<$Res> implements $CashHolderTotalsCopyWith<$Res> {
  factory _$CashHolderTotalsCopyWith(_CashHolderTotals value, $Res Function(_CashHolderTotals) _then) = __$CashHolderTotalsCopyWithImpl;
@override @useResult
$Res call({
 int openBoxCount, double receivedAmount, double returnedAmount, double spentAmount, double balance, double available, int toControlCount, double toControlAmount, double rejectedAmount
});



}
/// @nodoc
class __$CashHolderTotalsCopyWithImpl<$Res>
    implements _$CashHolderTotalsCopyWith<$Res> {
  __$CashHolderTotalsCopyWithImpl(this._self, this._then);

  final _CashHolderTotals _self;
  final $Res Function(_CashHolderTotals) _then;

/// Create a copy of CashHolderTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? openBoxCount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? balance = null,Object? available = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,}) {
  return _then(_CashHolderTotals(
openBoxCount: null == openBoxCount ? _self.openBoxCount : openBoxCount // ignore: cast_nullable_to_non_nullable
as int,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
