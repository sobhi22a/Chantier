// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_transfer_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashTransferResponse _$CashTransferResponseFromJson(
  Map<String, dynamic> json,
) => _CashTransferResponse(
  id: json['id'] as String,
  clientId: json['clientId'] as String?,
  clientCreatedAt: json['clientCreatedAt'] == null
      ? null
      : DateTime.parse(json['clientCreatedAt'] as String),
  cashBoxId: json['cashBoxId'] as String,
  siteId: json['siteId'] as String,
  siteCode: json['siteCode'] as String,
  kind: CashTransferKind.fromJson(json['kind'] as String),
  number: json['number'] as String,
  amount: (json['amount'] as num).toDouble(),
  date: DateTime.parse(json['date'] as String),
  paymentMode: PaymentMode.fromJson(json['paymentMode'] as String),
  reference: json['reference'] as String?,
  note: json['note'] as String?,
  status: CashTransferStatus.fromJson(json['status'] as String),
  observedByDirection: json['observedByDirection'] as bool,
  dispute: json['dispute'] == null
      ? null
      : CashDisputeResponse.fromJson(json['dispute'] as Map<String, dynamic>),
  confirmedAt: json['confirmedAt'] == null
      ? null
      : DateTime.parse(json['confirmedAt'] as String),
  confirmedByName: json['confirmedByName'] as String?,
  cancellation: json['cancellation'] == null
      ? null
      : CashCancellationResponse.fromJson(
          json['cancellation'] as Map<String, dynamic>,
        ),
  marks: (json['marks'] as List<dynamic>)
      .map((e) => CashTransferMark.fromJson(e as String))
      .toList(),
  version: json['version'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  createdByName: json['createdByName'] as String?,
);

Map<String, dynamic> _$CashTransferResponseToJson(
  _CashTransferResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'cashBoxId': instance.cashBoxId,
  'siteId': instance.siteId,
  'siteCode': instance.siteCode,
  'kind': instance.kind,
  'number': instance.number,
  'amount': instance.amount,
  'date': instance.date.toIso8601String(),
  'paymentMode': instance.paymentMode,
  'reference': instance.reference,
  'note': instance.note,
  'status': instance.status,
  'observedByDirection': instance.observedByDirection,
  'dispute': instance.dispute,
  'confirmedAt': instance.confirmedAt?.toIso8601String(),
  'confirmedByName': instance.confirmedByName,
  'cancellation': instance.cancellation,
  'marks': instance.marks,
  'version': instance.version,
  'createdAt': instance.createdAt.toIso8601String(),
  'createdByName': instance.createdByName,
};
