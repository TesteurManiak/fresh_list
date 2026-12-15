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

 Uri get htmlUrl; String get tagName; List<GHReleaseAsset> get assets;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHReleaseResponse&&(identical(other.htmlUrl, _this.htmlUrl) || other.htmlUrl == _this.htmlUrl)&&(identical(other.tagName, _this.tagName) || other.tagName == _this.tagName)&&const DeepCollectionEquality().equals(other.assets, _this.assets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHReleaseResponse;
  return Object.hash(runtimeType,_this.htmlUrl,_this.tagName,const DeepCollectionEquality().hash(_this.assets));
}

@override
String toString() {
  final _this = this as GHReleaseResponse;
  return 'GHReleaseResponse(htmlUrl: ${_this.htmlUrl}, tagName: ${_this.tagName}, assets: ${_this.assets})';
}


}

/// @nodoc
abstract mixin class $GHReleaseResponseCopyWith<$Res>  {
  factory $GHReleaseResponseCopyWith(GHReleaseResponse value, $Res Function(GHReleaseResponse) _then) = _$GHReleaseResponseCopyWithImpl;
@useResult
$Res call({
 Uri htmlUrl, String tagName, List<GHReleaseAsset> assets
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
@pragma('vm:prefer-inline') @override $Res call({Object? htmlUrl = null,Object? tagName = null,Object? assets = null,}) {
  return _then(GHReleaseResponse(
htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as Uri,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,assets: null == assets ? _self.assets : assets // ignore: cast_nullable_to_non_nullable
as List<GHReleaseAsset>,
  ));
}

}



/// @nodoc

@JsonSerializable(fieldRename: .snake, explicitToJson: true)
class _GHReleaseResponse extends GHReleaseResponse {
  const _GHReleaseResponse({required this.htmlUrl, required this.tagName,  List<GHReleaseAsset> assets = const []}): _assets = assets,super._();
  factory _GHReleaseResponse.fromJson(Map<String, dynamic> json) => _$GHReleaseResponseFromJson(json);

@override final  Uri htmlUrl;
@override final  String tagName;
 final  List<GHReleaseAsset> _assets;
@override@JsonKey() List<GHReleaseAsset> get assets {
  if (_assets is EqualUnmodifiableListView) return _assets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assets);
}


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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHReleaseResponse&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&const DeepCollectionEquality().equals(other.assets, _assets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,htmlUrl,tagName,const DeepCollectionEquality().hash(_assets));
}

@override
String toString() {
    return 'GHReleaseResponse(htmlUrl: $htmlUrl, tagName: $tagName, assets: $assets)';
}


}

/// @nodoc
abstract mixin class _$GHReleaseResponseCopyWith<$Res> implements $GHReleaseResponseCopyWith<$Res> {
  factory _$GHReleaseResponseCopyWith(_GHReleaseResponse value, $Res Function(_GHReleaseResponse) _then) = __$GHReleaseResponseCopyWithImpl;
@override @useResult
$Res call({
 Uri htmlUrl, String tagName, List<GHReleaseAsset> assets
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
@override @pragma('vm:prefer-inline') $Res call({Object? htmlUrl = null,Object? tagName = null,Object? assets = null,}) {
  return _then(_GHReleaseResponse(
htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as Uri,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,assets: null == assets ? _self._assets : assets // ignore: cast_nullable_to_non_nullable
as List<GHReleaseAsset>,
  ));
}


}


/// @nodoc
mixin _$GHReleaseAsset {

 String get name; Uri get browserDownloadUrl; String get contentType; int get size;
/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GHReleaseAssetCopyWith<GHReleaseAsset> get copyWith => _$GHReleaseAssetCopyWithImpl<GHReleaseAsset>(this as GHReleaseAsset, _$identity);

  /// Serializes this GHReleaseAsset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GHReleaseAsset;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHReleaseAsset&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.browserDownloadUrl, _this.browserDownloadUrl) || other.browserDownloadUrl == _this.browserDownloadUrl)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.size, _this.size) || other.size == _this.size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHReleaseAsset;
  return Object.hash(runtimeType,_this.name,_this.browserDownloadUrl,_this.contentType,_this.size);
}

@override
String toString() {
  final _this = this as GHReleaseAsset;
  return 'GHReleaseAsset(name: ${_this.name}, browserDownloadUrl: ${_this.browserDownloadUrl}, contentType: ${_this.contentType}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $GHReleaseAssetCopyWith<$Res>  {
  factory $GHReleaseAssetCopyWith(GHReleaseAsset value, $Res Function(GHReleaseAsset) _then) = _$GHReleaseAssetCopyWithImpl;
@useResult
$Res call({
 String name, Uri browserDownloadUrl, String contentType, int size
});




}
/// @nodoc
class _$GHReleaseAssetCopyWithImpl<$Res>
    implements $GHReleaseAssetCopyWith<$Res> {
  _$GHReleaseAssetCopyWithImpl(this._self, this._then);

  final GHReleaseAsset _self;
  final $Res Function(GHReleaseAsset) _then;

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? browserDownloadUrl = null,Object? contentType = null,Object? size = null,}) {
  return _then(GHReleaseAsset(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,browserDownloadUrl: null == browserDownloadUrl ? _self.browserDownloadUrl : browserDownloadUrl // ignore: cast_nullable_to_non_nullable
as Uri,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



/// @nodoc

@JsonSerializable(fieldRename: .snake)
class _GHReleaseAsset implements GHReleaseAsset {
  const _GHReleaseAsset({required this.name, required this.browserDownloadUrl, required this.contentType, required this.size});
  factory _GHReleaseAsset.fromJson(Map<String, dynamic> json) => _$GHReleaseAssetFromJson(json);

@override final  String name;
@override final  Uri browserDownloadUrl;
@override final  String contentType;
@override final  int size;

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GHReleaseAssetCopyWith<_GHReleaseAsset> get copyWith => __$GHReleaseAssetCopyWithImpl<_GHReleaseAsset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GHReleaseAssetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHReleaseAsset&&(identical(other.name, name) || other.name == name)&&(identical(other.browserDownloadUrl, browserDownloadUrl) || other.browserDownloadUrl == browserDownloadUrl)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.size, size) || other.size == size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,browserDownloadUrl,contentType,size);
}

@override
String toString() {
    return 'GHReleaseAsset(name: $name, browserDownloadUrl: $browserDownloadUrl, contentType: $contentType, size: $size)';
}


}

/// @nodoc
abstract mixin class _$GHReleaseAssetCopyWith<$Res> implements $GHReleaseAssetCopyWith<$Res> {
  factory _$GHReleaseAssetCopyWith(_GHReleaseAsset value, $Res Function(_GHReleaseAsset) _then) = __$GHReleaseAssetCopyWithImpl;
@override @useResult
$Res call({
 String name, Uri browserDownloadUrl, String contentType, int size
});




}
/// @nodoc
class __$GHReleaseAssetCopyWithImpl<$Res>
    implements _$GHReleaseAssetCopyWith<$Res> {
  __$GHReleaseAssetCopyWithImpl(this._self, this._then);

  final _GHReleaseAsset _self;
  final $Res Function(_GHReleaseAsset) _then;

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? browserDownloadUrl = null,Object? contentType = null,Object? size = null,}) {
  return _then(_GHReleaseAsset(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,browserDownloadUrl: null == browserDownloadUrl ? _self.browserDownloadUrl : browserDownloadUrl // ignore: cast_nullable_to_non_nullable
as Uri,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
