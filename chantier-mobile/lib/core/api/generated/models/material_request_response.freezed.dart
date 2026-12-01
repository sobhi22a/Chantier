// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'material_request_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MaterialRequestResponse {

 ProductRefResponse get product; String get siteId; DateTime get createdAt;/// Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification.
 String get version; String get requestedById;/// Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite.
 String get number;/// En-tete de la demande, partage par ses lignes.
 String get groupId;/// Rang de la ligne dans la demande, a partir de 1.
 int get lineNumber;/// Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon.
 int get overdueDays; RequestStatus get status; Priority get priority;/// Date de besoin (« pour le »), date complete sans fuseau.
 DateTime get neededBy; String get id;/// Manque definitif accepte (« solde »).
 bool get isSettled;/// Quantite demandee et son unite.
 Quantity get quantity;/// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
 List<RequestStatusCount>? get groupStatuses;/// Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente.
 String? get groupClientId; String? get note;/// Remarque generale de la demande.
 String? get groupNote;/// Sous-statut libre de la ligne (ADR 0020), sans effet sur les regles.
 RequestSubStatusRef? get subStatus;/// Motif du refus ou de l'annulation.
 StatusReasonResponse? get statusReason;/// Recu cumule dans l'unite de la demande ; absent tant que la demande n'est pas commandee.
 Quantity? get receivedQuantity;/// Reste a livrer, jamais negatif ; absent tant que la demande n'est pas commandee.
 Quantity? get remainingQuantity; VarianceResponse? get variance; String? get updatedByName;/// Nombre de lignes de la demande ; absent de la synchronisation (il serait perime).
 int? get lineCount; DuplicateRefResponse? get possibleDuplicateOf;/// Commande active ; `null` sans commande. Ses champs commerciaux sont absents sans `Prices.View` et de la synchronisation.
 OrderResponse? get order;/// Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »).
 bool? get hasDeliveryWithoutOrder; DateTime? get clientCreatedAt; String? get requestedByName; DateTime? get archivedAt; String? get archivedByName;/// Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`.
 String? get clientId;/// Code du chantier (liste transversale et REST) ; absent de la synchronisation.
 String? get siteCode; String? get createdByName; DateTime? get updatedAt; String? get zoneId;
/// Create a copy of MaterialRequestResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MaterialRequestResponseCopyWith<MaterialRequestResponse> get copyWith => _$MaterialRequestResponseCopyWithImpl<MaterialRequestResponse>(this as MaterialRequestResponse, _$identity);

  /// Serializes this MaterialRequestResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MaterialRequestResponse&&(identical(other.product, product) || other.product == product)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.requestedById, requestedById) || other.requestedById == requestedById)&&(identical(other.number, number) || other.number == number)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.overdueDays, overdueDays) || other.overdueDays == overdueDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.neededBy, neededBy) || other.neededBy == neededBy)&&(identical(other.id, id) || other.id == id)&&(identical(other.isSettled, isSettled) || other.isSettled == isSettled)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&const DeepCollectionEquality().equals(other.groupStatuses, groupStatuses)&&(identical(other.groupClientId, groupClientId) || other.groupClientId == groupClientId)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupNote, groupNote) || other.groupNote == groupNote)&&(identical(other.subStatus, subStatus) || other.subStatus == subStatus)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.receivedQuantity, receivedQuantity) || other.receivedQuantity == receivedQuantity)&&(identical(other.remainingQuantity, remainingQuantity) || other.remainingQuantity == remainingQuantity)&&(identical(other.variance, variance) || other.variance == variance)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.lineCount, lineCount) || other.lineCount == lineCount)&&(identical(other.possibleDuplicateOf, possibleDuplicateOf) || other.possibleDuplicateOf == possibleDuplicateOf)&&(identical(other.order, order) || other.order == order)&&(identical(other.hasDeliveryWithoutOrder, hasDeliveryWithoutOrder) || other.hasDeliveryWithoutOrder == hasDeliveryWithoutOrder)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.requestedByName, requestedByName) || other.requestedByName == requestedByName)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.archivedByName, archivedByName) || other.archivedByName == archivedByName)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,product,siteId,createdAt,version,requestedById,number,groupId,lineNumber,overdueDays,status,priority,neededBy,id,isSettled,quantity,const DeepCollectionEquality().hash(groupStatuses),groupClientId,note,groupNote,subStatus,statusReason,receivedQuantity,remainingQuantity,variance,updatedByName,lineCount,possibleDuplicateOf,order,hasDeliveryWithoutOrder,clientCreatedAt,requestedByName,archivedAt,archivedByName,clientId,siteCode,createdByName,updatedAt,zoneId]);

