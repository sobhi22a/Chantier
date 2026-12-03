// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_closure_blockers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashClosureBlockers {

 double get balance; List<String> get pendingTransfers; List<String> get expensesToControl;
/// Create a copy of CashClosureBlockers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashClosureBlockersCopyWith<CashClosureBlockers> get copyWith => _$CashClosureBlockersCopyWithImpl<CashClosureBlockers>(this as CashClosureBlockers, _$identity);

  /// Serializes this CashClosureBlockers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashClosureBlockers&&(identical(other.balance, balance) || other.balance == balance)&&const DeepCollectionEquality().equals(other.pendingTransfers, pendingTransfers)&&const DeepCollectionEquality().equals(other.expensesToControl, expensesToControl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,balance,const DeepCollectionEquality().hash(pendingTransfers),const DeepCollectionEquality().hash(expensesToControl));

@override
String toString() {
  return 'CashClosureBlockers(balance: $balance, pendingTransfers: $pendingTransfers, expensesToControl: $expensesToControl)';
}


}

/// @nodoc
abstract mixin class $CashClosureBlockersCopyWith<$Res>  {
  factory $CashClosureBlockersCopyWith(CashClosureBlockers value, $Res Function(CashClosureBlockers) _then) = _$CashClosureBlockersCopyWithImpl;
@useResult
$Res call({
 double balance, List<String> pendingTransfers, List<String> expensesToControl
});



}
/// @nodoc
class _$CashClosureBlockersCopyWithImpl<$Res>
    implements $CashClosureBlockersCopyWith<$Res> {
  _$CashClosureBlockersCopyWithImpl(this._self, this._then);

  final CashClosureBlockers _self;
  final $Res Function(CashClosureBlockers) _then;

/// Create a copy of CashClosureBlockers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balance = null,Object? pendingTransfers = null,Object? expensesToControl = null,}) {
  return _then(_self.copyWith(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,pendingTransfers: null == pendingTransfers ? _self.pendingTransfers : pendingTransfers // ignore: cast_nullable_to_non_nullable
as List<String>,expensesToControl: null == expensesToControl ? _self.expensesToControl : expensesToControl // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashClosureBlockers implements CashClosureBlockers {
  const _CashClosureBlockers({required this.balance, required final  List<String> pendingTransfers, required final  List<String> expensesToControl}): _pendingTransfers = pendingTransfers,_expensesToControl = expensesToControl;
  factory _CashClosureBlockers.fromJson(Map<String, dynamic> json) => _$CashClosureBlockersFromJson(json);

@override final  double balance;
 final  List<String> _pendingTransfers;
@override List<String> get pendingTransfers {
  if (_pendingTransfers is EqualUnmodifiableListView) return _pendingTransfers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingTransfers);
}

 final  List<String> _expensesToControl;
@override List<String> get expensesToControl {
  if (_expensesToControl is EqualUnmodifiableListView) return _expensesToControl;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expensesToControl);
}


/// Create a copy of CashClosureBlockers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashClosureBlockersCopyWith<_CashClosureBlockers> get copyWith => __$CashClosureBlockersCopyWithImpl<_CashClosureBlockers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashClosureBlockersToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashClosureBlockers&&(identical(other.balance, balance) || other.balance == balance)&&const DeepCollectionEquality().equals(other._pendingTransfers, _pendingTransfers)&&const DeepCollectionEquality().equals(other._expensesToControl, _expensesToControl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,balance,const DeepCollectionEquality().hash(_pendingTransfers),const DeepCollectionEquality().hash(_expensesToControl));

@override
String toString() {
  return 'CashClosureBlockers(balance: $balance, pendingTransfers: $pendingTransfers, expensesToControl: $expensesToControl)';
}


}

/// @nodoc
abstract mixin class _$CashClosureBlockersCopyWith<$Res> implements $CashClosureBlockersCopyWith<$Res> {
  factory _$CashClosureBlockersCopyWith(_CashClosureBlockers value, $Res Function(_CashClosureBlockers) _then) = __$CashClosureBlockersCopyWithImpl;
@override @useResult
$Res call({
 double balance, List<String> pendingTransfers, List<String> expensesToControl
});



}
/// @nodoc
class __$CashClosureBlockersCopyWithImpl<$Res>
    implements _$CashClosureBlockersCopyWith<$Res> {
  __$CashClosureBlockersCopyWithImpl(this._self, this._then);

  final _CashClosureBlockers _self;
  final $Res Function(_CashClosureBlockers) _then;

/// Create a copy of CashClosureBlockers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balance = null,Object? pendingTransfers = null,Object? expensesToControl = null,}) {
  return _then(_CashClosureBlockers(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,pendingTransfers: null == pendingTransfers ? _self._pendingTransfers : pendingTransfers // ignore: cast_nullable_to_non_nullable
as List<String>,expensesToControl: null == expensesToControl ? _self._expensesToControl : expensesToControl // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
