// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tier_trade_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TierTradeResponse {

 String get tradeId; String get nameFr; String? get nameAr;
/// Create a copy of TierTradeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TierTradeResponseCopyWith<TierTradeResponse> get copyWith => _$TierTradeResponseCopyWithImpl<TierTradeResponse>(this as TierTradeResponse, _$identity);

  /// Serializes this TierTradeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TierTradeResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,nameFr,nameAr);

@override
String toString() {
  return 'TierTradeResponse(tradeId: $tradeId, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $TierTradeResponseCopyWith<$Res>  {
  factory $TierTradeResponseCopyWith(TierTradeResponse value, $Res Function(TierTradeResponse) _then) = _$TierTradeResponseCopyWithImpl;
@useResult
$Res call({
 String tradeId, String nameFr, String? nameAr
});



}
/// @nodoc
class _$TierTradeResponseCopyWithImpl<$Res>
    implements $TierTradeResponseCopyWith<$Res> {
  _$TierTradeResponseCopyWithImpl(this._self, this._then);

  final TierTradeResponse _self;
  final $Res Function(TierTradeResponse) _then;

/// Create a copy of TierTradeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tradeId = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _TierTradeResponse implements TierTradeResponse {
  const _TierTradeResponse({required this.tradeId, required this.nameFr, required this.nameAr});
  factory _TierTradeResponse.fromJson(Map<String, dynamic> json) => _$TierTradeResponseFromJson(json);

@override final  String tradeId;
@override final  String nameFr;
@override final  String? nameAr;

/// Create a copy of TierTradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TierTradeResponseCopyWith<_TierTradeResponse> get copyWith => __$TierTradeResponseCopyWithImpl<_TierTradeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TierTradeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TierTradeResponse&&(identical(other.tradeId, tradeId) || other.tradeId == tradeId)&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,tradeId,nameFr,nameAr);

@override
String toString() {
  return 'TierTradeResponse(tradeId: $tradeId, nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$TierTradeResponseCopyWith<$Res> implements $TierTradeResponseCopyWith<$Res> {
  factory _$TierTradeResponseCopyWith(_TierTradeResponse value, $Res Function(_TierTradeResponse) _then) = __$TierTradeResponseCopyWithImpl;
@override @useResult
$Res call({
 String tradeId, String nameFr, String? nameAr
});



}
/// @nodoc
class __$TierTradeResponseCopyWithImpl<$Res>
    implements _$TierTradeResponseCopyWith<$Res> {
  __$TierTradeResponseCopyWithImpl(this._self, this._then);

  final _TierTradeResponse _self;
  final $Res Function(_TierTradeResponse) _then;

/// Create a copy of TierTradeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tradeId = null,Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_TierTradeResponse(
tradeId: null == tradeId ? _self.tradeId : tradeId // ignore: cast_nullable_to_non_nullable
as String,nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
