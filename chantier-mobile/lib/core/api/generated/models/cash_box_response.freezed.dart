// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cash_box_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CashBoxResponse {

 String get id; String? get clientId; String get number; String get siteId; String get siteCode; String get siteName; String? get siteNameAr; String get holderUserId; String get holderName; CashBoxStatus get status; DateTime get openedOn; DateTime? get closedAt; String? get closedByName; double? get lowBalanceThreshold; double get balance; double get available; double get pendingFundingAmount; double get pendingReturnAmount; double get receivedAmount; double get returnedAmount; double get spentAmount; int get toControlCount; double get toControlAmount; double get rejectedAmount; DateTime? get lastHolderOperationAt; List<CashBoxMark> get marks; String get version; DateTime get createdAt; String? get createdByName;
/// Create a copy of CashBoxResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashBoxResponseCopyWith<CashBoxResponse> get copyWith => _$CashBoxResponseCopyWithImpl<CashBoxResponse>(this as CashBoxResponse, _$identity);

  /// Serializes this CashBoxResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashBoxResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.number, number) || other.number == number)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.siteNameAr, siteNameAr) || other.siteNameAr == siteNameAr)&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.status, status) || other.status == status)&&(identical(other.openedOn, openedOn) || other.openedOn == openedOn)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedByName, closedByName) || other.closedByName == closedByName)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.pendingFundingAmount, pendingFundingAmount) || other.pendingFundingAmount == pendingFundingAmount)&&(identical(other.pendingReturnAmount, pendingReturnAmount) || other.pendingReturnAmount == pendingReturnAmount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount)&&(identical(other.lastHolderOperationAt, lastHolderOperationAt) || other.lastHolderOperationAt == lastHolderOperationAt)&&const DeepCollectionEquality().equals(other.marks, marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,number,siteId,siteCode,siteName,siteNameAr,holderUserId,holderName,status,openedOn,closedAt,closedByName,lowBalanceThreshold,balance,available,pendingFundingAmount,pendingReturnAmount,receivedAmount,returnedAmount,spentAmount,toControlCount,toControlAmount,rejectedAmount,lastHolderOperationAt,const DeepCollectionEquality().hash(marks),version,createdAt,createdByName]);

