// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_expense_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashExpenseResponse _$CashExpenseResponseFromJson(Map<String, dynamic> json) =>
    _CashExpenseResponse(
      id: json['id'] as String,
      clientId: json['clientId'] as String?,
      clientCreatedAt: json['clientCreatedAt'] == null
          ? null
          : DateTime.parse(json['clientCreatedAt'] as String),
      cashBoxId: json['cashBoxId'] as String,
      siteId: json['siteId'] as String,
      siteCode: json['siteCode'] as String,
      holderUserId: json['holderUserId'] as String,
      holderName: json['holderName'] as String,
      number: json['number'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      categoryId: json['categoryId'] as String,
      categoryNameFr: json['categoryNameFr'] as String,
      categoryNameAr: json['categoryNameAr'] as String?,
      tierId: json['tierId'] as String?,
      beneficiaryName: json['beneficiaryName'] as String?,
      note: json['note'] as String?,
      noProofReasonCode: json['noProofReasonCode'] as String?,
      status: CashExpenseStatus.fromJson(json['status'] as String),
      review: json['review'] == null
          ? null
          : CashReviewResponse.fromJson(json['review'] as Map<String, dynamic>),
      holderReply: json['holderReply'] as String?,
      cancellation: json['cancellation'] == null
          ? null
          : CashCancellationResponse.fromJson(
              json['cancellation'] as Map<String, dynamic>,
            ),
      movedTo: json['movedTo'] == null
          ? null
          : CashMovedRef.fromJson(json['movedTo'] as Map<String, dynamic>),
      movedFrom: json['movedFrom'] == null
          ? null
          : CashMovedRef.fromJson(json['movedFrom'] as Map<String, dynamic>),
      photoCount: (json['photoCount'] as num).toInt(),
      pendingPhotoCount: (json['pendingPhotoCount'] as num).toInt(),
      marks: (json['marks'] as List<dynamic>)
          .map((e) => CashExpenseMark.fromJson(e as String))
          .toList(),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      updatedByName: json['updatedByName'] as String?,
    );

Map<String, dynamic> _$CashExpenseResponseToJson(
  _CashExpenseResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'cashBoxId': instance.cashBoxId,
  'siteId': instance.siteId,
  'siteCode': instance.siteCode,
  'holderUserId': instance.holderUserId,
  'holderName': instance.holderName,
  'number': instance.number,
  'amount': instance.amount,
  'date': instance.date.toIso8601String(),
  'categoryId': instance.categoryId,
  'categoryNameFr': instance.categoryNameFr,
  'categoryNameAr': instance.categoryNameAr,
  'tierId': instance.tierId,
  'beneficiaryName': instance.beneficiaryName,
  'note': instance.note,
  'noProofReasonCode': instance.noProofReasonCode,
  'status': instance.status,
  'review': instance.review,
  'holderReply': instance.holderReply,
  'cancellation': instance.cancellation,
  'movedTo': instance.movedTo,
  'movedFrom': instance.movedFrom,
  'photoCount': instance.photoCount,
  'pendingPhotoCount': instance.pendingPhotoCount,
  'marks': instance.marks,
  'version': instance.version,
  'createdAt': instance.createdAt.toIso8601String(),
  'createdByName': instance.createdByName,
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'updatedByName': instance.updatedByName,
};
