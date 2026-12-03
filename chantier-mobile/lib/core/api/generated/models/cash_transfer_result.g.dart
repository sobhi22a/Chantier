// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_transfer_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashTransferResult _$CashTransferResultFromJson(Map<String, dynamic> json) =>
    _CashTransferResult(
      transfer: CashTransferResponse.fromJson(
        json['transfer'] as Map<String, dynamic>,
      ),
      cashBox: CashBoxResponse.fromJson(
        json['cashBox'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$CashTransferResultToJson(_CashTransferResult instance) =>
    <String, dynamic>{
      'transfer': instance.transfer,
      'cashBox': instance.cashBox,
    };
