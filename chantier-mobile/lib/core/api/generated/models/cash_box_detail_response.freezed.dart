// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_box_detail_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashBoxDetailResponse {

 CashBoxResponse get cashBox; List<CashTransferResponse> get pendingTransfers; List<CashExpenseResponse> get expensesToComplete; List<CashExpenseResponse> get recentlyRejected; CashClosureBlockers? get closureBlockers;
/// Create a copy of CashBoxDetailResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashBoxDetailResponseCopyWith<CashBoxDetailResponse> get copyWith => _$CashBoxDetailResponseCopyWithImpl<CashBoxDetailResponse>(this as CashBoxDetailResponse, _$identity);

  /// Serializes this CashBoxDetailResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashBoxDetailResponse&&(identical(other.cashBox, cashBox) || other.cashBox == cashBox)&&const DeepCollectionEquality().equals(other.pendingTransfers, pendingTransfers)&&const DeepCollectionEquality().equals(other.expensesToComplete, expensesToComplete)&&const DeepCollectionEquality().equals(other.recentlyRejected, recentlyRejected)&&(identical(other.closureBlockers, closureBlockers) || other.closureBlockers == closureBlockers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cashBox,const DeepCollectionEquality().hash(pendingTransfers),const DeepCollectionEquality().hash(expensesToComplete),const DeepCollectionEquality().hash(recentlyRejected),closureBlockers);

@override
String toString() {
  return 'CashBoxDetailResponse(cashBox: $cashBox, pendingTransfers: $pendingTransfers, expensesToComplete: $expensesToComplete, recentlyRejected: $recentlyRejected, closureBlockers: $closureBlockers)';
}


}

/// @nodoc
abstract mixin class $CashBoxDetailResponseCopyWith<$Res>  {
  factory $CashBoxDetailResponseCopyWith(CashBoxDetailResponse value, $Res Function(CashBoxDetailResponse) _then) = _$CashBoxDetailResponseCopyWithImpl;
@useResult
$Res call({
 CashBoxResponse cashBox, List<CashTransferResponse> pendingTransfers, List<CashExpenseResponse> expensesToComplete, List<CashExpenseResponse> recentlyRejected, CashClosureBlockers? closureBlockers
});



}
/// @nodoc
class _$CashBoxDetailResponseCopyWithImpl<$Res>
    implements $CashBoxDetailResponseCopyWith<$Res> {
  _$CashBoxDetailResponseCopyWithImpl(this._self, this._then);

  final CashBoxDetailResponse _self;
  final $Res Function(CashBoxDetailResponse) _then;

/// Create a copy of CashBoxDetailResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cashBox = null,Object? pendingTransfers = null,Object? expensesToComplete = null,Object? recentlyRejected = null,Object? closureBlockers = freezed,}) {
  return _then(_self.copyWith(
cashBox: null == cashBox ? _self.cashBox : cashBox // ignore: cast_nullable_to_non_nullable
as CashBoxResponse,pendingTransfers: null == pendingTransfers ? _self.pendingTransfers : pendingTransfers // ignore: cast_nullable_to_non_nullable
as List<CashTransferResponse>,expensesToComplete: null == expensesToComplete ? _self.expensesToComplete : expensesToComplete // ignore: cast_nullable_to_non_nullable
as List<CashExpenseResponse>,recentlyRejected: null == recentlyRejected ? _self.recentlyRejected : recentlyRejected // ignore: cast_nullable_to_non_nullable
as List<CashExpenseResponse>,closureBlockers: freezed == closureBlockers ? _self.closureBlockers : closureBlockers // ignore: cast_nullable_to_non_nullable
as CashClosureBlockers?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashBoxDetailResponse implements CashBoxDetailResponse {
  const _CashBoxDetailResponse({required this.cashBox, required final  List<CashTransferResponse> pendingTransfers, required final  List<CashExpenseResponse> expensesToComplete, required final  List<CashExpenseResponse> recentlyRejected, required this.closureBlockers}): _pendingTransfers = pendingTransfers,_expensesToComplete = expensesToComplete,_recentlyRejected = recentlyRejected;
  factory _CashBoxDetailResponse.fromJson(Map<String, dynamic> json) => _$CashBoxDetailResponseFromJson(json);

@override final  CashBoxResponse cashBox;
 final  List<CashTransferResponse> _pendingTransfers;
@override List<CashTransferResponse> get pendingTransfers {
  if (_pendingTransfers is EqualUnmodifiableListView) return _pendingTransfers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pendingTransfers);
}

 final  List<CashExpenseResponse> _expensesToComplete;
@override List<CashExpenseResponse> get expensesToComplete {
  if (_expensesToComplete is EqualUnmodifiableListView) return _expensesToComplete;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expensesToComplete);
}

 final  List<CashExpenseResponse> _recentlyRejected;
@override List<CashExpenseResponse> get recentlyRejected {
  if (_recentlyRejected is EqualUnmodifiableListView) return _recentlyRejected;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentlyRejected);
}

@override final  CashClosureBlockers? closureBlockers;

/// Create a copy of CashBoxDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashBoxDetailResponseCopyWith<_CashBoxDetailResponse> get copyWith => __$CashBoxDetailResponseCopyWithImpl<_CashBoxDetailResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashBoxDetailResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashBoxDetailResponse&&(identical(other.cashBox, cashBox) || other.cashBox == cashBox)&&const DeepCollectionEquality().equals(other._pendingTransfers, _pendingTransfers)&&const DeepCollectionEquality().equals(other._expensesToComplete, _expensesToComplete)&&const DeepCollectionEquality().equals(other._recentlyRejected, _recentlyRejected)&&(identical(other.closureBlockers, closureBlockers) || other.closureBlockers == closureBlockers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cashBox,const DeepCollectionEquality().hash(_pendingTransfers),const DeepCollectionEquality().hash(_expensesToComplete),const DeepCollectionEquality().hash(_recentlyRejected),closureBlockers);

@override
String toString() {
  return 'CashBoxDetailResponse(cashBox: $cashBox, pendingTransfers: $pendingTransfers, expensesToComplete: $expensesToComplete, recentlyRejected: $recentlyRejected, closureBlockers: $closureBlockers)';
}


}

