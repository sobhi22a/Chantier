// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_box_detail_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashBoxDetailResponse _$CashBoxDetailResponseFromJson(
  Map<String, dynamic> json,
) => _CashBoxDetailResponse(
  cashBox: CashBoxResponse.fromJson(json['cashBox'] as Map<String, dynamic>),
  pendingTransfers: (json['pendingTransfers'] as List<dynamic>)
      .map((e) => CashTransferResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  expensesToComplete: (json['expensesToComplete'] as List<dynamic>)
      .map((e) => CashExpenseResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  recentlyRejected: (json['recentlyRejected'] as List<dynamic>)
      .map((e) => CashExpenseResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  closureBlockers: json['closureBlockers'] == null
      ? null
      : CashClosureBlockers.fromJson(
          json['closureBlockers'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CashBoxDetailResponseToJson(
  _CashBoxDetailResponse instance,
) => <String, dynamic>{
  'cashBox': instance.cashBox,
  'pendingTransfers': instance.pendingTransfers,
  'expensesToComplete': instance.expensesToComplete,
  'recentlyRejected': instance.recentlyRejected,
  'closureBlockers': instance.closureBlockers,
};
