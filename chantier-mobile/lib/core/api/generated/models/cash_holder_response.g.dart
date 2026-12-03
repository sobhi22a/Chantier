// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_holder_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashHolderResponse _$CashHolderResponseFromJson(Map<String, dynamic> json) =>
    _CashHolderResponse(
      holderUserId: json['holderUserId'] as String,
      holderName: json['holderName'] as String,
      openBoxCount: (json['openBoxCount'] as num).toInt(),
      receivedAmount: (json['receivedAmount'] as num).toDouble(),
      returnedAmount: (json['returnedAmount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num).toDouble(),
      balance: (json['balance'] as num).toDouble(),
      available: (json['available'] as num).toDouble(),
      toControlCount: (json['toControlCount'] as num).toInt(),
      toControlAmount: (json['toControlAmount'] as num).toDouble(),
      rejectedAmount: (json['rejectedAmount'] as num).toDouble(),
      marks: (json['marks'] as List<dynamic>)
          .map((e) => CashBoxMark.fromJson(e as String))
          .toList(),
      boxes: (json['boxes'] as List<dynamic>)
          .map((e) => CashBoxResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$CashHolderResponseToJson(_CashHolderResponse instance) =>
    <String, dynamic>{
      'holderUserId': instance.holderUserId,
      'holderName': instance.holderName,
      'openBoxCount': instance.openBoxCount,
      'receivedAmount': instance.receivedAmount,
      'returnedAmount': instance.returnedAmount,
      'spentAmount': instance.spentAmount,
      'balance': instance.balance,
      'available': instance.available,
      'toControlCount': instance.toControlCount,
      'toControlAmount': instance.toControlAmount,
      'rejectedAmount': instance.rejectedAmount,
      'marks': instance.marks,
      'boxes': instance.boxes,
    };
