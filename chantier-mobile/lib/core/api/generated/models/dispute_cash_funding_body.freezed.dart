// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dispute_cash_funding_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DisputeCashFundingBody {

/// Motif de la liste `fundingDispute` de `GET /settings/cash`.
 String get reasonCode;/// Obligatoire avec le motif `Other`.
 String? get reasonNote;/// Montant réellement reçu, obligatoire avec le motif `WrongAmount` (ignoré sinon).
 double? get receivedAmount;
/// Create a copy of DisputeCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DisputeCashFundingBodyCopyWith<DisputeCashFundingBody> get copyWith => _$DisputeCashFundingBodyCopyWithImpl<DisputeCashFundingBody>(this as DisputeCashFundingBody, _$identity);

  /// Serializes this DisputeCashFundingBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DisputeCashFundingBody&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,reasonNote,receivedAmount);

@override
String toString() {
  return 'DisputeCashFundingBody(reasonCode: $reasonCode, reasonNote: $reasonNote, receivedAmount: $receivedAmount)';
}


}

/// @nodoc
abstract mixin class $DisputeCashFundingBodyCopyWith<$Res>  {
  factory $DisputeCashFundingBodyCopyWith(DisputeCashFundingBody value, $Res Function(DisputeCashFundingBody) _then) = _$DisputeCashFundingBodyCopyWithImpl;
@useResult
$Res call({
 String reasonCode, String? reasonNote, double? receivedAmount
});



}
/// @nodoc
class _$DisputeCashFundingBodyCopyWithImpl<$Res>
    implements $DisputeCashFundingBodyCopyWith<$Res> {
  _$DisputeCashFundingBodyCopyWithImpl(this._self, this._then);

  final DisputeCashFundingBody _self;
  final $Res Function(DisputeCashFundingBody) _then;

/// Create a copy of DisputeCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonCode = null,Object? reasonNote = freezed,Object? receivedAmount = freezed,}) {
  return _then(_self.copyWith(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,receivedAmount: freezed == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _DisputeCashFundingBody implements DisputeCashFundingBody {
  const _DisputeCashFundingBody({required this.reasonCode, this.reasonNote, this.receivedAmount});
  factory _DisputeCashFundingBody.fromJson(Map<String, dynamic> json) => _$DisputeCashFundingBodyFromJson(json);

/// Motif de la liste `fundingDispute` de `GET /settings/cash`.
@override final  String reasonCode;
/// Obligatoire avec le motif `Other`.
@override final  String? reasonNote;
/// Montant réellement reçu, obligatoire avec le motif `WrongAmount` (ignoré sinon).
@override final  double? receivedAmount;

/// Create a copy of DisputeCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DisputeCashFundingBodyCopyWith<_DisputeCashFundingBody> get copyWith => __$DisputeCashFundingBodyCopyWithImpl<_DisputeCashFundingBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DisputeCashFundingBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DisputeCashFundingBody&&(identical(other.reasonCode, reasonCode) || other.reasonCode == reasonCode)&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonCode,reasonNote,receivedAmount);

@override
String toString() {
  return 'DisputeCashFundingBody(reasonCode: $reasonCode, reasonNote: $reasonNote, receivedAmount: $receivedAmount)';
}


}

/// @nodoc
abstract mixin class _$DisputeCashFundingBodyCopyWith<$Res> implements $DisputeCashFundingBodyCopyWith<$Res> {
  factory _$DisputeCashFundingBodyCopyWith(_DisputeCashFundingBody value, $Res Function(_DisputeCashFundingBody) _then) = __$DisputeCashFundingBodyCopyWithImpl;
@override @useResult
$Res call({
 String reasonCode, String? reasonNote, double? receivedAmount
});



}
/// @nodoc
class __$DisputeCashFundingBodyCopyWithImpl<$Res>
    implements _$DisputeCashFundingBodyCopyWith<$Res> {
  __$DisputeCashFundingBodyCopyWithImpl(this._self, this._then);

  final _DisputeCashFundingBody _self;
  final $Res Function(_DisputeCashFundingBody) _then;

/// Create a copy of DisputeCashFundingBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonCode = null,Object? reasonNote = freezed,Object? receivedAmount = freezed,}) {
  return _then(_DisputeCashFundingBody(
reasonCode: null == reasonCode ? _self.reasonCode : reasonCode // ignore: cast_nullable_to_non_nullable
as String,reasonNote: freezed == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String?,receivedAmount: freezed == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
