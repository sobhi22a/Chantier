// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_reasons_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashReasonsResponse {

 List<String> get noProof; List<String> get expenseCancellation; List<String> get expenseRejection; List<String> get fundingDispute;
/// Create a copy of CashReasonsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashReasonsResponseCopyWith<CashReasonsResponse> get copyWith => _$CashReasonsResponseCopyWithImpl<CashReasonsResponse>(this as CashReasonsResponse, _$identity);

  /// Serializes this CashReasonsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashReasonsResponse&&const DeepCollectionEquality().equals(other.noProof, noProof)&&const DeepCollectionEquality().equals(other.expenseCancellation, expenseCancellation)&&const DeepCollectionEquality().equals(other.expenseRejection, expenseRejection)&&const DeepCollectionEquality().equals(other.fundingDispute, fundingDispute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(noProof),const DeepCollectionEquality().hash(expenseCancellation),const DeepCollectionEquality().hash(expenseRejection),const DeepCollectionEquality().hash(fundingDispute));

@override
String toString() {
  return 'CashReasonsResponse(noProof: $noProof, expenseCancellation: $expenseCancellation, expenseRejection: $expenseRejection, fundingDispute: $fundingDispute)';
}


}

/// @nodoc
abstract mixin class $CashReasonsResponseCopyWith<$Res>  {
  factory $CashReasonsResponseCopyWith(CashReasonsResponse value, $Res Function(CashReasonsResponse) _then) = _$CashReasonsResponseCopyWithImpl;
@useResult
$Res call({
 List<String> noProof, List<String> expenseCancellation, List<String> expenseRejection, List<String> fundingDispute
});



}
/// @nodoc
class _$CashReasonsResponseCopyWithImpl<$Res>
    implements $CashReasonsResponseCopyWith<$Res> {
  _$CashReasonsResponseCopyWithImpl(this._self, this._then);

  final CashReasonsResponse _self;
  final $Res Function(CashReasonsResponse) _then;

/// Create a copy of CashReasonsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? noProof = null,Object? expenseCancellation = null,Object? expenseRejection = null,Object? fundingDispute = null,}) {
  return _then(_self.copyWith(
noProof: null == noProof ? _self.noProof : noProof // ignore: cast_nullable_to_non_nullable
as List<String>,expenseCancellation: null == expenseCancellation ? _self.expenseCancellation : expenseCancellation // ignore: cast_nullable_to_non_nullable
as List<String>,expenseRejection: null == expenseRejection ? _self.expenseRejection : expenseRejection // ignore: cast_nullable_to_non_nullable
as List<String>,fundingDispute: null == fundingDispute ? _self.fundingDispute : fundingDispute // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashReasonsResponse implements CashReasonsResponse {
  const _CashReasonsResponse({required final  List<String> noProof, required final  List<String> expenseCancellation, required final  List<String> expenseRejection, required final  List<String> fundingDispute}): _noProof = noProof,_expenseCancellation = expenseCancellation,_expenseRejection = expenseRejection,_fundingDispute = fundingDispute;
  factory _CashReasonsResponse.fromJson(Map<String, dynamic> json) => _$CashReasonsResponseFromJson(json);

 final  List<String> _noProof;
@override List<String> get noProof {
  if (_noProof is EqualUnmodifiableListView) return _noProof;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_noProof);
}

 final  List<String> _expenseCancellation;
@override List<String> get expenseCancellation {
  if (_expenseCancellation is EqualUnmodifiableListView) return _expenseCancellation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expenseCancellation);
}

 final  List<String> _expenseRejection;
@override List<String> get expenseRejection {
  if (_expenseRejection is EqualUnmodifiableListView) return _expenseRejection;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expenseRejection);
}

 final  List<String> _fundingDispute;
@override List<String> get fundingDispute {
  if (_fundingDispute is EqualUnmodifiableListView) return _fundingDispute;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fundingDispute);
}


/// Create a copy of CashReasonsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashReasonsResponseCopyWith<_CashReasonsResponse> get copyWith => __$CashReasonsResponseCopyWithImpl<_CashReasonsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashReasonsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashReasonsResponse&&const DeepCollectionEquality().equals(other._noProof, _noProof)&&const DeepCollectionEquality().equals(other._expenseCancellation, _expenseCancellation)&&const DeepCollectionEquality().equals(other._expenseRejection, _expenseRejection)&&const DeepCollectionEquality().equals(other._fundingDispute, _fundingDispute));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_noProof),const DeepCollectionEquality().hash(_expenseCancellation),const DeepCollectionEquality().hash(_expenseRejection),const DeepCollectionEquality().hash(_fundingDispute));

@override
String toString() {
  return 'CashReasonsResponse(noProof: $noProof, expenseCancellation: $expenseCancellation, expenseRejection: $expenseRejection, fundingDispute: $fundingDispute)';
}


}

/// @nodoc
abstract mixin class _$CashReasonsResponseCopyWith<$Res> implements $CashReasonsResponseCopyWith<$Res> {
  factory _$CashReasonsResponseCopyWith(_CashReasonsResponse value, $Res Function(_CashReasonsResponse) _then) = __$CashReasonsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<String> noProof, List<String> expenseCancellation, List<String> expenseRejection, List<String> fundingDispute
});



}
/// @nodoc
class __$CashReasonsResponseCopyWithImpl<$Res>
    implements _$CashReasonsResponseCopyWith<$Res> {
  __$CashReasonsResponseCopyWithImpl(this._self, this._then);

  final _CashReasonsResponse _self;
  final $Res Function(_CashReasonsResponse) _then;

/// Create a copy of CashReasonsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? noProof = null,Object? expenseCancellation = null,Object? expenseRejection = null,Object? fundingDispute = null,}) {
  return _then(_CashReasonsResponse(
noProof: null == noProof ? _self._noProof : noProof // ignore: cast_nullable_to_non_nullable
as List<String>,expenseCancellation: null == expenseCancellation ? _self._expenseCancellation : expenseCancellation // ignore: cast_nullable_to_non_nullable
as List<String>,expenseRejection: null == expenseRejection ? _self._expenseRejection : expenseRejection // ignore: cast_nullable_to_non_nullable
as List<String>,fundingDispute: null == fundingDispute ? _self._fundingDispute : fundingDispute // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
