// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_batch_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashBatchResponse {

 List<CashBatchItemResult> get results;
/// Create a copy of CashBatchResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashBatchResponseCopyWith<CashBatchResponse> get copyWith => _$CashBatchResponseCopyWithImpl<CashBatchResponse>(this as CashBatchResponse, _$identity);

  /// Serializes this CashBatchResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashBatchResponse&&const DeepCollectionEquality().equals(other.results, results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(results));

@override
String toString() {
  return 'CashBatchResponse(results: $results)';
}


}

/// @nodoc
abstract mixin class $CashBatchResponseCopyWith<$Res>  {
  factory $CashBatchResponseCopyWith(CashBatchResponse value, $Res Function(CashBatchResponse) _then) = _$CashBatchResponseCopyWithImpl;
@useResult
$Res call({
 List<CashBatchItemResult> results
});



}
/// @nodoc
class _$CashBatchResponseCopyWithImpl<$Res>
    implements $CashBatchResponseCopyWith<$Res> {
  _$CashBatchResponseCopyWithImpl(this._self, this._then);

  final CashBatchResponse _self;
  final $Res Function(CashBatchResponse) _then;

/// Create a copy of CashBatchResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? results = null,}) {
  return _then(_self.copyWith(
results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as List<CashBatchItemResult>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashBatchResponse implements CashBatchResponse {
  const _CashBatchResponse({required final  List<CashBatchItemResult> results}): _results = results;
  factory _CashBatchResponse.fromJson(Map<String, dynamic> json) => _$CashBatchResponseFromJson(json);

 final  List<CashBatchItemResult> _results;
@override List<CashBatchItemResult> get results {
  if (_results is EqualUnmodifiableListView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_results);
}


/// Create a copy of CashBatchResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashBatchResponseCopyWith<_CashBatchResponse> get copyWith => __$CashBatchResponseCopyWithImpl<_CashBatchResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashBatchResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashBatchResponse&&const DeepCollectionEquality().equals(other._results, _results));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_results));

@override
String toString() {
  return 'CashBatchResponse(results: $results)';
}


}

/// @nodoc
abstract mixin class _$CashBatchResponseCopyWith<$Res> implements $CashBatchResponseCopyWith<$Res> {
  factory _$CashBatchResponseCopyWith(_CashBatchResponse value, $Res Function(_CashBatchResponse) _then) = __$CashBatchResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashBatchItemResult> results
});



}
/// @nodoc
class __$CashBatchResponseCopyWithImpl<$Res>
    implements _$CashBatchResponseCopyWith<$Res> {
  __$CashBatchResponseCopyWithImpl(this._self, this._then);

  final _CashBatchResponse _self;
  final $Res Function(_CashBatchResponse) _then;

/// Create a copy of CashBatchResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? results = null,}) {
  return _then(_CashBatchResponse(
results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as List<CashBatchItemResult>,
  ));
}


}

// dart format on
