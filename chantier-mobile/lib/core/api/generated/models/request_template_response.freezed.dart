// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_template_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RequestTemplateResponse {

 String get id; String get name; List<RequestTemplateLineResponse> get lines;
/// Create a copy of RequestTemplateResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestTemplateResponseCopyWith<RequestTemplateResponse> get copyWith => _$RequestTemplateResponseCopyWithImpl<RequestTemplateResponse>(this as RequestTemplateResponse, _$identity);

  /// Serializes this RequestTemplateResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestTemplateResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.lines, lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(lines));

@override
String toString() {
  return 'RequestTemplateResponse(id: $id, name: $name, lines: $lines)';
}


}

/// @nodoc
abstract mixin class $RequestTemplateResponseCopyWith<$Res>  {
  factory $RequestTemplateResponseCopyWith(RequestTemplateResponse value, $Res Function(RequestTemplateResponse) _then) = _$RequestTemplateResponseCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<RequestTemplateLineResponse> lines
});



}
/// @nodoc
class _$RequestTemplateResponseCopyWithImpl<$Res>
    implements $RequestTemplateResponseCopyWith<$Res> {
  _$RequestTemplateResponseCopyWithImpl(this._self, this._then);

  final RequestTemplateResponse _self;
  final $Res Function(RequestTemplateResponse) _then;

/// Create a copy of RequestTemplateResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? lines = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestTemplateLineResponse>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _RequestTemplateResponse implements RequestTemplateResponse {
  const _RequestTemplateResponse({required this.id, required this.name, required final  List<RequestTemplateLineResponse> lines}): _lines = lines;
  factory _RequestTemplateResponse.fromJson(Map<String, dynamic> json) => _$RequestTemplateResponseFromJson(json);

@override final  String id;
@override final  String name;
 final  List<RequestTemplateLineResponse> _lines;
@override List<RequestTemplateLineResponse> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of RequestTemplateResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestTemplateResponseCopyWith<_RequestTemplateResponse> get copyWith => __$RequestTemplateResponseCopyWithImpl<_RequestTemplateResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RequestTemplateResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestTemplateResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_lines));

@override
String toString() {
  return 'RequestTemplateResponse(id: $id, name: $name, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$RequestTemplateResponseCopyWith<$Res> implements $RequestTemplateResponseCopyWith<$Res> {
  factory _$RequestTemplateResponseCopyWith(_RequestTemplateResponse value, $Res Function(_RequestTemplateResponse) _then) = __$RequestTemplateResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<RequestTemplateLineResponse> lines
});



}
/// @nodoc
class __$RequestTemplateResponseCopyWithImpl<$Res>
    implements _$RequestTemplateResponseCopyWith<$Res> {
  __$RequestTemplateResponseCopyWithImpl(this._self, this._then);

  final _RequestTemplateResponse _self;
  final $Res Function(_RequestTemplateResponse) _then;

/// Create a copy of RequestTemplateResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? lines = null,}) {
  return _then(_RequestTemplateResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestTemplateLineResponse>,
  ));
}


}

// dart format on
