// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_expense_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashExpenseResponse {

 String get id; String? get clientId; DateTime? get clientCreatedAt; String get cashBoxId; String get siteId; String get siteCode; String get holderUserId; String get holderName;/// Numero `DEC-nnn` du chantier, donne par le serveur ; jamais reutilise.
 String get number; double get amount; DateTime get date; String get categoryId; String get categoryNameFr; String? get categoryNameAr; String? get tierId;/// Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi.
 String? get beneficiaryName; String? get note; String? get noProofReasonCode; CashExpenseStatus get status; CashReviewResponse? get review; String? get holderReply; CashCancellationResponse? get cancellation;/// Depense recreee sur une autre caisse par « Mettre sur une autre caisse » (cette depense est alors annulee).
 CashMovedRef? get movedTo;/// Depense d'origine, quand celle-ci a ete creee par « Mettre sur une autre caisse ».
 CashMovedRef? get movedFrom;/// Photos dont le fichier est recu.
 int get photoCount;/// Photos annoncees dont le fichier n'est pas encore arrive.
 int get pendingPhotoCount; List<CashExpenseMark> get marks; String get version; DateTime get createdAt; String? get createdByName; DateTime? get updatedAt; String? get updatedByName;
/// Create a copy of CashExpenseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashExpenseResponseCopyWith<CashExpenseResponse> get copyWith => _$CashExpenseResponseCopyWithImpl<CashExpenseResponse>(this as CashExpenseResponse, _$identity);

  /// Serializes this CashExpenseResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashExpenseResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryNameFr, categoryNameFr) || other.categoryNameFr == categoryNameFr)&&(identical(other.categoryNameAr, categoryNameAr) || other.categoryNameAr == categoryNameAr)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.note, note) || other.note == note)&&(identical(other.noProofReasonCode, noProofReasonCode) || other.noProofReasonCode == noProofReasonCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.review, review) || other.review == review)&&(identical(other.holderReply, holderReply) || other.holderReply == holderReply)&&(identical(other.cancellation, cancellation) || other.cancellation == cancellation)&&(identical(other.movedTo, movedTo) || other.movedTo == movedTo)&&(identical(other.movedFrom, movedFrom) || other.movedFrom == movedFrom)&&(identical(other.photoCount, photoCount) || other.photoCount == photoCount)&&(identical(other.pendingPhotoCount, pendingPhotoCount) || other.pendingPhotoCount == pendingPhotoCount)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,clientCreatedAt,cashBoxId,siteId,siteCode,holderUserId,holderName,number,amount,date,categoryId,categoryNameFr,categoryNameAr,tierId,beneficiaryName,note,noProofReasonCode,status,review,holderReply,cancellation,movedTo,movedFrom,photoCount,pendingPhotoCount,const DeepCollectionEquality().hash(marks),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'CashExpenseResponse(id: $id, clientId: $clientId, clientCreatedAt: $clientCreatedAt, cashBoxId: $cashBoxId, siteId: $siteId, siteCode: $siteCode, holderUserId: $holderUserId, holderName: $holderName, number: $number, amount: $amount, date: $date, categoryId: $categoryId, categoryNameFr: $categoryNameFr, categoryNameAr: $categoryNameAr, tierId: $tierId, beneficiaryName: $beneficiaryName, note: $note, noProofReasonCode: $noProofReasonCode, status: $status, review: $review, holderReply: $holderReply, cancellation: $cancellation, movedTo: $movedTo, movedFrom: $movedFrom, photoCount: $photoCount, pendingPhotoCount: $pendingPhotoCount, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class $CashExpenseResponseCopyWith<$Res>  {
  factory $CashExpenseResponseCopyWith(CashExpenseResponse value, $Res Function(CashExpenseResponse) _then) = _$CashExpenseResponseCopyWithImpl;
