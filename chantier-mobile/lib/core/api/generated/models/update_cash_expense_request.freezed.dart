// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_cash_expense_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateCashExpenseRequest {

/// Version de la dépense lue (elle change aussi à l'ajout d'une photo).
 String get version;/// Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé.
 double get amount; String get categoryId;/// Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 `DATE_INVALIDE` sinon.
 DateTime? get date;/// Personne payée du chantier de la caisse : obligatoire pour une catégorie `requiresPerson`, refusée sinon.
 String? get tierId;/// Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand `tierId` est donné.
 String? get beneficiaryName;/// Obligatoire pour une catégorie `requiresNote` et avec le motif « sans reçu » `Other`.
 String? get note;/// Motif « sans reçu » de la liste `noProof` ; obligatoire sans photo.
 String? get noProofReasonCode;/// `true` : une photo va suivre (422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` sans photo ni motif).
 bool? get withPhoto;
/// Create a copy of UpdateCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateCashExpenseRequestCopyWith<UpdateCashExpenseRequest> get copyWith => _$UpdateCashExpenseRequestCopyWithImpl<UpdateCashExpenseRequest>(this as UpdateCashExpenseRequest, _$identity);

  /// Serializes this UpdateCashExpenseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateCashExpenseRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.date, date) || other.date == date)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.note, note) || other.note == note)&&(identical(other.noProofReasonCode, noProofReasonCode) || other.noProofReasonCode == noProofReasonCode)&&(identical(other.withPhoto, withPhoto) || other.withPhoto == withPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,amount,categoryId,date,tierId,beneficiaryName,note,noProofReasonCode,withPhoto);

@override
String toString() {
  return 'UpdateCashExpenseRequest(version: $version, amount: $amount, categoryId: $categoryId, date: $date, tierId: $tierId, beneficiaryName: $beneficiaryName, note: $note, noProofReasonCode: $noProofReasonCode, withPhoto: $withPhoto)';
}


}

/// @nodoc
abstract mixin class $UpdateCashExpenseRequestCopyWith<$Res>  {
  factory $UpdateCashExpenseRequestCopyWith(UpdateCashExpenseRequest value, $Res Function(UpdateCashExpenseRequest) _then) = _$UpdateCashExpenseRequestCopyWithImpl;
@useResult
$Res call({
 String version, double amount, String categoryId, DateTime? date, String? tierId, String? beneficiaryName, String? note, String? noProofReasonCode, bool? withPhoto
});



}
/// @nodoc
class _$UpdateCashExpenseRequestCopyWithImpl<$Res>
    implements $UpdateCashExpenseRequestCopyWith<$Res> {
  _$UpdateCashExpenseRequestCopyWithImpl(this._self, this._then);

  final UpdateCashExpenseRequest _self;
  final $Res Function(UpdateCashExpenseRequest) _then;

/// Create a copy of UpdateCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? amount = null,Object? categoryId = null,Object? date = freezed,Object? tierId = freezed,Object? beneficiaryName = freezed,Object? note = freezed,Object? noProofReasonCode = freezed,Object? withPhoto = freezed,}) {
  return _then(_self.copyWith(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,noProofReasonCode: freezed == noProofReasonCode ? _self.noProofReasonCode : noProofReasonCode // ignore: cast_nullable_to_non_nullable
as String?,withPhoto: freezed == withPhoto ? _self.withPhoto : withPhoto // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _UpdateCashExpenseRequest implements UpdateCashExpenseRequest {
  const _UpdateCashExpenseRequest({required this.version, required this.amount, required this.categoryId, this.date, this.tierId, this.beneficiaryName, this.note, this.noProofReasonCode, this.withPhoto});
  factory _UpdateCashExpenseRequest.fromJson(Map<String, dynamic> json) => _$UpdateCashExpenseRequestFromJson(json);

/// Version de la dépense lue (elle change aussi à l'ajout d'une photo).
@override final  String version;
/// Montant en dinars, supérieur à 0, 2 décimales au plus. Un dépassement du solde n'est jamais refusé.
@override final  double amount;
@override final  String categoryId;
/// Obligatoire : date de la dépense, complète, jamais future (heure d'Algérie), sans limite dans le passé ; 400 `DATE_INVALIDE` sinon.
@override final  DateTime? date;
/// Personne payée du chantier de la caisse : obligatoire pour une catégorie `requiresPerson`, refusée sinon.
@override final  String? tierId;
/// Bénéficiaire en texte libre (100 caractères au plus) ; remplacé par le nom de la personne quand `tierId` est donné.
@override final  String? beneficiaryName;
/// Obligatoire pour une catégorie `requiresNote` et avec le motif « sans reçu » `Other`.
@override final  String? note;
/// Motif « sans reçu » de la liste `noProof` ; obligatoire sans photo.
@override final  String? noProofReasonCode;
/// `true` : une photo va suivre (422 `JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE` sans photo ni motif).
@override final  bool? withPhoto;

/// Create a copy of UpdateCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateCashExpenseRequestCopyWith<_UpdateCashExpenseRequest> get copyWith => __$UpdateCashExpenseRequestCopyWithImpl<_UpdateCashExpenseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateCashExpenseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateCashExpenseRequest&&(identical(other.version, version) || other.version == version)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.date, date) || other.date == date)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.note, note) || other.note == note)&&(identical(other.noProofReasonCode, noProofReasonCode) || other.noProofReasonCode == noProofReasonCode)&&(identical(other.withPhoto, withPhoto) || other.withPhoto == withPhoto));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,version,amount,categoryId,date,tierId,beneficiaryName,note,noProofReasonCode,withPhoto);

@override
String toString() {
  return 'UpdateCashExpenseRequest(version: $version, amount: $amount, categoryId: $categoryId, date: $date, tierId: $tierId, beneficiaryName: $beneficiaryName, note: $note, noProofReasonCode: $noProofReasonCode, withPhoto: $withPhoto)';
}


}

/// @nodoc
abstract mixin class _$UpdateCashExpenseRequestCopyWith<$Res> implements $UpdateCashExpenseRequestCopyWith<$Res> {
  factory _$UpdateCashExpenseRequestCopyWith(_UpdateCashExpenseRequest value, $Res Function(_UpdateCashExpenseRequest) _then) = __$UpdateCashExpenseRequestCopyWithImpl;
@override @useResult
$Res call({
 String version, double amount, String categoryId, DateTime? date, String? tierId, String? beneficiaryName, String? note, String? noProofReasonCode, bool? withPhoto
});



}
/// @nodoc
class __$UpdateCashExpenseRequestCopyWithImpl<$Res>
    implements _$UpdateCashExpenseRequestCopyWith<$Res> {
  __$UpdateCashExpenseRequestCopyWithImpl(this._self, this._then);

  final _UpdateCashExpenseRequest _self;
  final $Res Function(_UpdateCashExpenseRequest) _then;

/// Create a copy of UpdateCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? amount = null,Object? categoryId = null,Object? date = freezed,Object? tierId = freezed,Object? beneficiaryName = freezed,Object? note = freezed,Object? noProofReasonCode = freezed,Object? withPhoto = freezed,}) {
  return _then(_UpdateCashExpenseRequest(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,noProofReasonCode: freezed == noProofReasonCode ? _self.noProofReasonCode : noProofReasonCode // ignore: cast_nullable_to_non_nullable
as String?,withPhoto: freezed == withPhoto ? _self.withPhoto : withPhoto // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
