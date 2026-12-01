// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_task_line_body.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkTaskLineBody {

/// Zone du chantier.
 String get zoneId;/// Quantité, supérieure à 0, 3 décimales au plus.
 double get quantity;/// Identifiant généré par le client : le même envoi répété ne crée pas une seconde tâche.
 String? get clientId;
/// Create a copy of WorkTaskLineBody
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkTaskLineBodyCopyWith<WorkTaskLineBody> get copyWith => _$WorkTaskLineBodyCopyWithImpl<WorkTaskLineBody>(this as WorkTaskLineBody, _$identity);

  /// Serializes this WorkTaskLineBody to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkTaskLineBody&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.clientId, clientId) || other.clientId == clientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,quantity,clientId);

@override
String toString() {
  return 'WorkTaskLineBody(zoneId: $zoneId, quantity: $quantity, clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class $WorkTaskLineBodyCopyWith<$Res>  {
  factory $WorkTaskLineBodyCopyWith(WorkTaskLineBody value, $Res Function(WorkTaskLineBody) _then) = _$WorkTaskLineBodyCopyWithImpl;
@useResult
$Res call({
 String zoneId, double quantity, String? clientId
});



}
/// @nodoc
class _$WorkTaskLineBodyCopyWithImpl<$Res>
    implements $WorkTaskLineBodyCopyWith<$Res> {
  _$WorkTaskLineBodyCopyWithImpl(this._self, this._then);

  final WorkTaskLineBody _self;
  final $Res Function(WorkTaskLineBody) _then;

/// Create a copy of WorkTaskLineBody
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? zoneId = null,Object? quantity = null,Object? clientId = freezed,}) {
  return _then(_self.copyWith(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _WorkTaskLineBody implements WorkTaskLineBody {
  const _WorkTaskLineBody({required this.zoneId, required this.quantity, this.clientId});
  factory _WorkTaskLineBody.fromJson(Map<String, dynamic> json) => _$WorkTaskLineBodyFromJson(json);

/// Zone du chantier.
@override final  String zoneId;
/// Quantité, supérieure à 0, 3 décimales au plus.
@override final  double quantity;
/// Identifiant généré par le client : le même envoi répété ne crée pas une seconde tâche.
@override final  String? clientId;

/// Create a copy of WorkTaskLineBody
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkTaskLineBodyCopyWith<_WorkTaskLineBody> get copyWith => __$WorkTaskLineBodyCopyWithImpl<_WorkTaskLineBody>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkTaskLineBodyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkTaskLineBody&&(identical(other.zoneId, zoneId) || other.zoneId == zoneId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.clientId, clientId) || other.clientId == clientId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,zoneId,quantity,clientId);

@override
String toString() {
  return 'WorkTaskLineBody(zoneId: $zoneId, quantity: $quantity, clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class _$WorkTaskLineBodyCopyWith<$Res> implements $WorkTaskLineBodyCopyWith<$Res> {
  factory _$WorkTaskLineBodyCopyWith(_WorkTaskLineBody value, $Res Function(_WorkTaskLineBody) _then) = __$WorkTaskLineBodyCopyWithImpl;
@override @useResult
$Res call({
 String zoneId, double quantity, String? clientId
});



}
/// @nodoc
class __$WorkTaskLineBodyCopyWithImpl<$Res>
    implements _$WorkTaskLineBodyCopyWith<$Res> {
  __$WorkTaskLineBodyCopyWithImpl(this._self, this._then);

  final _WorkTaskLineBody _self;
  final $Res Function(_WorkTaskLineBody) _then;

/// Create a copy of WorkTaskLineBody
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? zoneId = null,Object? quantity = null,Object? clientId = freezed,}) {
  return _then(_WorkTaskLineBody(
zoneId: null == zoneId ? _self.zoneId : zoneId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