@override
String toString() {
  return 'CashBoxResponse(id: $id, clientId: $clientId, number: $number, siteId: $siteId, siteCode: $siteCode, siteName: $siteName, siteNameAr: $siteNameAr, holderUserId: $holderUserId, holderName: $holderName, status: $status, openedOn: $openedOn, closedAt: $closedAt, closedByName: $closedByName, lowBalanceThreshold: $lowBalanceThreshold, balance: $balance, available: $available, pendingFundingAmount: $pendingFundingAmount, pendingReturnAmount: $pendingReturnAmount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount, lastHolderOperationAt: $lastHolderOperationAt, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class $CashBoxResponseCopyWith<$Res>  {
  factory $CashBoxResponseCopyWith(CashBoxResponse value, $Res Function(CashBoxResponse) _then) = _$CashBoxResponseCopyWithImpl;
@useResult
$Res call({
 String id, String? clientId, String number, String siteId, String siteCode, String siteName, String? siteNameAr, String holderUserId, String holderName, CashBoxStatus status, DateTime openedOn, DateTime? closedAt, String? closedByName, double? lowBalanceThreshold, double balance, double available, double pendingFundingAmount, double pendingReturnAmount, double receivedAmount, double returnedAmount, double spentAmount, int toControlCount, double toControlAmount, double rejectedAmount, DateTime? lastHolderOperationAt, List<CashBoxMark> marks, String version, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class _$CashBoxResponseCopyWithImpl<$Res>
    implements $CashBoxResponseCopyWith<$Res> {
  _$CashBoxResponseCopyWithImpl(this._self, this._then);

  final CashBoxResponse _self;
  final $Res Function(CashBoxResponse) _then;

/// Create a copy of CashBoxResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? number = null,Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? siteNameAr = freezed,Object? holderUserId = null,Object? holderName = null,Object? status = null,Object? openedOn = null,Object? closedAt = freezed,Object? closedByName = freezed,Object? lowBalanceThreshold = freezed,Object? balance = null,Object? available = null,Object? pendingFundingAmount = null,Object? pendingReturnAmount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,Object? lastHolderOperationAt = freezed,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,siteNameAr: freezed == siteNameAr ? _self.siteNameAr : siteNameAr // ignore: cast_nullable_to_non_nullable
as String?,holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashBoxStatus,openedOn: null == openedOn ? _self.openedOn : openedOn // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedByName: freezed == closedByName ? _self.closedByName : closedByName // ignore: cast_nullable_to_non_nullable
as String?,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,pendingFundingAmount: null == pendingFundingAmount ? _self.pendingFundingAmount : pendingFundingAmount // ignore: cast_nullable_to_non_nullable
as double,pendingReturnAmount: null == pendingReturnAmount ? _self.pendingReturnAmount : pendingReturnAmount // ignore: cast_nullable_to_non_nullable
as double,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,lastHolderOperationAt: freezed == lastHolderOperationAt ? _self.lastHolderOperationAt : lastHolderOperationAt // ignore: cast_nullable_to_non_nullable
as DateTime?,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashBoxMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CashBoxResponse implements CashBoxResponse {
  const _CashBoxResponse({required this.id, required this.clientId, required this.number, required this.siteId, required this.siteCode, required this.siteName, required this.siteNameAr, required this.holderUserId, required this.holderName, required this.status, required this.openedOn, required this.closedAt, required this.closedByName, required this.lowBalanceThreshold, required this.balance, required this.available, required this.pendingFundingAmount, required this.pendingReturnAmount, required this.receivedAmount, required this.returnedAmount, required this.spentAmount, required this.toControlCount, required this.toControlAmount, required this.rejectedAmount, required this.lastHolderOperationAt, required final  List<CashBoxMark> marks, required this.version, required this.createdAt, required this.createdByName}): _marks = marks;
  factory _CashBoxResponse.fromJson(Map<String, dynamic> json) => _$CashBoxResponseFromJson(json);

@override final  String id;
@override final  String? clientId;
@override final  String number;
@override final  String siteId;
@override final  String siteCode;
@override final  String siteName;
@override final  String? siteNameAr;
@override final  String holderUserId;
@override final  String holderName;
@override final  CashBoxStatus status;
@override final  DateTime openedOn;
@override final  DateTime? closedAt;
@override final  String? closedByName;
@override final  double? lowBalanceThreshold;
@override final  double balance;
@override final  double available;
@override final  double pendingFundingAmount;
@override final  double pendingReturnAmount;
@override final  double receivedAmount;
@override final  double returnedAmount;
@override final  double spentAmount;
@override final  int toControlCount;
@override final  double toControlAmount;
@override final  double rejectedAmount;
@override final  DateTime? lastHolderOperationAt;
 final  List<CashBoxMark> _marks;
@override List<CashBoxMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}

@override final  String version;
@override final  DateTime createdAt;
@override final  String? createdByName;

/// Create a copy of CashBoxResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashBoxResponseCopyWith<_CashBoxResponse> get copyWith => __$CashBoxResponseCopyWithImpl<_CashBoxResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CashBoxResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashBoxResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.number, number) || other.number == number)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.siteName, siteName) || other.siteName == siteName)&&(identical(other.siteNameAr, siteNameAr) || other.siteNameAr == siteNameAr)&&(identical(other.holderUserId, holderUserId) || other.holderUserId == holderUserId)&&(identical(other.holderName, holderName) || other.holderName == holderName)&&(identical(other.status, status) || other.status == status)&&(identical(other.openedOn, openedOn) || other.openedOn == openedOn)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedByName, closedByName) || other.closedByName == closedByName)&&(identical(other.lowBalanceThreshold, lowBalanceThreshold) || other.lowBalanceThreshold == lowBalanceThreshold)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.available, available) || other.available == available)&&(identical(other.pendingFundingAmount, pendingFundingAmount) || other.pendingFundingAmount == pendingFundingAmount)&&(identical(other.pendingReturnAmount, pendingReturnAmount) || other.pendingReturnAmount == pendingReturnAmount)&&(identical(other.receivedAmount, receivedAmount) || other.receivedAmount == receivedAmount)&&(identical(other.returnedAmount, returnedAmount) || other.returnedAmount == returnedAmount)&&(identical(other.spentAmount, spentAmount) || other.spentAmount == spentAmount)&&(identical(other.toControlCount, toControlCount) || other.toControlCount == toControlCount)&&(identical(other.toControlAmount, toControlAmount) || other.toControlAmount == toControlAmount)&&(identical(other.rejectedAmount, rejectedAmount) || other.rejectedAmount == rejectedAmount)&&(identical(other.lastHolderOperationAt, lastHolderOperationAt) || other.lastHolderOperationAt == lastHolderOperationAt)&&const DeepCollectionEquality().equals(other._marks, _marks)&&(identical(other.version, version) || other.version == version)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,clientId,number,siteId,siteCode,siteName,siteNameAr,holderUserId,holderName,status,openedOn,closedAt,closedByName,lowBalanceThreshold,balance,available,pendingFundingAmount,pendingReturnAmount,receivedAmount,returnedAmount,spentAmount,toControlCount,toControlAmount,rejectedAmount,lastHolderOperationAt,const DeepCollectionEquality().hash(_marks),version,createdAt,createdByName]);

@override
String toString() {
  return 'CashBoxResponse(id: $id, clientId: $clientId, number: $number, siteId: $siteId, siteCode: $siteCode, siteName: $siteName, siteNameAr: $siteNameAr, holderUserId: $holderUserId, holderName: $holderName, status: $status, openedOn: $openedOn, closedAt: $closedAt, closedByName: $closedByName, lowBalanceThreshold: $lowBalanceThreshold, balance: $balance, available: $available, pendingFundingAmount: $pendingFundingAmount, pendingReturnAmount: $pendingReturnAmount, receivedAmount: $receivedAmount, returnedAmount: $returnedAmount, spentAmount: $spentAmount, toControlCount: $toControlCount, toControlAmount: $toControlAmount, rejectedAmount: $rejectedAmount, lastHolderOperationAt: $lastHolderOperationAt, marks: $marks, version: $version, createdAt: $createdAt, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class _$CashBoxResponseCopyWith<$Res> implements $CashBoxResponseCopyWith<$Res> {
  factory _$CashBoxResponseCopyWith(_CashBoxResponse value, $Res Function(_CashBoxResponse) _then) = __$CashBoxResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String? clientId, String number, String siteId, String siteCode, String siteName, String? siteNameAr, String holderUserId, String holderName, CashBoxStatus status, DateTime openedOn, DateTime? closedAt, String? closedByName, double? lowBalanceThreshold, double balance, double available, double pendingFundingAmount, double pendingReturnAmount, double receivedAmount, double returnedAmount, double spentAmount, int toControlCount, double toControlAmount, double rejectedAmount, DateTime? lastHolderOperationAt, List<CashBoxMark> marks, String version, DateTime createdAt, String? createdByName
});



}
/// @nodoc
class __$CashBoxResponseCopyWithImpl<$Res>
    implements _$CashBoxResponseCopyWith<$Res> {
  __$CashBoxResponseCopyWithImpl(this._self, this._then);

  final _CashBoxResponse _self;
  final $Res Function(_CashBoxResponse) _then;

/// Create a copy of CashBoxResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? number = null,Object? siteId = null,Object? siteCode = null,Object? siteName = null,Object? siteNameAr = freezed,Object? holderUserId = null,Object? holderName = null,Object? status = null,Object? openedOn = null,Object? closedAt = freezed,Object? closedByName = freezed,Object? lowBalanceThreshold = freezed,Object? balance = null,Object? available = null,Object? pendingFundingAmount = null,Object? pendingReturnAmount = null,Object? receivedAmount = null,Object? returnedAmount = null,Object? spentAmount = null,Object? toControlCount = null,Object? toControlAmount = null,Object? rejectedAmount = null,Object? lastHolderOperationAt = freezed,Object? marks = null,Object? version = null,Object? createdAt = null,Object? createdByName = freezed,}) {
  return _then(_CashBoxResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,siteCode: null == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String,siteName: null == siteName ? _self.siteName : siteName // ignore: cast_nullable_to_non_nullable
as String,siteNameAr: freezed == siteNameAr ? _self.siteNameAr : siteNameAr // ignore: cast_nullable_to_non_nullable
as String?,holderUserId: null == holderUserId ? _self.holderUserId : holderUserId // ignore: cast_nullable_to_non_nullable
as String,holderName: null == holderName ? _self.holderName : holderName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as CashBoxStatus,openedOn: null == openedOn ? _self.openedOn : openedOn // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedByName: freezed == closedByName ? _self.closedByName : closedByName // ignore: cast_nullable_to_non_nullable
as String?,lowBalanceThreshold: freezed == lowBalanceThreshold ? _self.lowBalanceThreshold : lowBalanceThreshold // ignore: cast_nullable_to_non_nullable
as double?,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as double,pendingFundingAmount: null == pendingFundingAmount ? _self.pendingFundingAmount : pendingFundingAmount // ignore: cast_nullable_to_non_nullable
as double,pendingReturnAmount: null == pendingReturnAmount ? _self.pendingReturnAmount : pendingReturnAmount // ignore: cast_nullable_to_non_nullable
as double,receivedAmount: null == receivedAmount ? _self.receivedAmount : receivedAmount // ignore: cast_nullable_to_non_nullable
as double,returnedAmount: null == returnedAmount ? _self.returnedAmount : returnedAmount // ignore: cast_nullable_to_non_nullable
as double,spentAmount: null == spentAmount ? _self.spentAmount : spentAmount // ignore: cast_nullable_to_non_nullable
as double,toControlCount: null == toControlCount ? _self.toControlCount : toControlCount // ignore: cast_nullable_to_non_nullable
as int,toControlAmount: null == toControlAmount ? _self.toControlAmount : toControlAmount // ignore: cast_nullable_to_non_nullable
as double,rejectedAmount: null == rejectedAmount ? _self.rejectedAmount : rejectedAmount // ignore: cast_nullable_to_non_nullable
as double,lastHolderOperationAt: freezed == lastHolderOperationAt ? _self.lastHolderOperationAt : lastHolderOperationAt // ignore: cast_nullable_to_non_nullable
as DateTime?,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<CashBoxMark>,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
