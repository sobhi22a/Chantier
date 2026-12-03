// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_photo_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CashPhotoResponse _$CashPhotoResponseFromJson(Map<String, dynamic> json) =>
    _CashPhotoResponse(
      id: json['id'] as String,
      clientId: json['clientId'] as String?,
      expenseId: json['expenseId'] as String,
      cashBoxId: json['cashBoxId'] as String,
      siteId: json['siteId'] as String,
      takenAt: DateTime.parse(json['takenAt'] as String),
      contentType: json['contentType'] as String,
      sizeBytes: (json['sizeBytes'] as num).toInt(),
      contentStatus: PhotoContentStatus.fromJson(
        json['contentStatus'] as String,
      ),
      version: json['version'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CashPhotoResponseToJson(_CashPhotoResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clientId': instance.clientId,
      'expenseId': instance.expenseId,
      'cashBoxId': instance.cashBoxId,
      'siteId': instance.siteId,
      'takenAt': instance.takenAt.toIso8601String(),
      'contentType': instance.contentType,
      'sizeBytes': instance.sizeBytes,
      'contentStatus': instance.contentStatus,
      'version': instance.version,
      'createdAt': instance.createdAt.toIso8601String(),
    };
