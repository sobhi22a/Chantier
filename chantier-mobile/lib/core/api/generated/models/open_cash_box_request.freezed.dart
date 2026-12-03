// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'open_cash_box_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OpenCashBoxRequest {

/// Chef de chantier actif, affecté au chantier.
 String get holderUserId;/// Chantier non archivé, sans caisse ouverte pour ce chef. Il ne change jamais.
 String get siteId;/// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
 String get clientId;/// Montant en dinars, supérieur à 0, 2 décimales au plus.
 double get amount;/// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
 PaymentMode? get paymentMode;/// Date de remise complète, jamais future (heure d'Algérie) ; absente : aujourd'hui.
 DateTime? get date;/// Seuil « solde bas », facultatif (0 ou plus).
 double? get lowBalanceThreshold;/// « Saisi le » de l'appareil : information seulement.
 DateTime? get clientCreatedAt;/// Référence (n° de chèque...), 50 caractères au plus.
 String? get reference; String? get note;
/// Create a copy of OpenCashBoxRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenCashBoxRequestCopyWith<OpenCashBoxRequest> get copyWith => _$OpenCashBoxRequestCopyWithImpl<OpenCashBoxRequest>(this as OpenCashBoxRequest, _$identity);

  /// Serializes this OpenCashBoxRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenCashBoxRequest&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.date, date) || other.date == date)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,holderUserId,siteId,clientId,amount,paymentMode,date,lowBalanceThreshold,clientCreatedAt,reference,note);

@override
String toString() {
  return 'OpenCashBoxRequest(holderUserId: $holderUserId, siteId: $siteId, clientId: $clientId, amount: $amount, paymentMode: $paymentMode, date: $date, lowBalanceThreshold: $lowBalanceThreshold, clientCreatedAt: $clientCreatedAt, reference: $reference, note: $note)';
}


}

/// @nodoc
abstract mixin class $OpenCashBoxRequestCopyWith<$Res>  {
  factory $OpenCashBoxRequestCopyWith(OpenCashBoxRequest value, $Res Function(OpenCashBoxRequest) _then) = _$OpenCashBoxRequestCopyWithImpl;
@useResult
$Res call({
 String holderUserId, String siteId, String clientId, double amount, PaymentMode? paymentMode, DateTime? date, double? lowBalanceThreshold, DateTime? clientCreatedAt, String? reference, String? note
});



}
/// @nodoc
class _$OpenCashBoxRequestCopyWithImpl<$Res>
    implements $OpenCashBoxRequestCopyWith<$Res> {
  _$OpenCashBoxRequestCopyWithImpl(this._self, this._then);

  final OpenCashBoxRequest _self;
  final $Res Function(OpenCashBoxRequest) _then;

/// Create a copy of OpenCashBoxRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? holderUserId = null,Object? siteId = null,Object? clientId = null,Object? amount = null,Object? paymentMode = freezed,Object? date = freezed,Object? lowBalanceThreshold = freezed,Object? clientCreatedAt = freezed,Object? reference = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _OpenCashBoxRequest implements OpenCashBoxRequest {
  const _OpenCashBoxRequest({required this.holderUserId, required this.siteId, required this.clientId, required this.amount, required this.paymentMode, this.date, this.lowBalanceThreshold, this.clientCreatedAt, this.reference, this.note});
  factory _OpenCashBoxRequest.fromJson(Map<String, dynamic> json) => _$OpenCashBoxRequestFromJson(json);

/// Chef de chantier actif, affecté au chantier.
@override final  String holderUserId;
/// Chantier non archivé, sans caisse ouverte pour ce chef. Il ne change jamais.
@override final  String siteId;
/// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
@override final  String clientId;
/// Montant en dinars, supérieur à 0, 2 décimales au plus.
@override final  double amount;
/// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
@override final  PaymentMode? paymentMode;
/// Date de remise complète, jamais future (heure d'Algérie) ; absente : aujourd'hui.
@override final  DateTime? date;
/// Seuil « solde bas », facultatif (0 ou plus).
@override final  double? lowBalanceThreshold;
/// « Saisi le » de l'appareil : information seulement.
@override final  DateTime? clientCreatedAt;
/// Référence (n° de chèque...), 50 caractères au plus.
@override final  String? reference;
@override final  String? note;

/// Create a copy of OpenCashBoxRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenCashBoxRequestCopyWith<_OpenCashBoxRequest> get copyWith => __$OpenCashBoxRequestCopyWithImpl<_OpenCashBoxRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenCashBoxRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenCashBoxRequest&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.date, date) || other.date == date)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,holderUserId,siteId,clientId,amount,paymentMode,date,lowBalanceThreshold,clientCreatedAt,reference,note);

@override
String toString() {
  return 'OpenCashBoxRequest(holderUserId: $holderUserId, siteId: $siteId, clientId: $clientId, amount: $amount, paymentMode: $paymentMode, date: $date, lowBalanceThreshold: $lowBalanceThreshold, clientCreatedAt: $clientCreatedAt, reference: $reference, note: $note)';
}


}

/// @nodoc
abstract mixin class _$OpenCashBoxRequestCopyWith<$Res> implements $OpenCashBoxRequestCopyWith<$Res> {
  factory _$OpenCashBoxRequestCopyWith(_OpenCashBoxRequest value, $Res Function(_OpenCashBoxRequest) _then) = __$OpenCashBoxRequestCopyWithImpl;
@override @useResult
$Res call({
 String holderUserId, String siteId, String clientId, double amount, PaymentMode? paymentMode, DateTime? date, double? lowBalanceThreshold, DateTime? clientCreatedAt, String? reference, String? note
});



}
/// @nodoc
class __$OpenCashBoxRequestCopyWithImpl<$Res>
    implements _$OpenCashBoxRequestCopyWith<$Res> {
  __$OpenCashBoxRequestCopyWithImpl(this._self, this._then);

  final _OpenCashBoxRequest _self;
  final $Res Function(_OpenCashBoxRequest) _then;

/// Create a copy of OpenCashBoxRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? holderUserId = null,Object? siteId = null,Object? clientId = null,Object? amount = null,Object? paymentMode = freezed,Object? date = freezed,Object? lowBalanceThreshold = freezed,Object? clientCreatedAt = freezed,Object? reference = freezed,Object? note = freezed,}) {
  return _then(_OpenCashBoxRequest(
holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
