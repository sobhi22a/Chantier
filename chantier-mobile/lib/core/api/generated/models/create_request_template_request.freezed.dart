// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_request_template_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateRequestTemplateRequest {

 String get name; List<RequestTemplateLineBody> get lines;
/// Create a copy of CreateRequestTemplateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateRequestTemplateRequestCopyWith<CreateRequestTemplateRequest> get copyWith => _$CreateRequestTemplateRequestCopyWithImpl<CreateRequestTemplateRequest>(this as CreateRequestTemplateRequest, _$identity);

  /// Serializes this CreateRequestTemplateRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateRequestTemplateRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.lines, lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(lines));

@override
String toString() {
  return 'CreateRequestTemplateRequest(name: $name, lines: $lines)';
}


}

/// @nodoc
abstract mixin class $CreateRequestTemplateRequestCopyWith<$Res>  {
  factory $CreateRequestTemplateRequestCopyWith(CreateRequestTemplateRequest value, $Res Function(CreateRequestTemplateRequest) _then) = _$CreateRequestTemplateRequestCopyWithImpl;
@useResult
$Res call({
 String name, List<RequestTemplateLineBody> lines
});



}
/// @nodoc
class _$CreateRequestTemplateRequestCopyWithImpl<$Res>
    implements $CreateRequestTemplateRequestCopyWith<$Res> {
  _$CreateRequestTemplateRequestCopyWithImpl(this._self, this._then);

  final CreateRequestTemplateRequest _self;
  final $Res Function(CreateRequestTemplateRequest) _then;

/// Create a copy of CreateRequestTemplateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? lines = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestTemplateLineBody>,
  ));
}

}


/// @nodoc
@JsonSerializable()

class _CreateRequestTemplateRequest implements CreateRequestTemplateRequest {
  const _CreateRequestTemplateRequest({required this.name, required final  List<RequestTemplateLineBody> lines}): _lines = lines;
  factory _CreateRequestTemplateRequest.fromJson(Map<String, dynamic> json) => _$CreateRequestTemplateRequestFromJson(json);

@override final  String name;
 final  List<RequestTemplateLineBody> _lines;
@override List<RequestTemplateLineBody> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of CreateRequestTemplateRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateRequestTemplateRequestCopyWith<_CreateRequestTemplateRequest> get copyWith => __$CreateRequestTemplateRequestCopyWithImpl<_CreateRequestTemplateRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateRequestTemplateRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateRequestTemplateRequest&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other._lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,const DeepCollectionEquality().hash(_lines));

@override
String toString() {
  return 'CreateRequestTemplateRequest(name: $name, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$CreateRequestTemplateRequestCopyWith<$Res> implements $CreateRequestTemplateRequestCopyWith<$Res> {
  factory _$CreateRequestTemplateRequestCopyWith(_CreateRequestTemplateRequest value, $Res Function(_CreateRequestTemplateRequest) _then) = __$CreateRequestTemplateRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, List<RequestTemplateLineBody> lines
});



}
/// @nodoc
class __$CreateRequestTemplateRequestCopyWithImpl<$Res>
    implements _$CreateRequestTemplateRequestCopyWith<$Res> {
  __$CreateRequestTemplateRequestCopyWithImpl(this._self, this._then);

  final _CreateRequestTemplateRequest _self;
  final $Res Function(_CreateRequestTemplateRequest) _then;

/// Create a copy of CreateRequestTemplateRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? lines = null,}) {
  return _then(_CreateRequestTemplateRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<RequestTemplateLineBody>,
  ));
}


}

// dart format on
