// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'site_tier_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SiteTierResponse {

 String get tierId; String get fullName; List<TierTradeResponse> get trades; bool get isActive; DateTime get assignedAt; String? get phone;
/// Create a copy of SiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SiteTierResponseCopyWith<SiteTierResponse> get copyWith => _$SiteTierResponseCopyWithImpl<SiteTierResponse>(this as SiteTierResponse, _$identity);

  /// Serializes this SiteTierResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SiteTierResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other.trades, trades)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,const DeepCollectionEquality().hash(trades),isActive,assignedAt,phone);

@override
String toString() {
  return 'SiteTierResponse(tierId: $tierId, fullName: $fullName, trades: $trades, isActive: $isActive, assignedAt: $assignedAt, phone: $phone)';
}


}

/// @nodoc
abstract mixin class $SiteTierResponseCopyWith<$Res>  {
  factory $SiteTierResponseCopyWith(SiteTierResponse value, $Res Function(SiteTierResponse) _then) = _$SiteTierResponseCopyWithImpl;
@useResult
$Res call({
 String tierId, String fullName, List<TierTradeResponse> trades, bool isActive, DateTime assignedAt, String? phone
});



}
/// @nodoc
class _$SiteTierResponseCopyWithImpl<$Res>
    implements $SiteTierResponseCopyWith<$Res> {
  _$SiteTierResponseCopyWithImpl(this._self, this._then);

  final SiteTierResponse _self;
  final $Res Function(SiteTierResponse) _then;

/// Create a copy of SiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tierId = null,Object? fullName = null,Object? trades = null,Object? isActive = null,Object? assignedAt = null,Object? phone = freezed,}) {
  return _then(_self.copyWith(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,trades: null == trades ? _self.trades : trades // ignore: cast_nullable_to_non_nullable
as List<TierTradeResponse>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,assignedAt: null == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _SiteTierResponse implements SiteTierResponse {
  const _SiteTierResponse({required this.tierId, required this.fullName, required final  List<TierTradeResponse> trades, required this.isActive, required this.assignedAt, this.phone}): _trades = trades;
  factory _SiteTierResponse.fromJson(Map<String, dynamic> json) => _$SiteTierResponseFromJson(json);

@override final  String tierId;
@override final  String fullName;
 final  List<TierTradeResponse> _trades;
@override List<TierTradeResponse> get trades {
  if (_trades is EqualUnmodifiableListView) return _trades;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trades);
}

@override final  bool isActive;
@override final  DateTime assignedAt;
@override final  String? phone;

/// Create a copy of SiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SiteTierResponseCopyWith<_SiteTierResponse> get copyWith => __$SiteTierResponseCopyWithImpl<_SiteTierResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SiteTierResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SiteTierResponse&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&const DeepCollectionEquality().equals(other._trades, _trades)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tierId,fullName,const DeepCollectionEquality().hash(_trades),isActive,assignedAt,phone);

@override
String toString() {
  return 'SiteTierResponse(tierId: $tierId, fullName: $fullName, trades: $trades, isActive: $isActive, assignedAt: $assignedAt, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$SiteTierResponseCopyWith<$Res> implements $SiteTierResponseCopyWith<$Res> {
  factory _$SiteTierResponseCopyWith(_SiteTierResponse value, $Res Function(_SiteTierResponse) _then) = __$SiteTierResponseCopyWithImpl;
@override @useResult
$Res call({
 String tierId, String fullName, List<TierTradeResponse> trades, bool isActive, DateTime assignedAt, String? phone
});



}
/// @nodoc
class __$SiteTierResponseCopyWithImpl<$Res>
    implements _$SiteTierResponseCopyWith<$Res> {
  __$SiteTierResponseCopyWithImpl(this._self, this._then);

  final _SiteTierResponse _self;
  final $Res Function(_SiteTierResponse) _then;

/// Create a copy of SiteTierResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tierId = null,Object? fullName = null,Object? trades = null,Object? isActive = null,Object? assignedAt = null,Object? phone = freezed,}) {
  return _then(_SiteTierResponse(
tierId: null == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,trades: null == trades ? _self._trades : trades // ignore: cast_nullable_to_non_nullable
as List<TierTradeResponse>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,assignedAt: null == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
