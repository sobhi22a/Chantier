// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_sync_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RequestSyncData _$RequestSyncDataFromJson(Map<String, dynamic> json) =>
    _RequestSyncData(
      groupStatuses: (json['groupStatuses'] as List<dynamic>?)
          ?.map((e) => GroupStatuses.fromJson(e as Map<String, dynamic>))
          .toList(),
      deliveries: (json['deliveries'] as List<dynamic>?)
          ?.map((e) => Deliveries.fromJson(e as Map<String, dynamic>))
          .toList(),
      lines: (json['lines'] as List<dynamic>?)
          ?.map((e) => Lines.fromJson(e as Map<String, dynamic>))
          .toList(),
      id: json['id'] as String?,
      siteId: json['siteId'] as String?,
      siteCode: json['siteCode'] as String?,
      clientId: json['clientId'] as String?,
      clientCreatedAt: json['clientCreatedAt'] == null
          ? null
          : DateTime.parse(json['clientCreatedAt'] as String),
      number: json['number'] as String?,
      groupId: json['groupId'] as String?,
      lineNumber: (json['lineNumber'] as num?)?.toInt(),
      lineCount: (json['lineCount'] as num?)?.toInt(),
      groupNote: json['groupNote'] as String?,
      groupClientId: json['groupClientId'] as String?,
      history: (json['history'] as List<dynamic>?)
          ?.map((e) => History2.fromJson(e as Map<String, dynamic>))
          .toList(),
      product: json['product'] == null
          ? null
          : Product3.fromJson(json['product'] as Map<String, dynamic>),
      quantity: json['quantity'] == null
          ? null
          : Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
      zoneId: json['zoneId'] as String?,
      neededBy: json['neededBy'] == null
          ? null
          : DateTime.parse(json['neededBy'] as String),
      priority: json['priority'] == null
          ? null
          : RequestSyncDataPriority.fromJson(json['priority'] as String),
      note: json['note'] as String?,
      status: json['status'] == null
          ? null
          : RequestSyncDataStatus.fromJson(json['status'] as String),
      subStatus: json['subStatus'] == null
          ? null
          : SubStatus.fromJson(json['subStatus'] as Map<String, dynamic>),
      statusReason: json['statusReason'] == null
          ? null
          : StatusReason.fromJson(json['statusReason'] as Map<String, dynamic>),
      receivedQuantity: json['receivedQuantity'] == null
          ? null
          : Quantity.fromJson(json['receivedQuantity'] as Map<String, dynamic>),
      remainingQuantity: json['remainingQuantity'] == null
          ? null
          : Quantity.fromJson(
              json['remainingQuantity'] as Map<String, dynamic>,
            ),
      updatedByName: json['updatedByName'] as String?,
      isSettled: json['isSettled'] as bool?,
      overdueDays: (json['overdueDays'] as num?)?.toInt(),
      possibleDuplicateOf: json['possibleDuplicateOf'] == null
          ? null
          : PossibleDuplicateOf2.fromJson(
              json['possibleDuplicateOf'] as Map<String, dynamic>,
            ),
      order: json['order'] == null
          ? null
          : Order.fromJson(json['order'] as Map<String, dynamic>),
      hasDeliveryWithoutOrder: json['hasDeliveryWithoutOrder'] as bool?,
      requestedById: json['requestedById'] as String?,
      requestedByName: json['requestedByName'] as String?,
      archivedAt: json['archivedAt'] == null
          ? null
          : DateTime.parse(json['archivedAt'] as String),
      archivedByName: json['archivedByName'] as String?,
      version: json['version'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      createdByName: json['createdByName'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      variance: json['variance'] == null
          ? null
          : Variance.fromJson(json['variance'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$RequestSyncDataToJson(_RequestSyncData instance) =>
    <String, dynamic>{
      'groupStatuses': instance.groupStatuses,
      'deliveries': instance.deliveries,
      'lines': instance.lines,
      'id': instance.id,
      'siteId': instance.siteId,
      'siteCode': instance.siteCode,
      'clientId': instance.clientId,
      'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
      'number': instance.number,
      'groupId': instance.groupId,
      'lineNumber': instance.lineNumber,
      'lineCount': instance.lineCount,
      'groupNote': instance.groupNote,
      'groupClientId': instance.groupClientId,
      'history': instance.history,
      'product': instance.product,
      'quantity': instance.quantity,
      'zoneId': instance.zoneId,
      'neededBy': instance.neededBy?.toIso8601String(),
      'priority': instance.priority,
      'note': instance.note,
      'status': instance.status,
      'subStatus': instance.subStatus,
      'statusReason': instance.statusReason,
      'receivedQuantity': instance.receivedQuantity,
      'remainingQuantity': instance.remainingQuantity,
      'updatedByName': instance.updatedByName,
      'isSettled': instance.isSettled,
      'overdueDays': instance.overdueDays,
      'possibleDuplicateOf': instance.possibleDuplicateOf,
      'order': instance.order,
      'hasDeliveryWithoutOrder': instance.hasDeliveryWithoutOrder,
      'requestedById': instance.requestedById,
      'requestedByName': instance.requestedByName,
      'archivedAt': instance.archivedAt?.toIso8601String(),
      'archivedByName': instance.archivedByName,
      'version': instance.version,
      'createdAt': instance.createdAt?.toIso8601String(),
      'createdByName': instance.createdByName,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'variance': instance.variance,
    };
