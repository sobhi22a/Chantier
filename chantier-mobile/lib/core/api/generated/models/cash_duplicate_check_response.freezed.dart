// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_duplicate_check_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashDuplicateCheckResponse {

 List<CashDuplicateItem> get duplicates; double? get advancesThisMonth;
/// Create a copy of CashDuplicateCheckResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashDuplicateCheckResponseCopyWith<CashDuplicateCheckResponse> get copyWith => _$CashDuplicateCheckResponseCopyWithImpl<CashDuplicateCheckResponse>(this as CashDuplicateCheckResponse, _$identity);

  /// Serializes this CashDuplicateCheckResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashDuplicateCheckResponse&&const DeepCollectionEquality().equals(other.duplicates, duplicates)&&(identical(other.advancesThisMonth, advancesThisMonth) || other.advancesThisMonth == advancesThisMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(duplicates),advancesThisMonth);

@override
String toString() {
  return 'CashDuplicateCheckResponse(duplicates: $duplicates, advancesThisMonth: $advancesThisMonth)';
}


}

/// @nodoc
abstract mixin class $CashDuplicateCheckResponseCopyWith<$Res>  {
  factory $CashDuplicateCheckResponseCopyWith(CashDuplicateCheckResponse value, $Res Function(CashDuplicateCheckResponse) _then) = _$CashDuplicateCheckResponseCopyWithImpl;
@useResult
$Res call({
 List<CashDuplicateItem> duplicates, double? advancesThisMonth
});



}
/// @nodoc
class _$CashDuplicateCheckResponseCopyWithImpl<$Res>
    implements $CashDuplicateCheckResponseCopyWith<$Res> {
  _$CashDuplicateCheckResponseCopyWithImpl(this._self, this._then);

  final CashDuplicateCheckResponse _self;
  final $Res Function(CashDuplicateCheckResponse) _then;

/// Create a copy of CashDuplicateCheckResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duplicates = null,Object? advancesThisMonth = freezed,}) {
  return _then(_self.copyWith(
duplicates: null == duplicates ? _self.duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as List<CashDuplicateItem>,advancesThisMonth: freezed == advancesThisMonth ? _self.advancesThisMonth : advancesThisMonth // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashDuplicateCheckResponse implements CashDuplicateCheckResponse {
  const _CashDuplicateCheckResponse({required final  List<CashDuplicateItem> duplicates, required this.advancesThisMonth}): _duplicates = duplicates;
  factory _CashDuplicateCheckResponse.fromJson(Map<String, dynamic> json) => _$CashDuplicateCheckResponseFromJson(json);

 final  List<CashDuplicateItem> _duplicates;
@override List<CashDuplicateItem> get duplicates {
  if (_duplicates is EqualUnmodifiableListView) return _duplicates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_duplicates);
}

@override final  double? advancesThisMonth;

/// Create a copy of CashDuplicateCheckResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashDuplicateCheckResponseCopyWith<_CashDuplicateCheckResponse> get copyWith => __$CashDuplicateCheckResponseCopyWithImpl<_CashDuplicateCheckResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashDuplicateCheckResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashDuplicateCheckResponse&&const DeepCollectionEquality().equals(other._duplicates, _duplicates)&&(identical(other.advancesThisMonth, advancesThisMonth) || other.advancesThisMonth == advancesThisMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_duplicates),advancesThisMonth);

@override
String toString() {
  return 'CashDuplicateCheckResponse(duplicates: $duplicates, advancesThisMonth: $advancesThisMonth)';
}


}

/// @nodoc
abstract mixin class _$CashDuplicateCheckResponseCopyWith<$Res> implements $CashDuplicateCheckResponseCopyWith<$Res> {
  factory _$CashDuplicateCheckResponseCopyWith(_CashDuplicateCheckResponse value, $Res Function(_CashDuplicateCheckResponse) _then) = __$CashDuplicateCheckResponseCopyWithImpl;
@override @useResult
$Res call({
 List<CashDuplicateItem> duplicates, double? advancesThisMonth
});



}
/// @nodoc
class __$CashDuplicateCheckResponseCopyWithImpl<$Res>
    implements _$CashDuplicateCheckResponseCopyWith<$Res> {
  __$CashDuplicateCheckResponseCopyWithImpl(this._self, this._then);

  final _CashDuplicateCheckResponse _self;
  final $Res Function(_CashDuplicateCheckResponse) _then;

/// Create a copy of CashDuplicateCheckResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duplicates = null,Object? advancesThisMonth = freezed,}) {
  return _then(_CashDuplicateCheckResponse(
duplicates: null == duplicates ? _self._duplicates : duplicates // ignore: cast_nullable_to_non_nullable
as List<CashDuplicateItem>,advancesThisMonth: freezed == advancesThisMonth ? _self.advancesThisMonth : advancesThisMonth // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
