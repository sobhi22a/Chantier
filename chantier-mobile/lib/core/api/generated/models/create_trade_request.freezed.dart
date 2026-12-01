// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_trade_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateTradeRequest {

/// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
 String get nameFr;/// Nom en arabe (facultatif).
 String? get nameAr;
/// Create a copy of CreateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTradeRequestCopyWith<CreateTradeRequest> get copyWith => _$CreateTradeRequestCopyWithImpl<CreateTradeRequest>(this as CreateTradeRequest, _$identity);

  /// Serializes this CreateTradeRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTradeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateTradeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class $CreateTradeRequestCopyWith<$Res>  {
  factory $CreateTradeRequestCopyWith(CreateTradeRequest value, $Res Function(CreateTradeRequest) _then) = _$CreateTradeRequestCopyWithImpl;
@useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class _$CreateTradeRequestCopyWithImpl<$Res>
    implements $CreateTradeRequestCopyWith<$Res> {
  _$CreateTradeRequestCopyWithImpl(this._self, this._then);

  final CreateTradeRequest _self;
  final $Res Function(CreateTradeRequest) _then;

/// Create a copy of CreateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_self.copyWith(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateTradeRequest implements CreateTradeRequest {
  const _CreateTradeRequest({required this.nameFr, this.nameAr});
  factory _CreateTradeRequest.fromJson(Map<String, dynamic> json) => _$CreateTradeRequestFromJson(json);

/// Nom en français (obligatoire, unique sans tenir compte de la casse, des accents ni des espaces superflus).
@override final  String nameFr;
/// Nom en arabe (facultatif).
@override final  String? nameAr;

/// Create a copy of CreateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTradeRequestCopyWith<_CreateTradeRequest> get copyWith => __$CreateTradeRequestCopyWithImpl<_CreateTradeRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTradeRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTradeRequest&&(identical(other.nameFr, nameFr) || other.nameFr == nameFr)&&(identical(other.nameAr, nameAr) || other.nameAr == nameAr));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,nameFr,nameAr);

@override
String toString() {
  return 'CreateTradeRequest(nameFr: $nameFr, nameAr: $nameAr)';
}


}

/// @nodoc
abstract mixin class _$CreateTradeRequestCopyWith<$Res> implements $CreateTradeRequestCopyWith<$Res> {
  factory _$CreateTradeRequestCopyWith(_CreateTradeRequest value, $Res Function(_CreateTradeRequest) _then) = __$CreateTradeRequestCopyWithImpl;
@override @useResult
$Res call({
 String nameFr, String? nameAr
});



}
/// @nodoc
class __$CreateTradeRequestCopyWithImpl<$Res>
    implements _$CreateTradeRequestCopyWith<$Res> {
  __$CreateTradeRequestCopyWithImpl(this._self, this._then);

  final _CreateTradeRequest _self;
  final $Res Function(_CreateTradeRequest) _then;

/// Create a copy of CreateTradeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nameFr = null,Object? nameAr = freezed,}) {
  return _then(_CreateTradeRequest(
nameFr: null == nameFr ? _self.nameFr : nameFr // ignore: cast_nullable_to_non_nullable
as String,nameAr: freezed == nameAr ? _self.nameAr : nameAr // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
