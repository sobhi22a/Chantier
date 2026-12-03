// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_transfer_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashTransferResponse {

 String get id; String? get clientId; DateTime? get clientCreatedAt; String get cashBoxId; String get siteId; String get siteCode; CashTransferKind get kind; String get number; double get amount; DateTime get date; PaymentMode get paymentMode; String? get reference; String? get note; CashTransferStatus get status; bool get observedByDirection; CashDisputeResponse? get dispute; DateTime? get confirmedAt; String? get confirmedByName; CashCancellationResponse? get cancellation; List<CashTransferMark> get marks; String get version; DateTime get createdAt; String? get createdByName;
/// Create a copy of CashTransferResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashTransferResponseCopyWith<CashTransferResponse> get copyWith => _$CashTransferResponseCopyWithImpl<CashTransferResponse>(this as CashTransferResponse, _$identity);

  /// Serializes this CashTransferResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashTransferResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.observedByDirection, observedByDirection) || other.observedByDirection == observedByDirection)&&(identical(other.dispute, dispute) || other.dispute == dispute)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.confirmedByName, confirmedByName) || other.confirmedByName == confirmedByName)&&(identical(other.cancellation, cancellation) || other.cancellation == cancellation)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,clientCreatedAt,cashBoxId,siteId,siteCode,kind,number,amount,date,paymentMode,reference,note,status,observedByDirection,dispute,confirmedAt,confirmedByName,cancellation,const DeepCollectionEquality().hash(marks),version,createdAt,createdByName]);

