// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_advances_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashAdvancesResponse {

 String get month; double get total; double get rejectedTotal; List<CashAdvancePerson> get items;
/// Create a copy of CashAdvancesResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashAdvancesResponseCopyWith<CashAdvancesResponse> get copyWith => _$CashAdvancesResponseCopyWithImpl<CashAdvancesResponse>(this as CashAdvancesResponse, _$identity);

  /// Serializes this CashAdvancesResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashAdvancesResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,total,rejectedTotal,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'CashAdvancesResponse(month: $month, total: $total, rejectedTotal: $rejectedTotal, items: $items)';
}


}

/// @nodoc
abstract mixin class $CashAdvancesResponseCopyWith<$Res>  {
  factory $CashAdvancesResponseCopyWith(CashAdvancesResponse value, $Res Function(CashAdvancesResponse) _then) = _$CashAdvancesResponseCopyWithImpl;
@useResult
$Res call({
 String month, double total, double rejectedTotal, List<CashAdvancePerson> items
});



}
/// @nodoc
class _$CashAdvancesResponseCopyWithImpl<$Res>
    implements $CashAdvancesResponseCopyWith<$Res> {
  _$CashAdvancesResponseCopyWithImpl(this._self, this._then);

  final CashAdvancesResponse _self;
  final $Res Function(CashAdvancesResponse) _then;

/// Create a copy of CashAdvancesResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? total = null,Object? rejectedTotal = null,Object? items = null,}) {
  return _then(_self.copyWith(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CashAdvancePerson>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashAdvancesResponse implements CashAdvancesResponse {
  const _CashAdvancesResponse({required this.month, required this.total, required this.rejectedTotal, required final  List<CashAdvancePerson> items}): _items = items;
  factory _CashAdvancesResponse.fromJson(Map<String, dynamic> json) => _$CashAdvancesResponseFromJson(json);

@override final  String month;
@override final  double total;
@override final  double rejectedTotal;
 final  List<CashAdvancePerson> _items;
@override List<CashAdvancePerson> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of CashAdvancesResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashAdvancesResponseCopyWith<_CashAdvancesResponse> get copyWith => __$CashAdvancesResponseCopyWithImpl<_CashAdvancesResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashAdvancesResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashAdvancesResponse&&(identical(other.month, month) || other.month == month)&&(identical(other.total, total) || other.total == total)&&(identical(other.rejectedTotal, rejectedTotal) || other.rejectedTotal == rejectedTotal)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,month,total,rejectedTotal,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'CashAdvancesResponse(month: $month, total: $total, rejectedTotal: $rejectedTotal, items: $items)';
}


}

/// @nodoc
abstract mixin class _$CashAdvancesResponseCopyWith<$Res> implements $CashAdvancesResponseCopyWith<$Res> {
  factory _$CashAdvancesResponseCopyWith(_CashAdvancesResponse value, $Res Function(_CashAdvancesResponse) _then) = __$CashAdvancesResponseCopyWithImpl;
@override @useResult
$Res call({
 String month, double total, double rejectedTotal, List<CashAdvancePerson> items
});



}
/// @nodoc
class __$CashAdvancesResponseCopyWithImpl<$Res>
    implements _$CashAdvancesResponseCopyWith<$Res> {
  __$CashAdvancesResponseCopyWithImpl(this._self, this._then);

  final _CashAdvancesResponse _self;
  final $Res Function(_CashAdvancesResponse) _then;

/// Create a copy of CashAdvancesResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? total = null,Object? rejectedTotal = null,Object? items = null,}) {
  return _then(_CashAdvancesResponse(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,rejectedTotal: null == rejectedTotal ? _self.rejectedTotal : rejectedTotal // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CashAdvancePerson>,
  ));
}


}

// dart format on
