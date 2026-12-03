// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_expense_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashExpenseResult {

 CashExpenseDetailResponse get expense; List<CashBoxResponse> get cashBoxes;
/// Create a copy of CashExpenseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashExpenseResultCopyWith<CashExpenseResult> get copyWith => _$CashExpenseResultCopyWithImpl<CashExpenseResult>(this as CashExpenseResult, _$identity);

  /// Serializes this CashExpenseResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashExpenseResult&&(identical(other.expense, expense) || other.expense == expense)&&const DeepCollectionEquality().equals(other.cashBoxes, cashBoxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expense,const DeepCollectionEquality().hash(cashBoxes));

@override
String toString() {
  return 'CashExpenseResult(expense: $expense, cashBoxes: $cashBoxes)';
}


}

/// @nodoc
abstract mixin class $CashExpenseResultCopyWith<$Res>  {
  factory $CashExpenseResultCopyWith(CashExpenseResult value, $Res Function(CashExpenseResult) _then) = _$CashExpenseResultCopyWithImpl;
@useResult
$Res call({
 CashExpenseDetailResponse expense, List<CashBoxResponse> cashBoxes
});



}
/// @nodoc
class _$CashExpenseResultCopyWithImpl<$Res>
    implements $CashExpenseResultCopyWith<$Res> {
  _$CashExpenseResultCopyWithImpl(this._self, this._then);

  final CashExpenseResult _self;
  final $Res Function(CashExpenseResult) _then;

/// Create a copy of CashExpenseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expense = null,Object? cashBoxes = null,}) {
  return _then(_self.copyWith(
expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as CashExpenseDetailResponse,cashBoxes: null == cashBoxes ? _self.cashBoxes : cashBoxes // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashExpenseResult implements CashExpenseResult {
  const _CashExpenseResult({required this.expense, required final  List<CashBoxResponse> cashBoxes}): _cashBoxes = cashBoxes;
  factory _CashExpenseResult.fromJson(Map<String, dynamic> json) => _$CashExpenseResultFromJson(json);

@override final  CashExpenseDetailResponse expense;
 final  List<CashBoxResponse> _cashBoxes;
@override List<CashBoxResponse> get cashBoxes {
  if (_cashBoxes is EqualUnmodifiableListView) return _cashBoxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cashBoxes);
}


/// Create a copy of CashExpenseResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashExpenseResultCopyWith<_CashExpenseResult> get copyWith => __$CashExpenseResultCopyWithImpl<_CashExpenseResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashExpenseResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashExpenseResult&&(identical(other.expense, expense) || other.expense == expense)&&const DeepCollectionEquality().equals(other._cashBoxes, _cashBoxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,expense,const DeepCollectionEquality().hash(_cashBoxes));

@override
String toString() {
  return 'CashExpenseResult(expense: $expense, cashBoxes: $cashBoxes)';
}


}

/// @nodoc
abstract mixin class _$CashExpenseResultCopyWith<$Res> implements $CashExpenseResultCopyWith<$Res> {
  factory _$CashExpenseResultCopyWith(_CashExpenseResult value, $Res Function(_CashExpenseResult) _then) = __$CashExpenseResultCopyWithImpl;
@override @useResult
$Res call({
 CashExpenseDetailResponse expense, List<CashBoxResponse> cashBoxes
});



}
/// @nodoc
class __$CashExpenseResultCopyWithImpl<$Res>
    implements _$CashExpenseResultCopyWith<$Res> {
  __$CashExpenseResultCopyWithImpl(this._self, this._then);

  final _CashExpenseResult _self;
  final $Res Function(_CashExpenseResult) _then;

/// Create a copy of CashExpenseResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expense = null,Object? cashBoxes = null,}) {
  return _then(_CashExpenseResult(
expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as CashExpenseDetailResponse,cashBoxes: null == cashBoxes ? _self._cashBoxes : cashBoxes // ignore: cast_nullable_to_non_nullable
as List<CashBoxResponse>,
  ));
}


}

// dart format on