@override
String toString() {
  return 'MaterialRequestResponse(product: $product, siteId: $siteId, createdAt: $createdAt, version: $version, requestedById: $requestedById, number: $number, groupId: $groupId, lineNumber: $lineNumber, overdueDays: $overdueDays, status: $status, priority: $priority, neededBy: $neededBy, id: $id, isSettled: $isSettled, quantity: $quantity, groupStatuses: $groupStatuses, groupClientId: $groupClientId, note: $note, groupNote: $groupNote, subStatus: $subStatus, statusReason: $statusReason, receivedQuantity: $receivedQuantity, remainingQuantity: $remainingQuantity, variance: $variance, updatedByName: $updatedByName, lineCount: $lineCount, possibleDuplicateOf: $possibleDuplicateOf, order: $order, hasDeliveryWithoutOrder: $hasDeliveryWithoutOrder, clientCreatedAt: $clientCreatedAt, requestedByName: $requestedByName, archivedAt: $archivedAt, archivedByName: $archivedByName, clientId: $clientId, siteCode: $siteCode, createdByName: $createdByName, updatedAt: $updatedAt, zoneId: $zoneId)';
}


}

/// @nodoc
abstract mixin class $MaterialRequestResponseCopyWith<$Res>  {
  factory $MaterialRequestResponseCopyWith(MaterialRequestResponse value, $Res Function(MaterialRequestResponse) _then) = _$MaterialRequestResponseCopyWithImpl;
@useResult
$Res call({
 ProductRefResponse product, String siteId, DateTime createdAt, String version, String requestedById, String number, String groupId, int lineNumber, int overdueDays, RequestStatus status, Priority priority, DateTime neededBy, String id, bool isSettled, Quantity quantity, List<RequestStatusCount>? groupStatuses, String? groupClientId, String? note, String? groupNote, RequestSubStatusRef? subStatus, StatusReasonResponse? statusReason, Quantity? receivedQuantity, Quantity? remainingQuantity, VarianceResponse? variance, String? updatedByName, int? lineCount, DuplicateRefResponse? possibleDuplicateOf, OrderResponse? order, bool? hasDeliveryWithoutOrder, DateTime? clientCreatedAt, String? requestedByName, DateTime? archivedAt, String? archivedByName, String? clientId, String? siteCode, String? createdByName, DateTime? updatedAt, String? zoneId
});



}
/// @nodoc
class _$MaterialRequestResponseCopyWithImpl<$Res>
    implements $MaterialRequestResponseCopyWith<$Res> {
  _$MaterialRequestResponseCopyWithImpl(this._self, this._then);

  final MaterialRequestResponse _self;
  final $Res Function(MaterialRequestResponse) _then;

/// Create a copy of MaterialRequestResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? product = null,Object? siteId = null,Object? createdAt = null,Object? version = null,Object? requestedById = null,Object? number = null,Object? groupId = null,Object? lineNumber = null,Object? overdueDays = null,Object? status = null,Object? priority = null,Object? neededBy = null,Object? id = null,Object? isSettled = null,Object? quantity = null,Object? groupStatuses = freezed,Object? groupClientId = freezed,Object? note = freezed,Object? groupNote = freezed,Object? subStatus = freezed,Object? statusReason = freezed,Object? receivedQuantity = freezed,Object? remainingQuantity = freezed,Object? variance = freezed,Object? updatedByName = freezed,Object? lineCount = freezed,Object? possibleDuplicateOf = freezed,Object? order = freezed,Object? hasDeliveryWithoutOrder = freezed,Object? clientCreatedAt = freezed,Object? requestedByName = freezed,Object? archivedAt = freezed,Object? archivedByName = freezed,Object? clientId = freezed,Object? siteCode = freezed,Object? createdByName = freezed,Object? updatedAt = freezed,Object? zoneId = freezed,}) {
  return _then(_self.copyWith(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,requestedById: null == requestedById ? _self.requestedById : requestedById // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,overdueDays: null == overdueDays ? _self.overdueDays : overdueDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,neededBy: null == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isSettled: null == isSettled ? _self.isSettled : isSettled // ignore: cast_nullable_to_non_nullable
as bool,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,groupStatuses: freezed == groupStatuses ? _self.groupStatuses : groupStatuses // ignore: cast_nullable_to_non_nullable
as List<RequestStatusCount>?,groupClientId: freezed == groupClientId ? _self.groupClientId : groupClientId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,groupNote: freezed == groupNote ? _self.groupNote : groupNote // ignore: cast_nullable_to_non_nullable
as String?,subStatus: freezed == subStatus ? _self.subStatus : subStatus // ignore: cast_nullable_to_non_nullable
as RequestSubStatusRef?,statusReason: freezed == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as StatusReasonResponse?,receivedQuantity: freezed == receivedQuantity ? _self.receivedQuantity : receivedQuantity // ignore: cast_nullable_to_non_nullable
as Quantity?,remainingQuantity: freezed == remainingQuantity ? _self.remainingQuantity : remainingQuantity // ignore: cast_nullable_to_non_nullable
as Quantity?,variance: freezed == variance ? _self.variance : variance // ignore: cast_nullable_to_non_nullable
as VarianceResponse?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,lineCount: freezed == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int?,possibleDuplicateOf: freezed == possibleDuplicateOf ? _self.possibleDuplicateOf : possibleDuplicateOf // ignore: cast_nullable_to_non_nullable
as DuplicateRefResponse?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderResponse?,hasDeliveryWithoutOrder: freezed == hasDeliveryWithoutOrder ? _self.hasDeliveryWithoutOrder : hasDeliveryWithoutOrder // ignore: cast_nullable_to_non_nullable
as bool?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,requestedByName: freezed == requestedByName ? _self.requestedByName : requestedByName // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedByName: freezed == archivedByName ? _self.archivedByName : archivedByName // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,siteCode: freezed == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,zoneId: freezed == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _MaterialRequestResponse implements MaterialRequestResponse {
  const _MaterialRequestResponse({required this.product, required this.siteId, required this.createdAt, required this.version, required this.requestedById, required this.number, required this.groupId, required this.lineNumber, required this.overdueDays, required this.status, required this.priority, required this.neededBy, required this.id, required this.isSettled, required this.quantity, final  List<RequestStatusCount>? groupStatuses, this.groupClientId, this.note, this.groupNote, this.subStatus, this.statusReason, this.receivedQuantity, this.remainingQuantity, this.variance, this.updatedByName, this.lineCount, this.possibleDuplicateOf, this.order, this.hasDeliveryWithoutOrder, this.clientCreatedAt, this.requestedByName, this.archivedAt, this.archivedByName, this.clientId, this.siteCode, this.createdByName, this.updatedAt, this.zoneId}): _groupStatuses = groupStatuses;
  factory _MaterialRequestResponse.fromJson(Map<String, dynamic> json) => _$MaterialRequestResponseFromJson(json);

@override final  ProductRefResponse product;
@override final  String siteId;
@override final  DateTime createdAt;
/// Jeton de concurrence (entier decimal en chaine), a renvoyer a la modification.
@override final  String version;
@override final  String requestedById;
/// Numero de la ligne, donne par le serveur : `DEM-014` pour la premiere, `DEM-014/02` ensuite.
@override final  String number;
/// En-tete de la demande, partage par ses lignes.
@override final  String groupId;
/// Rang de la ligne dans la demande, a partir de 1.
@override final  int lineNumber;
/// Jours de retard par rapport a la date de besoin (date d'Algerie), pour une demande ouverte ; 0 sinon.
@override final  int overdueDays;
@override final  RequestStatus status;
@override final  Priority priority;
/// Date de besoin (« pour le »), date complete sans fuseau.
@override final  DateTime neededBy;
@override final  String id;
/// Manque definitif accepte (« solde »).
@override final  bool isSettled;
/// Quantite demandee et son unite.
@override final  Quantity quantity;
/// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
 final  List<RequestStatusCount>? _groupStatuses;
/// Nombre de lignes de la demande par statut, a partir de deux lignes ; absent de la synchronisation.
@override List<RequestStatusCount>? get groupStatuses {
  final value = _groupStatuses;
  if (value == null) return null;
  if (_groupStatuses is EqualUnmodifiableListView) return _groupStatuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Identifiant de creation de la demande (hors ligne ou groupee) : le telephone y rattache ses lignes encore en attente.
@override final  String? groupClientId;
@override final  String? note;
/// Remarque generale de la demande.
@override final  String? groupNote;
/// Sous-statut libre de la ligne (ADR 0020), sans effet sur les regles.
@override final  RequestSubStatusRef? subStatus;
/// Motif du refus ou de l'annulation.
@override final  StatusReasonResponse? statusReason;
/// Recu cumule dans l'unite de la demande ; absent tant que la demande n'est pas commandee.
@override final  Quantity? receivedQuantity;
/// Reste a livrer, jamais negatif ; absent tant que la demande n'est pas commandee.
@override final  Quantity? remainingQuantity;
@override final  VarianceResponse? variance;
@override final  String? updatedByName;
/// Nombre de lignes de la demande ; absent de la synchronisation (il serait perime).
@override final  int? lineCount;
@override final  DuplicateRefResponse? possibleDuplicateOf;
/// Commande active ; `null` sans commande. Ses champs commerciaux sont absents sans `Prices.View` et de la synchronisation.
@override final  OrderResponse? order;
/// Demande validee qui a deja une livraison rattachee non annulee (badge « Livraison recue sans commande enregistree »).
@override final  bool? hasDeliveryWithoutOrder;
@override final  DateTime? clientCreatedAt;
@override final  String? requestedByName;
@override final  DateTime? archivedAt;
@override final  String? archivedByName;
/// Identifiant genere par le telephone qui a cree la demande (creation hors ligne), sinon `null`.
@override final  String? clientId;
/// Code du chantier (liste transversale et REST) ; absent de la synchronisation.
@override final  String? siteCode;
@override final  String? createdByName;
@override final  DateTime? updatedAt;
@override final  String? zoneId;

/// Create a copy of MaterialRequestResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MaterialRequestResponseCopyWith<_MaterialRequestResponse> get copyWith => __$MaterialRequestResponseCopyWithImpl<_MaterialRequestResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MaterialRequestResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MaterialRequestResponse&&(identical(other.product, product) || other.product == product)&&(identical(other.siteId, siteId) || other.siteId == siteId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.version, version) || other.version == version)&&(identical(other.requestedById, requestedById) || other.requestedById == requestedById)&&(identical(other.number, number) || other.number == number)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.lineNumber, lineNumber) || other.lineNumber == lineNumber)&&(identical(other.overdueDays, overdueDays) || other.overdueDays == overdueDays)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.neededBy, neededBy) || other.neededBy == neededBy)&&(identical(other.id, id) || other.id == id)&&(identical(other.isSettled, isSettled) || other.isSettled == isSettled)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&const DeepCollectionEquality().equals(other._groupStatuses, _groupStatuses)&&(identical(other.groupClientId, groupClientId) || other.groupClientId == groupClientId)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupNote, groupNote) || other.groupNote == groupNote)&&(identical(other.subStatus, subStatus) || other.subStatus == subStatus)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.receivedQuantity, receivedQuantity) || other.receivedQuantity == receivedQuantity)&&(identical(other.remainingQuantity, remainingQuantity) || other.remainingQuantity == remainingQuantity)&&(identical(other.variance, variance) || other.variance == variance)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.lineCount, lineCount) || other.lineCount == lineCount)&&(identical(other.possibleDuplicateOf, possibleDuplicateOf) || other.possibleDuplicateOf == possibleDuplicateOf)&&(identical(other.order, order) || other.order == order)&&(identical(other.hasDeliveryWithoutOrder, hasDeliveryWithoutOrder) || other.hasDeliveryWithoutOrder == hasDeliveryWithoutOrder)&&(identical(other.clientCreatedAt, clientCreatedAt) || other.clientCreatedAt == clientCreatedAt)&&(identical(other.requestedByName, requestedByName) || other.requestedByName == requestedByName)&&(identical(other.archivedAt, archivedAt) || other.archivedAt == archivedAt)&&(identical(other.archivedByName, archivedByName) || other.archivedByName == archivedByName)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.siteCode, siteCode) || other.siteCode == siteCode)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,product,siteId,createdAt,version,requestedById,number,groupId,lineNumber,overdueDays,status,priority,neededBy,id,isSettled,quantity,const DeepCollectionEquality().hash(_groupStatuses),groupClientId,note,groupNote,subStatus,statusReason,receivedQuantity,remainingQuantity,variance,updatedByName,lineCount,possibleDuplicateOf,order,hasDeliveryWithoutOrder,clientCreatedAt,requestedByName,archivedAt,archivedByName,clientId,siteCode,createdByName,updatedAt,zoneId]);

@override
String toString() {
  return 'MaterialRequestResponse(product: $product, siteId: $siteId, createdAt: $createdAt, version: $version, requestedById: $requestedById, number: $number, groupId: $groupId, lineNumber: $lineNumber, overdueDays: $overdueDays, status: $status, priority: $priority, neededBy: $neededBy, id: $id, isSettled: $isSettled, quantity: $quantity, groupStatuses: $groupStatuses, groupClientId: $groupClientId, note: $note, groupNote: $groupNote, subStatus: $subStatus, statusReason: $statusReason, receivedQuantity: $receivedQuantity, remainingQuantity: $remainingQuantity, variance: $variance, updatedByName: $updatedByName, lineCount: $lineCount, possibleDuplicateOf: $possibleDuplicateOf, order: $order, hasDeliveryWithoutOrder: $hasDeliveryWithoutOrder, clientCreatedAt: $clientCreatedAt, requestedByName: $requestedByName, archivedAt: $archivedAt, archivedByName: $archivedByName, clientId: $clientId, siteCode: $siteCode, createdByName: $createdByName, updatedAt: $updatedAt, zoneId: $zoneId)';
}


}

/// @nodoc
abstract mixin class _$MaterialRequestResponseCopyWith<$Res> implements $MaterialRequestResponseCopyWith<$Res> {
  factory _$MaterialRequestResponseCopyWith(_MaterialRequestResponse value, $Res Function(_MaterialRequestResponse) _then) = __$MaterialRequestResponseCopyWithImpl;
@override @useResult
$Res call({
 ProductRefResponse product, String siteId, DateTime createdAt, String version, String requestedById, String number, String groupId, int lineNumber, int overdueDays, RequestStatus status, Priority priority, DateTime neededBy, String id, bool isSettled, Quantity quantity, List<RequestStatusCount>? groupStatuses, String? groupClientId, String? note, String? groupNote, RequestSubStatusRef? subStatus, StatusReasonResponse? statusReason, Quantity? receivedQuantity, Quantity? remainingQuantity, VarianceResponse? variance, String? updatedByName, int? lineCount, DuplicateRefResponse? possibleDuplicateOf, OrderResponse? order, bool? hasDeliveryWithoutOrder, DateTime? clientCreatedAt, String? requestedByName, DateTime? archivedAt, String? archivedByName, String? clientId, String? siteCode, String? createdByName, DateTime? updatedAt, String? zoneId
});



}
/// @nodoc
class __$MaterialRequestResponseCopyWithImpl<$Res>
    implements _$MaterialRequestResponseCopyWith<$Res> {
  __$MaterialRequestResponseCopyWithImpl(this._self, this._then);

  final _MaterialRequestResponse _self;
  final $Res Function(_MaterialRequestResponse) _then;

/// Create a copy of MaterialRequestResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? product = null,Object? siteId = null,Object? createdAt = null,Object? version = null,Object? requestedById = null,Object? number = null,Object? groupId = null,Object? lineNumber = null,Object? overdueDays = null,Object? status = null,Object? priority = null,Object? neededBy = null,Object? id = null,Object? isSettled = null,Object? quantity = null,Object? groupStatuses = freezed,Object? groupClientId = freezed,Object? note = freezed,Object? groupNote = freezed,Object? subStatus = freezed,Object? statusReason = freezed,Object? receivedQuantity = freezed,Object? remainingQuantity = freezed,Object? variance = freezed,Object? updatedByName = freezed,Object? lineCount = freezed,Object? possibleDuplicateOf = freezed,Object? order = freezed,Object? hasDeliveryWithoutOrder = freezed,Object? clientCreatedAt = freezed,Object? requestedByName = freezed,Object? archivedAt = freezed,Object? archivedByName = freezed,Object? clientId = freezed,Object? siteCode = freezed,Object? createdByName = freezed,Object? updatedAt = freezed,Object? zoneId = freezed,}) {
  return _then(_MaterialRequestResponse(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as ProductRefResponse,siteId: null == siteId ? _self.siteId : siteId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,requestedById: null == requestedById ? _self.requestedById : requestedById // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,lineNumber: null == lineNumber ? _self.lineNumber : lineNumber // ignore: cast_nullable_to_non_nullable
as int,overdueDays: null == overdueDays ? _self.overdueDays : overdueDays // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as Priority,neededBy: null == neededBy ? _self.neededBy : neededBy // ignore: cast_nullable_to_non_nullable
as DateTime,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isSettled: null == isSettled ? _self.isSettled : isSettled // ignore: cast_nullable_to_non_nullable
as bool,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Quantity,groupStatuses: freezed == groupStatuses ? _self._groupStatuses : groupStatuses // ignore: cast_nullable_to_non_nullable
as List<RequestStatusCount>?,groupClientId: freezed == groupClientId ? _self.groupClientId : groupClientId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,groupNote: freezed == groupNote ? _self.groupNote : groupNote // ignore: cast_nullable_to_non_nullable
as String?,subStatus: freezed == subStatus ? _self.subStatus : subStatus // ignore: cast_nullable_to_non_nullable
as RequestSubStatusRef?,statusReason: freezed == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as StatusReasonResponse?,receivedQuantity: freezed == receivedQuantity ? _self.receivedQuantity : receivedQuantity // ignore: cast_nullable_to_non_nullable
as Quantity?,remainingQuantity: freezed == remainingQuantity ? _self.remainingQuantity : remainingQuantity // ignore: cast_nullable_to_non_nullable
as Quantity?,variance: freezed == variance ? _self.variance : variance // ignore: cast_nullable_to_non_nullable
as VarianceResponse?,updatedByName: freezed == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String?,lineCount: freezed == lineCount ? _self.lineCount : lineCount // ignore: cast_nullable_to_non_nullable
as int?,possibleDuplicateOf: freezed == possibleDuplicateOf ? _self.possibleDuplicateOf : possibleDuplicateOf // ignore: cast_nullable_to_non_nullable
as DuplicateRefResponse?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as OrderResponse?,hasDeliveryWithoutOrder: freezed == hasDeliveryWithoutOrder ? _self.hasDeliveryWithoutOrder : hasDeliveryWithoutOrder // ignore: cast_nullable_to_non_nullable
as bool?,clientCreatedAt: freezed == clientCreatedAt ? _self.clientCreatedAt : clientCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,requestedByName: freezed == requestedByName ? _self.requestedByName : requestedByName // ignore: cast_nullable_to_non_nullable
as String?,archivedAt: freezed == archivedAt ? _self.archivedAt : archivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,archivedByName: freezed == archivedByName ? _self.archivedByName : archivedByName // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,siteCode: freezed == siteCode ? _self.siteCode : siteCode // ignore: cast_nullable_to_non_nullable
as String?,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,zoneId: freezed == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
