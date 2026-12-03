// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_box_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashBoxResponse _$CashBoxResponseFromJson(Map<String, dynamic> json) =>
    _CashBoxResponse(
      id: json['id'] as String,
      clientId: json['clientId'] as String?,
      number: json['number'] as String,
      siteId: json['siteId'] as String,
      siteCode: json['siteCode'] as String,
      siteName: json['siteName'] as String,
      siteNameAr: json['siteNameAr'] as String?,
      holderUserId: json['holderUserId'] as String,
      holderName: json['holderName'] as String,
      status: CashBoxStatus.fromJson(json['status'] as String),
      openedOn: DateTime.parse(json['openedOn'] as String),
      closedAt: json['closedAt'] == null
          ? null
          : DateTime.parse(json['closedAt'] as String),
      closedByName: json['closedByName'] as String?,
      lowBalanceThreshold: (json['lowBalanceThreshold'] as num?)?.toDouble(),
      balance: (json['balance'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
      pendingFundingAmount: (json['pendingFundingAmount'] as num).toDouble(),
      pendingReturnAmount: (json['pendingReturnAmount'] as num).toDouble(),
      receivedAmount: (json['receivedAmount'] as num).toDouble(),
      returnedAmount: (json['returnedAmount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num).toDouble(),
      toControlCount: (json['toControlCount'] as num).toInt(),
      toControlAmount: (json['toControlAmount'] as num).toDouble(),
      rejectedAmount: (json['rejectedAmount'] as num).toDouble(),
      lastHolderOperationAt: json['lastHolderOperationAt'] == null
          ? null
          : DateTime.parse(json['lastHolderOperationAt'] as String),
      marks: (json['marks'] as List<dynamic>)
          .map((e) => CashBoxMark.fromJson(e as String))
          .toList(),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
    );

Map<String, dynamic> _$CashBoxResponseToJson(
  _CashBoxResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'number': instance.number,
  'siteId': instance.siteId,
  'siteCode': instance.siteCode,
  'siteName': instance.siteName,
  'siteNameAr': instance.siteNameAr,
  'holderUserId': instance.holderUserId,
  'holderName': instance.holderName,
  'status': instance.status,
  'openedOn': instance.openedOn.toIso8601String(),
  'closedAt': instance.closedAt?.toIso8601String(),
  'closedByName': instance.closedByName,
  'lowBalanceThreshold': instance.lowBalanceThreshold,
  'balance': instance.balance,
  'available': instance.available,
  'pendingFundingAmount': instance.pendingFundingAmount,
  'pendingReturnAmount': instance.pendingReturnAmount,
  'receivedAmount': instance.receivedAmount,
  'returnedAmount': instance.returnedAmount,
  'spentAmount': instance.spentAmount,
  'toControlCount': instance.toControlCount,
  'toControlAmount': instance.toControlAmount,
  'rejectedAmount': instance.rejectedAmount,
  'lastHolderOperationAt': instance.lastHolderOperationAt?.toIso8601String(),
  'marks': instance.marks,
  'version': instance.version,
  'createdAt': instance.createdAt.toIso8601String(),
  'createdByName': instance.createdByName,
};