@useResult
$Res call({
 String id, String? clientId, DateTime? clientCreatedAt, String cashBoxId, String siteId, String siteCode, String holderUserId, String holderName, String number, double amount, DateTime date, String categoryId, String categoryNameFr, String? categoryNameAr, String? tierId, String? beneficiaryName, String? note, String? noProofReasonCode, CashExpenseStatus status, CashReviewResponse? review, String? holderReply, CashCancellationResponse? cancellation, CashMovedRef? movedTo, CashMovedRef? movedFrom, int photoCount, int pendingPhotoCount, List<CashExpenseMark> marks, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class _$CashExpenseResponseCopyWithImpl<$Res>
    implements $CashExpenseResponseCopyWith<$Res> {
  _$CashExpenseResponseCopyWithImpl(this._self, this._then);

  final CashExpenseResponse _self;
  final $Res Function(CashExpenseResponse) _then;

/// Create a copy of CashExpenseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? cashBoxId = null,Object? siteId = null,Object? siteCode = null,Object? holderUserId = null,Object? holderName = null,Object? number = null,Object? amount = null,Object? date = null,Object? categoryId = null,Object? categoryNameFr = null,Object? categoryNameAr = freezed,Object? tierId = freezed,Object? beneficiaryName = freezed,Object? note = freezed,Object? noProofReasonCode = freezed,Object? status = null,Object? review = freezed,Object? holderReply = freezed,Object? cancellation = freezed,Object? movedTo = freezed,Object? movedFrom = freezed,Object? photoCount = null,Object? pendingPhotoCount = null,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryNameFr: null == categoryNameFr ? _self.categoryNameFr : categoryNameFr // ignore: cast_nullable_to_non_nullable
as String,categoryNameAr: freezed == categoryNameAr ? _self.categoryNameAr : categoryNameAr // ignore: cast_nullable_to_non_nullable
as String?,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,noProofReasonCode: freezed == noProofReasonCode ? _self.noProofReasonCode : noProofReasonCode // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashExpenseStatus,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CashReviewResponse?,holderReply: freezed == holderReply ? _self.holderReply : holderReply // ignore: cast_nullable_to_non_nullable
as String?,cancellation: freezed == cancellation ? _self.cancellation : cancellation // ignore: cast_nullable_to_non_nullable
as CashCancellationResponse?,movedTo: freezed == movedTo ? _self.movedTo : movedTo // ignore: cast_nullable_to_non_nullable
as CashMovedRef?,movedFrom: freezed == movedFrom ? _self.movedFrom : movedFrom // ignore: cast_nullable_to_non_nullable
as CashMovedRef?,photoCount: null == photoCount ? _self.photoCount : photoCount // ignore: cast_nullable_to_non_nullable
as int,pendingPhotoCount: null == pendingPhotoCount ? _self.pendingPhotoCount : pendingPhotoCount // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashExpenseMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashExpenseResponse implements CashExpenseResponse {
  const _CashExpenseResponse({required this.id, required this.clientId, required this.clientCreatedAt, required this.cashBoxId, required this.siteId, required this.siteCode, required this.holderUserId, required this.holderName, required this.number, required this.amount, required this.date, required this.categoryId, required this.categoryNameFr, required this.categoryNameAr, required this.tierId, required this.beneficiaryName, required this.note, required this.noProofReasonCode, required this.status, required this.review, required this.holderReply, required this.cancellation, required this.movedTo, required this.movedFrom, required this.photoCount, required this.pendingPhotoCount, required final  List<CashExpenseMark> marks, required this.version, required this.createdAt, required this.createdByName, required this.updatedAt, required this.updatedByName}): _marks = marks;
  factory _CashExpenseResponse.fromJson(Map<String, dynamic> json) => _$CashExpenseResponseFromJson(json);

@override final  String id;
@override final  String? clientId;
@override final  DateTime? clientCreatedAt;
@override final  String cashBoxId;
@override final  String siteId;
@override final  String siteCode;
@override final  String holderUserId;
@override final  String holderName;
/// Numero `DEC-nnn` du chantier, donne par le serveur ; jamais reutilise.
@override final  String number;
@override final  double amount;
@override final  DateTime date;
@override final  String categoryId;
@override final  String categoryNameFr;
@override final  String? categoryNameAr;
@override final  String? tierId;
/// Nom de la personne payee (rempli par le serveur, 150 caracteres au plus) ou beneficiaire saisi.
@override final  String? beneficiaryName;
@override final  String? note;
@override final  String? noProofReasonCode;
@override final  CashExpenseStatus status;
@override final  CashReviewResponse? review;
@override final  String? holderReply;
@override final  CashCancellationResponse? cancellation;
/// Depense recreee sur une autre caisse par « Mettre sur une autre caisse » (cette depense est alors annulee).
@override final  CashMovedRef? movedTo;
/// Depense d'origine, quand celle-ci a ete creee par « Mettre sur une autre caisse ».
@override final  CashMovedRef? movedFrom;
/// Photos dont le fichier est recu.
@override final  int photoCount;
/// Photos annoncees dont le fichier n'est pas encore arrive.
@override final  int pendingPhotoCount;
 final  List<CashExpenseMark> _marks;
@override List<CashExpenseMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;
@override final  DateTime? updatedAt;
@override final  String? updatedByName;

/// Create a copy of CashExpenseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashExpenseResponseCopyWith<_CashExpenseResponse> get copyWith => __$CashExpenseResponseCopyWithImpl<_CashExpenseResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashExpenseResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashExpenseResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.categoryNameFr, categoryNameFr) || other.categoryNameFr == categoryNameFr)&&(identical(other.categoryNameAr, categoryNameAr) || other.categoryNameAr == categoryNameAr)&&(identical(other.tierId, tierId) || other.tierId == tierId)&&(identical(other.beneficiaryName, beneficiaryName) || other.beneficiaryName == beneficiaryName)&&(identical(other.note, note) || other.note == note)&&(identical(other.noProofReasonCode, noProofReasonCode) || other.noProofReasonCode == noProofReasonCode)&&(identical(other.status, status) || other.status == status)&&(identical(other.review, review) || other.review == review)&&(identical(other.holderReply, holderReply) || other.holderReply == holderReply)&&(identical(other.cancellation, cancellation) || other.cancellation == cancellation)&&(identical(other.movedTo, movedTo) || other.movedTo == movedTo)&&(identical(other.movedFrom, movedFrom) || other.movedFrom == movedFrom)&&(identical(other.photoCount, photoCount) || other.photoCount == photoCount)&&(identical(other.pendingPhotoCount, pendingPhotoCount) || other.pendingPhotoCount == pendingPhotoCount)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,clientCreatedAt,cashBoxId,siteId,siteCode,holderUserId,holderName,number,amount,date,categoryId,categoryNameFr,categoryNameAr,tierId,beneficiaryName,note,noProofReasonCode,status,review,holderReply,cancellation,movedTo,movedFrom,photoCount,pendingPhotoCount,const DeepCollectionEquality().hash(_marks),version,createdAt,createdByName,updatedAt,updatedByName]);

@override
String toString() {
  return 'CashExpenseResponse(id: $id, clientId: $clientId, clientCreatedAt: $clientCreatedAt, cashBoxId: $cashBoxId, siteId: $siteId, siteCode: $siteCode, holderUserId: $holderUserId, holderName: $holderName, number: $number, amount: $amount, date: $date, categoryId: $categoryId, categoryNameFr: $categoryNameFr, categoryNameAr: $categoryNameAr, tierId: $tierId, beneficiaryName: $beneficiaryName, note: $note, noProofReasonCode: $noProofReasonCode, status: $status, review: $review, holderReply: $holderReply, cancellation: $cancellation, movedTo: $movedTo, movedFrom: $movedFrom, photoCount: $photoCount, pendingPhotoCount: $pendingPhotoCount, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName, updatedAt: $updatedAt, updatedByName: $updatedByName)';
}


}

/// @nodoc
abstract mixin class _$CashExpenseResponseCopyWith<$Res> implements $CashExpenseResponseCopyWith<$Res> {
  factory _$CashExpenseResponseCopyWith(_CashExpenseResponse value, $Res Function(_CashExpenseResponse) _then) = __$CashExpenseResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientId, DateTime? clientCreatedAt, String cashBoxId, String siteId, String siteCode, String holderUserId, String holderName, String number, double amount, DateTime date, String categoryId, String categoryNameFr, String? categoryNameAr, String? tierId, String? beneficiaryName, String? note, String? noProofReasonCode, CashExpenseStatus status, CashReviewResponse? review, String? holderReply, CashCancellationResponse? cancellation, CashMovedRef? movedTo, CashMovedRef? movedFrom, int photoCount, int pendingPhotoCount, List<CashExpenseMark> marks, String version, DateTime createdAt, String? createdByName, DateTime? updatedAt, String? updatedByName
});



}
/// @nodoc
class __$CashExpenseResponseCopyWithImpl<$Res>
    implements _$CashExpenseResponseCopyWith<$Res> {
  __$CashExpenseResponseCopyWithImpl(this._self, this._then);

  final _CashExpenseResponse _self;
  final $Res Function(_CashExpenseResponse) _then;

/// Create a copy of CashExpenseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? cashBoxId = null,Object? siteId = null,Object? siteCode = null,Object? holderUserId = null,Object? holderName = null,Object? number = null,Object? amount = null,Object? date = null,Object? categoryId = null,Object? categoryNameFr = null,Object? categoryNameAr = freezed,Object? tierId = freezed,Object? beneficiaryName = freezed,Object? note = freezed,Object? noProofReasonCode = freezed,Object? status = null,Object? review = freezed,Object? holderReply = freezed,Object? cancellation = freezed,Object? movedTo = freezed,Object? movedFrom = freezed,Object? photoCount = null,Object? pendingPhotoCount = null,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,Object? updatedAt = freezed,Object? updatedByName = freezed,}) {
  return _then(_CashExpenseResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,categoryNameFr: null == categoryNameFr ? _self.categoryNameFr : categoryNameFr // ignore: cast_nullable_to_non_nullable
as String,categoryNameAr: freezed == categoryNameAr ? _self.categoryNameAr : categoryNameAr // ignore: cast_nullable_to_non_nullable
as String?,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,beneficiaryName: freezed == beneficiaryName ? _self.beneficiaryName : beneficiaryName // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,noProofReasonCode: freezed == noProofReasonCode ? _self.noProofReasonCode : noProofReasonCode // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashExpenseStatus,review: freezed == review ? _self.review : review // ignore: cast_nullable_to_non_nullable
as CashReviewResponse?,holderReply: freezed == holderReply ? _self.holderReply : holderReply // ignore: cast_nullable_to_non_nullable
as String?,cancellation: freezed == cancellation ? _self.cancellation : cancellation // ignore: cast_nullable_to_non_nullable
as CashCancellationResponse?,movedTo: freezed == movedTo ? _self.movedTo : movedTo // ignore: cast_nullable_to_non_nullable
as CashMovedRef?,movedFrom: freezed == movedFrom ? _self.movedFrom : movedFrom // ignore: cast_nullable_to_non_nullable
as CashMovedRef?,photoCount: null == photoCount ? _self.photoCount : photoCount // ignore: cast_nullable_to_non_nullable
as int,pendingPhotoCount: null == pendingPhotoCount ? _self.pendingPhotoCount : pendingPhotoCount // ignore: cast_nullable_to_non_nullable
as int,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashExpenseMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
