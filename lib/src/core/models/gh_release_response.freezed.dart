// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gh_release_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GHReleaseResponse {

 String get htmlUrl; String get tagName;
/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GHReleaseResponseCopyWith<GHReleaseResponse> get copyWith => _$GHReleaseResponseCopyWithImpl<GHReleaseResponse>(this as GHReleaseResponse, _$identity);

  /// Serializes this GHReleaseResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GHReleaseResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHReleaseResponse&&(identical(other.htmlUrl, _this.htmlUrl) || other.htmlUrl == _this.htmlUrl)&&(identical(other.tagName, _this.tagName) || other.tagName == _this.tagName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHReleaseResponse;
  return Object.hash(runtimeType,_this.htmlUrl,_this.tagName);
}

@override
String toString() {
  final _this = this as GHReleaseResponse;
  return 'GHReleaseResponse(htmlUrl: ${_this.htmlUrl}, tagName: ${_this.tagName})';
}


}

/// @nodoc
abstract mixin class $GHReleaseResponseCopyWith<$Res>  {
  factory $GHReleaseResponseCopyWith(GHReleaseResponse value, $Res Function(GHReleaseResponse) _then) = _$GHReleaseResponseCopyWithImpl;
@useResult
$Res call({
 String htmlUrl, String tagName
});




}
/// @nodoc
class _$GHReleaseResponseCopyWithImpl<$Res>
    implements $GHReleaseResponseCopyWith<$Res> {
  _$GHReleaseResponseCopyWithImpl(this._self, this._then);

  final GHReleaseResponse _self;
  final $Res Function(GHReleaseResponse) _then;

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? htmlUrl = null,Object? tagName = null,}) {
  return _then(GHReleaseResponse(
htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}



/// @nodoc

@JsonSerializable(fieldRename: .snake)
class _GHReleaseResponse implements GHReleaseResponse {
  const _GHReleaseResponse({required this.htmlUrl, required this.tagName});
  factory _GHReleaseResponse.fromJson(Map<String, dynamic> json) => _$GHReleaseResponseFromJson(json);

@override final  String htmlUrl;
@override final  String tagName;

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GHReleaseResponseCopyWith<_GHReleaseResponse> get copyWith => __$GHReleaseResponseCopyWithImpl<_GHReleaseResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GHReleaseResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHReleaseResponse&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.tagName, tagName) || other.tagName == tagName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,htmlUrl,tagName);
}

@override
String toString() {
    return 'GHReleaseResponse(htmlUrl: $htmlUrl, tagName: $tagName)';
}


}

/// @nodoc
abstract mixin class _$GHReleaseResponseCopyWith<$Res> implements $GHReleaseResponseCopyWith<$Res> {
  factory _$GHReleaseResponseCopyWith(_GHReleaseResponse value, $Res Function(_GHReleaseResponse) _then) = __$GHReleaseResponseCopyWithImpl;
@override @useResult
$Res call({
 String htmlUrl, String tagName
});




}
/// @nodoc
class __$GHReleaseResponseCopyWithImpl<$Res>
    implements _$GHReleaseResponseCopyWith<$Res> {
  __$GHReleaseResponseCopyWithImpl(this._self, this._then);

  final _GHReleaseResponse _self;
  final $Res Function(_GHReleaseResponse) _then;

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? htmlUrl = null,Object? tagName = null,}) {
  return _then(_GHReleaseResponse(
htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