@override
String toString() {
  return 'CashTransferResponse(id: $id, clientId: $clientId, clientCreatedAt: $clientCreatedAt, cashBoxId: $cashBoxId, siteId: $siteId, siteCode: $siteCode, kind: $kind, number: $number, amount: $amount, date: $date, paymentMode: $paymentMode, reference: $reference, note: $note, status: $status, observedByDirection: $observedByDirection, dispute: $dispute, confirmedAt: $confirmedAt, confirmedByName: $confirmedByName, cancellation: $cancellation, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class $CashTransferResponseCopyWith<$Res>  {
  factory $CashTransferResponseCopyWith(CashTransferResponse value, $Res Function(CashTransferResponse) _then) = _$CashTransferResponseCopyWithImpl;
@useResult
$Res call({
 String id, String? clientId, DateTime? clientCreatedAt, String cashBoxId, String siteId, String siteCode, CashTransferKind kind, String number, double amount, DateTime date, PaymentMode paymentMode, String? reference, String? note, CashTransferStatus status, bool observedByDirection, CashDisputeResponse? dispute, DateTime? confirmedAt, String? confirmedByName, CashCancellationResponse? cancellation, List<CashTransferMark> marks, String version, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class _$CashTransferResponseCopyWithImpl<$Res>
    implements $CashTransferResponseCopyWith<$Res> {
  _$CashTransferResponseCopyWithImpl(this._self, this._then);

  final CashTransferResponse _self;
  final $Res Function(CashTransferResponse) _then;

/// Create a copy of CashTransferResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? cashBoxId = null,Object? siteId = null,Object? siteCode = null,Object? kind = null,Object? number = null,Object? amount = null,Object? date = null,Object? paymentMode = null,Object? reference = freezed,Object? note = freezed,Object? status = null,Object? observedByDirection = null,Object? dispute = freezed,Object? confirmedAt = freezed,Object? confirmedByName = freezed,Object? cancellation = freezed,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashTransferKind,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashTransferStatus,observedByDirection: null == observedByDirection ? _self.observedByDirection : observedByDirection // ignore: cast_nullable_to_non_nullable
as bool,dispute: freezed == dispute ? _self.dispute : dispute // ignore: cast_nullable_to_non_nullable
as CashDisputeResponse?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmedByName: freezed == confirmedByName ? _self.confirmedByName : confirmedByName // ignore: cast_nullable_to_non_nullable
as String?,cancellation: freezed == cancellation ? _self.cancellation : cancellation // ignore: cast_nullable_to_non_nullable
as CashCancellationResponse?,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashTransferMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashTransferResponse implements CashTransferResponse {
  const _CashTransferResponse({required this.id, required this.clientId, required this.clientCreatedAt, required this.cashBoxId, required this.siteId, required this.siteCode, required this.kind, required this.number, required this.amount, required this.date, required this.paymentMode, required this.reference, required this.note, required this.status, required this.observedByDirection, required this.dispute, required this.confirmedAt, required this.confirmedByName, required this.cancellation, required final  List<CashTransferMark> marks, required this.version, required this.createdAt, required this.createdByName}): _marks = marks;
  factory _CashTransferResponse.fromJson(Map<String, dynamic> json) => _$CashTransferResponseFromJson(json);

@override final  String id;
@override final  String? clientId;
@override final  DateTime? clientCreatedAt;
@override final  String cashBoxId;
@override final  String siteId;
@override final  String siteCode;
@override final  CashTransferKind kind;
@override final  String number;
@override final  double amount;
@override final  DateTime date;
@override final  PaymentMode paymentMode;
@override final  String? reference;
@override final  String? note;
@override final  CashTransferStatus status;
@override final  bool observedByDirection;
@override final  CashDisputeResponse? dispute;
@override final  DateTime? confirmedAt;
@override final  String? confirmedByName;
@override final  CashCancellationResponse? cancellation;
 final  List<CashTransferMark> _marks;
@override List<CashTransferMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;

/// Create a copy of CashTransferResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashTransferResponseCopyWith<_CashTransferResponse> get copyWith => __$CashTransferResponseCopyWithImpl<_CashTransferResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashTransferResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashTransferResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.cashBoxId, cashBoxId) || other.cashBoxId == cashBoxId)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.number, number) || other.number == number)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.observedByDirection, observedByDirection) || other.observedByDirection == observedByDirection)&&(identical(other.dispute, dispute) || other.dispute == dispute)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.confirmedByName, confirmedByName) || other.confirmedByName == confirmedByName)&&(identical(other.cancellation, cancellation) || other.cancellation == cancellation)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,clientCreatedAt,cashBoxId,siteId,siteCode,kind,number,amount,date,paymentMode,reference,note,status,observedByDirection,dispute,confirmedAt,confirmedByName,cancellation,const DeepCollectionEquality().hash(_marks),version,createdAt,createdByName]);

@override
String toString() {
  return 'CashTransferResponse(id: $id, clientId: $clientId, clientCreatedAt: $clientCreatedAt, cashBoxId: $cashBoxId, siteId: $siteId, siteCode: $siteCode, kind: $kind, number: $number, amount: $amount, date: $date, paymentMode: $paymentMode, reference: $reference, note: $note, status: $status, observedByDirection: $observedByDirection, dispute: $dispute, confirmedAt: $confirmedAt, confirmedByName: $confirmedByName, cancellation: $cancellation, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class _$CashTransferResponseCopyWith<$Res> implements $CashTransferResponseCopyWith<$Res> {
  factory _$CashTransferResponseCopyWith(_CashTransferResponse value, $Res Function(_CashTransferResponse) _then) = __$CashTransferResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientId, DateTime? clientCreatedAt, String cashBoxId, String siteId, String siteCode, CashTransferKind kind, String number, double amount, DateTime date, PaymentMode paymentMode, String? reference, String? note, CashTransferStatus status, bool observedByDirection, CashDisputeResponse? dispute, DateTime? confirmedAt, String? confirmedByName, CashCancellationResponse? cancellation, List<CashTransferMark> marks, String version, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class __$CashTransferResponseCopyWithImpl<$Res>
    implements _$CashTransferResponseCopyWith<$Res> {
  __$CashTransferResponseCopyWithImpl(this._self, this._then);

  final _CashTransferResponse _self;
  final $Res Function(_CashTransferResponse) _then;

/// Create a copy of CashTransferResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? clientCreatedAt = freezed,Object? cashBoxId = null,Object? siteId = null,Object? siteCode = null,Object? kind = null,Object? number = null,Object? amount = null,Object? date = null,Object? paymentMode = null,Object? reference = freezed,Object? note = freezed,Object? status = null,Object? observedByDirection = null,Object? dispute = freezed,Object? confirmedAt = freezed,Object? confirmedByName = freezed,Object? cancellation = freezed,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_CashTransferResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cashBoxId: null == cashBoxId ? _self.cashBoxId : cashBoxId // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CashTransferKind,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashTransferStatus,observedByDirection: null == observedByDirection ? _self.observedByDirection : observedByDirection // ignore: cast_nullable_to_non_nullable
as bool,dispute: freezed == dispute ? _self.dispute : dispute // ignore: cast_nullable_to_non_nullable
as CashDisputeResponse?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmedByName: freezed == confirmedByName ? _self.confirmedByName : confirmedByName // ignore: cast_nullable_to_non_nullable
as String?,cancellation: freezed == cancellation ? _self.cancellation : cancellation // ignore: cast_nullable_to_non_nullable
as CashCancellationResponse?,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashTransferMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
