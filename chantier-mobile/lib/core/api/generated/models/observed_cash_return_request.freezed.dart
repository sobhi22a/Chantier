// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'observed_cash_return_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ObservedCashReturnRequest {

/// Pourquoi la direction constate cette restitution (le champ `note` n'est pas utilisé).
 String get reasonNote;/// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
 String get clientId;/// Montant en dinars, supérieur à 0, 2 décimales au plus.
 double get amount;/// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
 PaymentMode? get paymentMode;/// Obligatoire : date de remise complète, jamais future (heure d'Algérie).
 DateTime? get date;/// « Saisi le » de l'appareil : information seulement.
 DateTime? get clientCreatedAt;/// Référence (n° de chèque...), 50 caractères au plus.
 String? get reference; String? get note;
/// Create a copy of ObservedCashReturnRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ObservedCashReturnRequestCopyWith<ObservedCashReturnRequest> get copyWith => _$ObservedCashReturnRequestCopyWithImpl<ObservedCashReturnRequest>(this as ObservedCashReturnRequest, _$identity);

  /// Serializes this ObservedCashReturnRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ObservedCashReturnRequest&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.date, date) || other.date == date)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote,clientId,amount,paymentMode,date,clientCreatedAt,reference,note);

@override
String toString() {
  return 'ObservedCashReturnRequest(reasonNote: $reasonNote, clientId: $clientId, amount: $amount, paymentMode: $paymentMode, date: $date, clientCreatedAt: $clientCreatedAt, reference: $reference, note: $note)';
}


}

/// @nodoc
abstract mixin class $ObservedCashReturnRequestCopyWith<$Res>  {
  factory $ObservedCashReturnRequestCopyWith(ObservedCashReturnRequest value, $Res Function(ObservedCashReturnRequest) _then) = _$ObservedCashReturnRequestCopyWithImpl;
@useResult
$Res call({
 String reasonNote, String clientId, double amount, PaymentMode? paymentMode, DateTime? date, DateTime? clientCreatedAt, String? reference, String? note
});



}
/// @nodoc
class _$ObservedCashReturnRequestCopyWithImpl<$Res>
    implements $ObservedCashReturnRequestCopyWith<$Res> {
  _$ObservedCashReturnRequestCopyWithImpl(this._self, this._then);

  final ObservedCashReturnRequest _self;
  final $Res Function(ObservedCashReturnRequest) _then;

/// Create a copy of ObservedCashReturnRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reasonNote = null,Object? clientId = null,Object? amount = null,Object? paymentMode = freezed,Object? date = freezed,Object? clientCreatedAt = freezed,Object? reference = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
reasonNote: null == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _ObservedCashReturnRequest implements ObservedCashReturnRequest {
  const _ObservedCashReturnRequest({required this.reasonNote, required this.clientId, required this.amount, required this.paymentMode, this.date, this.clientCreatedAt, this.reference, this.note});
  factory _ObservedCashReturnRequest.fromJson(Map<String, dynamic> json) => _$ObservedCashReturnRequestFromJson(json);

/// Pourquoi la direction constate cette restitution (le champ `note` n'est pas utilisé).
@override final  String reasonNote;
/// Identifiant généré par le client : un renvoi donne 200 et la même ressource, sans nouveau numéro.
@override final  String clientId;
/// Montant en dinars, supérieur à 0, 2 décimales au plus.
@override final  double amount;
/// `Cash` (espèces), `Cheque` ou `BankTransfer` (virement ou CCP).
@override final  PaymentMode? paymentMode;
/// Obligatoire : date de remise complète, jamais future (heure d'Algérie).
@override final  DateTime? date;
/// « Saisi le » de l'appareil : information seulement.
@override final  DateTime? clientCreatedAt;
/// Référence (n° de chèque...), 50 caractères au plus.
@override final  String? reference;
@override final  String? note;

/// Create a copy of ObservedCashReturnRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ObservedCashReturnRequestCopyWith<_ObservedCashReturnRequest> get copyWith => __$ObservedCashReturnRequestCopyWithImpl<_ObservedCashReturnRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ObservedCashReturnRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ObservedCashReturnRequest&&(identical(other.reasonNote, reasonNote) || other.reasonNote == reasonNote)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.date, date) || other.date == date)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,reasonNote,clientId,amount,paymentMode,date,clientCreatedAt,reference,note);

@override
String toString() {
  return 'ObservedCashReturnRequest(reasonNote: $reasonNote, clientId: $clientId, amount: $amount, paymentMode: $paymentMode, date: $date, clientCreatedAt: $clientCreatedAt, reference: $reference, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ObservedCashReturnRequestCopyWith<$Res> implements $ObservedCashReturnRequestCopyWith<$Res> {
  factory _$ObservedCashReturnRequestCopyWith(_ObservedCashReturnRequest value, $Res Function(_ObservedCashReturnRequest) _then) = __$ObservedCashReturnRequestCopyWithImpl;
@override @useResult
$Res call({
 String reasonNote, String clientId, double amount, PaymentMode? paymentMode, DateTime? date, DateTime? clientCreatedAt, String? reference, String? note
});



}
/// @nodoc
class __$ObservedCashReturnRequestCopyWithImpl<$Res>
    implements _$ObservedCashReturnRequestCopyWith<$Res> {
  __$ObservedCashReturnRequestCopyWithImpl(this._self, this._then);

  final _ObservedCashReturnRequest _self;
  final $Res Function(_ObservedCashReturnRequest) _then;

/// Create a copy of ObservedCashReturnRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reasonNote = null,Object? clientId = null,Object? amount = null,Object? paymentMode = freezed,Object? date = freezed,Object? clientCreatedAt = freezed,Object? reference = freezed,Object? note = freezed,}) {
  return _then(_ObservedCashReturnRequest(
reasonNote: null == reasonNote ? _self.reasonNote : reasonNote // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: freezed == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
