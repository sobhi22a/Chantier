// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_request_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MaterialRequestResponse _$MaterialRequestResponseFromJson(
  Map<String, dynamic> json,
) => _MaterialRequestResponse(
  product: ProductRefResponse.fromJson(json['product'] as Map<String, dynamic>),
  siteId: json['siteId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  version: json['version'] as String,
  requestedById: json['requestedById'] as String,
  number: json['number'] as String,
  groupId: json['groupId'] as String,
  lineNumber: (json['lineNumber'] as num).toInt(),
  overdueDays: (json['overdueDays'] as num).toInt(),
  status: RequestStatus.fromJson(json['status'] as String),
  priority: Priority.fromJson(json['priority'] as String),
  neededBy: DateTime.parse(json['neededBy'] as String),
  id: json['id'] as String,
  isSettled: json['isSettled'] as bool,
  quantity: Quantity.fromJson(json['quantity'] as Map<String, dynamic>),
  groupStatuses: (json['groupStatuses'] as List<dynamic>?)
      ?.map((e) => RequestStatusCount.fromJson(e as Map<String, dynamic>))
      .toList(),
  groupClientId: json['groupClientId'] as String?,
  note: json['note'] as String?,
  groupNote: json['groupNote'] as String?,
  subStatus: json['subStatus'] == null
      ? null
      : RequestSubStatusRef.fromJson(json['subStatus'] as Map<String, dynamic>),
  statusReason: json['statusReason'] == null
      ? null
      : StatusReasonResponse.fromJson(
          json['statusReason'] as Map<String, dynamic>,
        ),
  receivedQuantity: json['receivedQuantity'] == null
      ? null
      : Quantity.fromJson(json['receivedQuantity'] as Map<String, dynamic>),
  remainingQuantity: json['remainingQuantity'] == null
      ? null
      : Quantity.fromJson(json['remainingQuantity'] as Map<String, dynamic>),
  variance: json['variance'] == null
      ? null
      : VarianceResponse.fromJson(json['variance'] as Map<String, dynamic>),
  updatedByName: json['updatedByName'] as String?,
  lineCount: (json['lineCount'] as num?)?.toInt(),
  possibleDuplicateOf: json['possibleDuplicateOf'] == null
      ? null
      : DuplicateRefResponse.fromJson(
          json['possibleDuplicateOf'] as Map<String, dynamic>,
        ),
  order: json['order'] == null
      ? null
      : OrderResponse.fromJson(json['order'] as Map<String, dynamic>),
  hasDeliveryWithoutOrder: json['hasDeliveryWithoutOrder'] as bool?,
  clientCreatedAt: json['clientCreatedAt'] == null
      ? null
      : DateTime.parse(json['clientCreatedAt'] as String),
  requestedByName: json['requestedByName'] as String?,
  archivedAt: json['archivedAt'] == null
      ? null
      : DateTime.parse(json['archivedAt'] as String),
  archivedByName: json['archivedByName'] as String?,
  clientId: json['clientId'] as String?,
  siteCode: json['siteCode'] as String?,
  createdByName: json['createdByName'] as String?,
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  zoneId: json['zoneId'] as String?,
);

Map<String, dynamic> _$MaterialRequestResponseToJson(
  _MaterialRequestResponse instance,
) => <String, dynamic>{
  'product': instance.product,
  'siteId': instance.siteId,
  'createdAt': instance.createdAt.toIso8601String(),
  'version': instance.version,
  'requestedById': instance.requestedById,
  'number': instance.number,
  'groupId': instance.groupId,
  'lineNumber': instance.lineNumber,
  'overdueDays': instance.overdueDays,
  'status': instance.status,
  'priority': instance.priority,
  'neededBy': instance.neededBy.toIso8601String(),
  'id': instance.id,
  'isSettled': instance.isSettled,
  'quantity': instance.quantity,
  'groupStatuses': instance.groupStatuses,
  'groupClientId': instance.groupClientId,
  'note': instance.note,
  'groupNote': instance.groupNote,
  'subStatus': instance.subStatus,
  'statusReason': instance.statusReason,
  'receivedQuantity': instance.receivedQuantity,
  'remainingQuantity': instance.remainingQuantity,
  'variance': instance.variance,
  'updatedByName': instance.updatedByName,
  'lineCount': instance.lineCount,
  'possibleDuplicateOf': instance.possibleDuplicateOf,
  'order': instance.order,
  'hasDeliveryWithoutOrder': instance.hasDeliveryWithoutOrder,
  'clientCreatedAt': instance.clientCreatedAt?.toIso8601String(),
  'requestedByName': instance.requestedByName,
  'archivedAt': instance.archivedAt?.toIso8601String(),
  'archivedByName': instance.archivedByName,
  'clientId': instance.clientId,
  'siteCode': instance.siteCode,
  'createdByName': instance.createdByName,
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'zoneId': instance.zoneId,
};