/// @nodoc
abstract mixin class _$CashBoxDetailResponseCopyWith<$Res> implements $CashBoxDetailResponseCopyWith<$Res> {
  factory _$CashBoxDetailResponseCopyWith(_CashBoxDetailResponse value, $Res Function(_CashBoxDetailResponse) _then) = __$CashBoxDetailResponseCopyWithImpl;
@override @useResult
$Res call({
 CashBoxResponse cashBox, List<CashTransferResponse> pendingTransfers, List<CashExpenseResponse> expensesToComplete, List<CashExpenseResponse> recentlyRejected, CashClosureBlockers? closureBlockers
});



}
/// @nodoc
class __$CashBoxDetailResponseCopyWithImpl<$Res>
    implements _$CashBoxDetailResponseCopyWith<$Res> {
  __$CashBoxDetailResponseCopyWithImpl(this._self, this._then);

  final _CashBoxDetailResponse _self;
  final $Res Function(_CashBoxDetailResponse) _then;

/// Create a copy of CashBoxDetailResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cashBox = null,Object? pendingTransfers = null,Object? expensesToComplete = null,Object? recentlyRejected = null,Object? closureBlockers = freezed,}) {
  return _then(_CashBoxDetailResponse(
cashBox: null == cashBox ? _self.cashBox : cashBox // ignore: cast_nullable_to_non_nullable
as CashBoxResponse,pendingTransfers: null == pendingTransfers ? _self._pendingTransfers : pendingTransfers // ignore: cast_nullable_to_non_nullable
as List<CashTransferResponse>,expensesToComplete: null == expensesToComplete ? _self._expensesToComplete : expensesToComplete // ignore: cast_nullable_to_non_nullable
as List<CashExpenseResponse>,recentlyRejected: null == recentlyRejected ? _self._recentlyRejected : recentlyRejected // ignore: cast_nullable_to_non_nullable
as List<CashExpenseResponse>,closureBlockers: freezed == closureBlockers ? _self.closureBlockers : closureBlockers // ignore: cast_nullable_to_non_nullable
as CashClosureBlockers?,
  ));
}


}

// dart format on
