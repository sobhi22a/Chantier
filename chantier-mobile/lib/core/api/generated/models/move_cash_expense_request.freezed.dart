// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'move_cash_expense_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MoveCashExpenseRequest {

/// Autre caisse ouverte du titulaire (404 si ce n'est pas la sienne, 422 `CAISSE_CLOTUREE` si elle est clôturée).
 String get targetCashBoxId;/// Identifiant de la nouvelle dépense : un renvoi donne 200 et la même dépense, sans nouveau numéro.
 String get newClientId;/// Autre personne payée, si celle de la dépense n'est pas affectée au chantier de la nouvelle caisse (422 `OUVRIER_NON_AFFECTE`).
 String? get tierId;
/// Create a copy of MoveCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoveCashExpenseRequestCopyWith<MoveCashExpenseRequest> get copyWith => _$MoveCashExpenseRequestCopyWithImpl<MoveCashExpenseRequest>(this as MoveCashExpenseRequest, _$identity);

  /// Serializes this MoveCashExpenseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoveCashExpenseRequest&&(identical(other.targetCashBoxId, targetCashBoxId) || other.targetCashBoxId == targetCashBoxId)&&(identical(other.newClientId, newClientId) || other.newClientId == newClientId)&&(identical(other.tierId, tierId) || other.tierId == tierId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetCashBoxId,newClientId,tierId);

@override
String toString() {
  return 'MoveCashExpenseRequest(targetCashBoxId: $targetCashBoxId, newClientId: $newClientId, tierId: $tierId)';
}


}

/// @nodoc
abstract mixin class $MoveCashExpenseRequestCopyWith<$Res>  {
  factory $MoveCashExpenseRequestCopyWith(MoveCashExpenseRequest value, $Res Function(MoveCashExpenseRequest) _then) = _$MoveCashExpenseRequestCopyWithImpl;
@useResult
$Res call({
 String targetCashBoxId, String newClientId, String? tierId
});



}
/// @nodoc
class _$MoveCashExpenseRequestCopyWithImpl<$Res>
    implements $MoveCashExpenseRequestCopyWith<$Res> {
  _$MoveCashExpenseRequestCopyWithImpl(this._self, this._then);

  final MoveCashExpenseRequest _self;
  final $Res Function(MoveCashExpenseRequest) _then;

/// Create a copy of MoveCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? targetCashBoxId = null,Object? newClientId = null,Object? tierId = freezed,}) {
  return _then(_self.copyWith(
targetCashBoxId: null == targetCashBoxId ? _self.targetCashBoxId : targetCashBoxId // ignore: cast_nullable_to_non_nullable
as String,newClientId: null == newClientId ? _self.newClientId : newClientId // ignore: cast_nullable_to_non_nullable
as String,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _MoveCashExpenseRequest implements MoveCashExpenseRequest {
  const _MoveCashExpenseRequest({required this.targetCashBoxId, required this.newClientId, this.tierId});
  factory _MoveCashExpenseRequest.fromJson(Map<String, dynamic> json) => _$MoveCashExpenseRequestFromJson(json);

/// Autre caisse ouverte du titulaire (404 si ce n'est pas la sienne, 422 `CAISSE_CLOTUREE` si elle est clôturée).
@override final  String targetCashBoxId;
/// Identifiant de la nouvelle dépense : un renvoi donne 200 et la même dépense, sans nouveau numéro.
@override final  String newClientId;
/// Autre personne payée, si celle de la dépense n'est pas affectée au chantier de la nouvelle caisse (422 `OUVRIER_NON_AFFECTE`).
@override final  String? tierId;

/// Create a copy of MoveCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoveCashExpenseRequestCopyWith<_MoveCashExpenseRequest> get copyWith => __$MoveCashExpenseRequestCopyWithImpl<_MoveCashExpenseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoveCashExpenseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoveCashExpenseRequest&&(identical(other.targetCashBoxId, targetCashBoxId) || other.targetCashBoxId == targetCashBoxId)&&(identical(other.newClientId, newClientId) || other.newClientId == newClientId)&&(identical(other.tierId, tierId) || other.tierId == tierId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,targetCashBoxId,newClientId,tierId);

@override
String toString() {
  return 'MoveCashExpenseRequest(targetCashBoxId: $targetCashBoxId, newClientId: $newClientId, tierId: $tierId)';
}


}

/// @nodoc
abstract mixin class _$MoveCashExpenseRequestCopyWith<$Res> implements $MoveCashExpenseRequestCopyWith<$Res> {
  factory _$MoveCashExpenseRequestCopyWith(_MoveCashExpenseRequest value, $Res Function(_MoveCashExpenseRequest) _then) = __$MoveCashExpenseRequestCopyWithImpl;
@override @useResult
$Res call({
 String targetCashBoxId, String newClientId, String? tierId
});



}
/// @nodoc
class __$MoveCashExpenseRequestCopyWithImpl<$Res>
    implements _$MoveCashExpenseRequestCopyWith<$Res> {
  __$MoveCashExpenseRequestCopyWithImpl(this._self, this._then);

  final _MoveCashExpenseRequest _self;
  final $Res Function(_MoveCashExpenseRequest) _then;

/// Create a copy of MoveCashExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? targetCashBoxId = null,Object? newClientId = null,Object? tierId = freezed,}) {
  return _then(_MoveCashExpenseRequest(
targetCashBoxId: null == targetCashBoxId ? _self.targetCashBoxId : targetCashBoxId // ignore: cast_nullable_to_non_nullable
as String,newClientId: null == newClientId ? _self.newClientId : newClientId // ignore: cast_nullable_to_non_nullable
as String,tierId: freezed == tierId ? _self.tierId : tierId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
