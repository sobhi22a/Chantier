// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll_tasks_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollTasksResponse {

 String get tierId; String get month;/// Version de la fiche du mois ; absente s'il n'y en a pas.
 String? get slipVersion;/// La fiche du mois est payée : ses tâches ne changent plus.
 bool get slipIsPaid; List<PayrollTaskResponse> get items;
/// Create a copy of PayrollTasksResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollTasksResponseCopyWith<PayrollTasksResponse> get copyWith => _$PayrollTasksResponseCopyWithImpl<PayrollTasksResponse>(this as PayrollTasksResponse, _$identity);

  /// Serializes this PayrollTasksResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollTasksResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.month, month) || other.month == month)&&(identical(other.slipVersion, slipVersion) || other.slipVersion == slipVersion)&&(identical(other.slipIsPaid, slipIsPaid) || other.slipIsPaid == slipIsPaid)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,month,slipVersion,slipIsPaid,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'PayrollTasksResponse(tierId: $tierId, month: $month, slipVersion: $slipVersion, slipIsPaid: $slipIsPaid, items: $items)';
}


}

/// @nodoc
abstract mixin class $PayrollTasksResponseCopyWith<$Res>  {
  factory $PayrollTasksResponseCopyWith(PayrollTasksResponse value, $Res Function(PayrollTasksResponse) _then) = _$PayrollTasksResponseCopyWithImpl;
@useResult
$Res call({
 String tierId, String month, String? slipVersion, bool slipIsPaid, List<PayrollTaskResponse> items
});



}
/// @nodoc
class _$PayrollTasksResponseCopyWithImpl<$Res>
    implements $PayrollTasksResponseCopyWith<$Res> {
  _$PayrollTasksResponseCopyWithImpl(this._self, this._then);

  final PayrollTasksResponse _self;
  final $Res Function(PayrollTasksResponse) _then;

/// Create a copy of PayrollTasksResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? month = null,Object? slipVersion = freezed,Object? slipIsPaid = null,Object? items = null,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,slipVersion: freezed == slipVersion ? _self.slipVersion : slipVersion // ignore: cast_nullable_to_non_nullable
as String?,slipIsPaid: null == slipIsPaid ? _self.slipIsPaid : slipIsPaid // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PayrollTaskResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _PayrollTasksResponse implements PayrollTasksResponse {
  const _PayrollTasksResponse({required this.tierId, required this.month, required this.slipVersion, required this.slipIsPaid, required final  List<PayrollTaskResponse> items}): _items = items;
  factory _PayrollTasksResponse.fromJson(Map<String, dynamic> json) => _$PayrollTasksResponseFromJson(json);

@override final  String tierId;
@override final  String month;
/// Version de la fiche du mois ; absente s'il n'y en a pas.
@override final  String? slipVersion;
/// La fiche du mois est payée : ses tâches ne changent plus.
@override final  bool slipIsPaid;
 final  List<PayrollTaskResponse> _items;
@override List<PayrollTaskResponse> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of PayrollTasksResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollTasksResponseCopyWith<_PayrollTasksResponse> get copyWith => __$PayrollTasksResponseCopyWithImpl<_PayrollTasksResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollTasksResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollTasksResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.month, month) || other.month == month)&&(identical(other.slipVersion, slipVersion) || other.slipVersion == slipVersion)&&(identical(other.slipIsPaid, slipIsPaid) || other.slipIsPaid == slipIsPaid)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,month,slipVersion,slipIsPaid,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'PayrollTasksResponse(tierId: $tierId, month: $month, slipVersion: $slipVersion, slipIsPaid: $slipIsPaid, items: $items)';
}


}

/// @nodoc
abstract mixin class _$PayrollTasksResponseCopyWith<$Res> implements $PayrollTasksResponseCopyWith<$Res> {
  factory _$PayrollTasksResponseCopyWith(_PayrollTasksResponse value, $Res Function(_PayrollTasksResponse) _then) = __$PayrollTasksResponseCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String month, String? slipVersion, bool slipIsPaid, List<PayrollTaskResponse> items
});



}
/// @nodoc
class __$PayrollTasksResponseCopyWithImpl<$Res>
    implements _$PayrollTasksResponseCopyWith<$Res> {
  __$PayrollTasksResponseCopyWithImpl(this._self, this._then);

  final _PayrollTasksResponse _self;
  final $Res Function(_PayrollTasksResponse) _then;

/// Create a copy of PayrollTasksResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? month = null,Object? slipVersion = freezed,Object? slipIsPaid = null,Object? items = null,}) {
  return _then(_PayrollTasksResponse(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,slipVersion: freezed == slipVersion ? _self.slipVersion : slipVersion // ignore: cast_nullable_to_non_nullable
as String?,slipIsPaid: null == slipIsPaid ? _self.slipIsPaid : slipIsPaid // ignore: cast_nullable_to_non_nullable
as bool,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PayrollTaskResponse>,
  ));
}


}

// dart format on
