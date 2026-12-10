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

 String get url; String get assetsUrl; String get uploadUrl; String get htmlUrl; int get id; GHUser get author; String get nodeId; String get tagName; String get targetCommitish; bool get draft; bool get prerelease; DateTime get createdAt; List<GHReleaseAsset> get assets; String? get name; bool? get immutable; DateTime? get updatedAt; DateTime? get publishedAt; String? get tarballUrl; String? get zipballUrl; String? get body; int? get mentionsCount;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHReleaseResponse&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.assetsUrl, _this.assetsUrl) || other.assetsUrl == _this.assetsUrl)&&(identical(other.uploadUrl, _this.uploadUrl) || other.uploadUrl == _this.uploadUrl)&&(identical(other.htmlUrl, _this.htmlUrl) || other.htmlUrl == _this.htmlUrl)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.nodeId, _this.nodeId) || other.nodeId == _this.nodeId)&&(identical(other.tagName, _this.tagName) || other.tagName == _this.tagName)&&(identical(other.targetCommitish, _this.targetCommitish) || other.targetCommitish == _this.targetCommitish)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.prerelease, _this.prerelease) || other.prerelease == _this.prerelease)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.assets, _this.assets)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.immutable, _this.immutable) || other.immutable == _this.immutable)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.tarballUrl, _this.tarballUrl) || other.tarballUrl == _this.tarballUrl)&&(identical(other.zipballUrl, _this.zipballUrl) || other.zipballUrl == _this.zipballUrl)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.mentionsCount, _this.mentionsCount) || other.mentionsCount == _this.mentionsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHReleaseResponse;
  return Object.hashAll([runtimeType,_this.url,_this.assetsUrl,_this.uploadUrl,_this.htmlUrl,_this.id,_this.author,_this.nodeId,_this.tagName,_this.targetCommitish,_this.draft,_this.prerelease,_this.createdAt,const DeepCollectionEquality().hash(_this.assets),_this.name,_this.immutable,_this.updatedAt,_this.publishedAt,_this.tarballUrl,_this.zipballUrl,_this.body,_this.mentionsCount]);
}

@override
String toString() {
  final _this = this as GHReleaseResponse;
  return 'GHReleaseResponse(url: ${_this.url}, assetsUrl: ${_this.assetsUrl}, uploadUrl: ${_this.uploadUrl}, htmlUrl: ${_this.htmlUrl}, id: ${_this.id}, author: ${_this.author}, nodeId: ${_this.nodeId}, tagName: ${_this.tagName}, targetCommitish: ${_this.targetCommitish}, draft: ${_this.draft}, prerelease: ${_this.prerelease}, createdAt: ${_this.createdAt}, assets: ${_this.assets}, name: ${_this.name}, immutable: ${_this.immutable}, updatedAt: ${_this.updatedAt}, publishedAt: ${_this.publishedAt}, tarballUrl: ${_this.tarballUrl}, zipballUrl: ${_this.zipballUrl}, body: ${_this.body}, mentionsCount: ${_this.mentionsCount})';
}


}

/// @nodoc
abstract mixin class $GHReleaseResponseCopyWith<$Res>  {
  factory $GHReleaseResponseCopyWith(GHReleaseResponse value, $Res Function(GHReleaseResponse) _then) = _$GHReleaseResponseCopyWithImpl;
@useResult
$Res call({
 String url, String assetsUrl, String uploadUrl, String htmlUrl, int id, GHUser author, String nodeId, String tagName, String targetCommitish, bool draft, bool prerelease, DateTime createdAt, List<GHReleaseAsset> assets, String? name, bool? immutable, DateTime? updatedAt, DateTime? publishedAt, String? tarballUrl, String? zipballUrl, String? body, int? mentionsCount
});


$GHUserCopyWith<$Res> get author;

}
/// @nodoc
class _$GHReleaseResponseCopyWithImpl<$Res>
    implements $GHReleaseResponseCopyWith<$Res> {
  _$GHReleaseResponseCopyWithImpl(this._self, this._then);

  final GHReleaseResponse _self;
  final $Res Function(GHReleaseResponse) _then;

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? assetsUrl = null,Object? uploadUrl = null,Object? htmlUrl = null,Object? id = null,Object? author = null,Object? nodeId = null,Object? tagName = null,Object? targetCommitish = null,Object? draft = null,Object? prerelease = null,Object? createdAt = null,Object? assets = null,Object? name = freezed,Object? immutable = freezed,Object? updatedAt = freezed,Object? publishedAt = freezed,Object? tarballUrl = freezed,Object? zipballUrl = freezed,Object? body = freezed,Object? mentionsCount = freezed,}) {
  return _then(GHReleaseResponse(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,assetsUrl: null == assetsUrl ? _self.assetsUrl : assetsUrl // ignore: cast_nullable_to_non_nullable
as String,uploadUrl: null == uploadUrl ? _self.uploadUrl : uploadUrl // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GHUser,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,targetCommitish: null == targetCommitish ? _self.targetCommitish : targetCommitish // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,prerelease: null == prerelease ? _self.prerelease : prerelease // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,assets: null == assets ? _self.assets : assets // ignore: cast_nullable_to_non_nullable
as List<GHReleaseAsset>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,immutable: freezed == immutable ? _self.immutable : immutable // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tarballUrl: freezed == tarballUrl ? _self.tarballUrl : tarballUrl // ignore: cast_nullable_to_non_nullable
as String?,zipballUrl: freezed == zipballUrl ? _self.zipballUrl : zipballUrl // ignore: cast_nullable_to_non_nullable
as String?,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,mentionsCount: freezed == mentionsCount ? _self.mentionsCount : mentionsCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GHUserCopyWith<$Res> get author {
  
  return $GHUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}



/// @nodoc

@JsonSerializable(fieldRename: .snake)
class _GHReleaseResponse implements GHReleaseResponse {
  const _GHReleaseResponse({required this.url, required this.assetsUrl, required this.uploadUrl, required this.htmlUrl, required this.id, required this.author, required this.nodeId, required this.tagName, required this.targetCommitish, required this.draft, required this.prerelease, required this.createdAt, required  List<GHReleaseAsset> assets, this.name, this.immutable, this.updatedAt, this.publishedAt, this.tarballUrl, this.zipballUrl, this.body, this.mentionsCount}): _assets = assets;
  factory _GHReleaseResponse.fromJson(Map<String, dynamic> json) => _$GHReleaseResponseFromJson(json);

@override final  String url;
@override final  String assetsUrl;
@override final  String uploadUrl;
@override final  String htmlUrl;
@override final  int id;
@override final  GHUser author;
@override final  String nodeId;
@override final  String tagName;
@override final  String targetCommitish;
@override final  bool draft;
@override final  bool prerelease;
@override final  DateTime createdAt;
 final  List<GHReleaseAsset> _assets;
@override List<GHReleaseAsset> get assets {
  if (_assets is EqualUnmodifiableListView) return _assets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assets);
}

@override final  String? name;
@override final  bool? immutable;
@override final  DateTime? updatedAt;
@override final  DateTime? publishedAt;
@override final  String? tarballUrl;
@override final  String? zipballUrl;
@override final  String? body;
@override final  int? mentionsCount;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHReleaseResponse&&(identical(other.url, url) || other.url == url)&&(identical(other.assetsUrl, assetsUrl) || other.assetsUrl == assetsUrl)&&(identical(other.uploadUrl, uploadUrl) || other.uploadUrl == uploadUrl)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.tagName, tagName) || other.tagName == tagName)&&(identical(other.targetCommitish, targetCommitish) || other.targetCommitish == targetCommitish)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.prerelease, prerelease) || other.prerelease == prerelease)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.assets, _assets)&&(identical(other.name, name) || other.name == name)&&(identical(other.immutable, immutable) || other.immutable == immutable)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.tarballUrl, tarballUrl) || other.tarballUrl == tarballUrl)&&(identical(other.zipballUrl, zipballUrl) || other.zipballUrl == zipballUrl)&&(identical(other.body, body) || other.body == body)&&(identical(other.mentionsCount, mentionsCount) || other.mentionsCount == mentionsCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,url,assetsUrl,uploadUrl,htmlUrl,id,author,nodeId,tagName,targetCommitish,draft,prerelease,createdAt,const DeepCollectionEquality().hash(_assets),name,immutable,updatedAt,publishedAt,tarballUrl,zipballUrl,body,mentionsCount]);
}

@override
String toString() {
    return 'GHReleaseResponse(url: $url, assetsUrl: $assetsUrl, uploadUrl: $uploadUrl, htmlUrl: $htmlUrl, id: $id, author: $author, nodeId: $nodeId, tagName: $tagName, targetCommitish: $targetCommitish, draft: $draft, prerelease: $prerelease, createdAt: $createdAt, assets: $assets, name: $name, immutable: $immutable, updatedAt: $updatedAt, publishedAt: $publishedAt, tarballUrl: $tarballUrl, zipballUrl: $zipballUrl, body: $body, mentionsCount: $mentionsCount)';
}


}

/// @nodoc
abstract mixin class _$GHReleaseResponseCopyWith<$Res> implements $GHReleaseResponseCopyWith<$Res> {
  factory _$GHReleaseResponseCopyWith(_GHReleaseResponse value, $Res Function(_GHReleaseResponse) _then) = __$GHReleaseResponseCopyWithImpl;
@override @useResult
$Res call({
 String url, String assetsUrl, String uploadUrl, String htmlUrl, int id, GHUser author, String nodeId, String tagName, String targetCommitish, bool draft, bool prerelease, DateTime createdAt, List<GHReleaseAsset> assets, String? name, bool? immutable, DateTime? updatedAt, DateTime? publishedAt, String? tarballUrl, String? zipballUrl, String? body, int? mentionsCount
});


@override $GHUserCopyWith<$Res> get author;

}
/// @nodoc
class __$GHReleaseResponseCopyWithImpl<$Res>
    implements _$GHReleaseResponseCopyWith<$Res> {
  __$GHReleaseResponseCopyWithImpl(this._self, this._then);

  final _GHReleaseResponse _self;
  final $Res Function(_GHReleaseResponse) _then;

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? assetsUrl = null,Object? uploadUrl = null,Object? htmlUrl = null,Object? id = null,Object? author = null,Object? nodeId = null,Object? tagName = null,Object? targetCommitish = null,Object? draft = null,Object? prerelease = null,Object? createdAt = null,Object? assets = null,Object? name = freezed,Object? immutable = freezed,Object? updatedAt = freezed,Object? publishedAt = freezed,Object? tarballUrl = freezed,Object? zipballUrl = freezed,Object? body = freezed,Object? mentionsCount = freezed,}) {
  return _then(_GHReleaseResponse(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,assetsUrl: null == assetsUrl ? _self.assetsUrl : assetsUrl // ignore: cast_nullable_to_non_nullable
as String,uploadUrl: null == uploadUrl ? _self.uploadUrl : uploadUrl // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GHUser,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,tagName: null == tagName ? _self.tagName : tagName // ignore: cast_nullable_to_non_nullable
as String,targetCommitish: null == targetCommitish ? _self.targetCommitish : targetCommitish // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as bool,prerelease: null == prerelease ? _self.prerelease : prerelease // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,assets: null == assets ? _self._assets : assets // ignore: cast_nullable_to_non_nullable
as List<GHReleaseAsset>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,immutable: freezed == immutable ? _self.immutable : immutable // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,publishedAt: freezed == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,tarballUrl: freezed == tarballUrl ? _self.tarballUrl : tarballUrl // ignore: cast_nullable_to_non_nullable
as String?,zipballUrl: freezed == zipballUrl ? _self.zipballUrl : zipballUrl // ignore: cast_nullable_to_non_nullable
as String?,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,mentionsCount: freezed == mentionsCount ? _self.mentionsCount : mentionsCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of GHReleaseResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GHUserCopyWith<$Res> get author {
  
  return $GHUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// @nodoc
mixin _$GHUser {

 String get login; int get id; String get nodeId; String get avatarUrl; String get url; String get htmlUrl; String get followersUrl; String get followingUrl; String get gistsUrl; String get starredUrl; String get subscriptionsUrl; String get organizationsUrl; String get reposUrl; String get eventsUrl; String get receivedEventsUrl; String get type; bool get siteAdmin; String? get gravatarId; String? get userViewType;
/// Create a copy of GHUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GHUserCopyWith<GHUser> get copyWith => _$GHUserCopyWithImpl<GHUser>(this as GHUser, _$identity);

  /// Serializes this GHUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GHUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHUser&&(identical(other.login, _this.login) || other.login == _this.login)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nodeId, _this.nodeId) || other.nodeId == _this.nodeId)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.htmlUrl, _this.htmlUrl) || other.htmlUrl == _this.htmlUrl)&&(identical(other.followersUrl, _this.followersUrl) || other.followersUrl == _this.followersUrl)&&(identical(other.followingUrl, _this.followingUrl) || other.followingUrl == _this.followingUrl)&&(identical(other.gistsUrl, _this.gistsUrl) || other.gistsUrl == _this.gistsUrl)&&(identical(other.starredUrl, _this.starredUrl) || other.starredUrl == _this.starredUrl)&&(identical(other.subscriptionsUrl, _this.subscriptionsUrl) || other.subscriptionsUrl == _this.subscriptionsUrl)&&(identical(other.organizationsUrl, _this.organizationsUrl) || other.organizationsUrl == _this.organizationsUrl)&&(identical(other.reposUrl, _this.reposUrl) || other.reposUrl == _this.reposUrl)&&(identical(other.eventsUrl, _this.eventsUrl) || other.eventsUrl == _this.eventsUrl)&&(identical(other.receivedEventsUrl, _this.receivedEventsUrl) || other.receivedEventsUrl == _this.receivedEventsUrl)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.siteAdmin, _this.siteAdmin) || other.siteAdmin == _this.siteAdmin)&&(identical(other.gravatarId, _this.gravatarId) || other.gravatarId == _this.gravatarId)&&(identical(other.userViewType, _this.userViewType) || other.userViewType == _this.userViewType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHUser;
  return Object.hashAll([runtimeType,_this.login,_this.id,_this.nodeId,_this.avatarUrl,_this.url,_this.htmlUrl,_this.followersUrl,_this.followingUrl,_this.gistsUrl,_this.starredUrl,_this.subscriptionsUrl,_this.organizationsUrl,_this.reposUrl,_this.eventsUrl,_this.receivedEventsUrl,_this.type,_this.siteAdmin,_this.gravatarId,_this.userViewType]);
}

@override
String toString() {
  final _this = this as GHUser;
  return 'GHUser(login: ${_this.login}, id: ${_this.id}, nodeId: ${_this.nodeId}, avatarUrl: ${_this.avatarUrl}, url: ${_this.url}, htmlUrl: ${_this.htmlUrl}, followersUrl: ${_this.followersUrl}, followingUrl: ${_this.followingUrl}, gistsUrl: ${_this.gistsUrl}, starredUrl: ${_this.starredUrl}, subscriptionsUrl: ${_this.subscriptionsUrl}, organizationsUrl: ${_this.organizationsUrl}, reposUrl: ${_this.reposUrl}, eventsUrl: ${_this.eventsUrl}, receivedEventsUrl: ${_this.receivedEventsUrl}, type: ${_this.type}, siteAdmin: ${_this.siteAdmin}, gravatarId: ${_this.gravatarId}, userViewType: ${_this.userViewType})';
}


}

/// @nodoc
abstract mixin class $GHUserCopyWith<$Res>  {
  factory $GHUserCopyWith(GHUser value, $Res Function(GHUser) _then) = _$GHUserCopyWithImpl;
@useResult
$Res call({
 String login, int id, String nodeId, String avatarUrl, String url, String htmlUrl, String followersUrl, String followingUrl, String gistsUrl, String starredUrl, String subscriptionsUrl, String organizationsUrl, String reposUrl, String eventsUrl, String receivedEventsUrl, String type, bool siteAdmin, String? gravatarId, String? userViewType
});




}
/// @nodoc
class _$GHUserCopyWithImpl<$Res>
    implements $GHUserCopyWith<$Res> {
  _$GHUserCopyWithImpl(this._self, this._then);

  final GHUser _self;
  final $Res Function(GHUser) _then;

/// Create a copy of GHUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? login = null,Object? id = null,Object? nodeId = null,Object? avatarUrl = null,Object? url = null,Object? htmlUrl = null,Object? followersUrl = null,Object? followingUrl = null,Object? gistsUrl = null,Object? starredUrl = null,Object? subscriptionsUrl = null,Object? organizationsUrl = null,Object? reposUrl = null,Object? eventsUrl = null,Object? receivedEventsUrl = null,Object? type = null,Object? siteAdmin = null,Object? gravatarId = freezed,Object? userViewType = freezed,}) {
  return _then(GHUser(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,followersUrl: null == followersUrl ? _self.followersUrl : followersUrl // ignore: cast_nullable_to_non_nullable
as String,followingUrl: null == followingUrl ? _self.followingUrl : followingUrl // ignore: cast_nullable_to_non_nullable
as String,gistsUrl: null == gistsUrl ? _self.gistsUrl : gistsUrl // ignore: cast_nullable_to_non_nullable
as String,starredUrl: null == starredUrl ? _self.starredUrl : starredUrl // ignore: cast_nullable_to_non_nullable
as String,subscriptionsUrl: null == subscriptionsUrl ? _self.subscriptionsUrl : subscriptionsUrl // ignore: cast_nullable_to_non_nullable
as String,organizationsUrl: null == organizationsUrl ? _self.organizationsUrl : organizationsUrl // ignore: cast_nullable_to_non_nullable
as String,reposUrl: null == reposUrl ? _self.reposUrl : reposUrl // ignore: cast_nullable_to_non_nullable
as String,eventsUrl: null == eventsUrl ? _self.eventsUrl : eventsUrl // ignore: cast_nullable_to_non_nullable
as String,receivedEventsUrl: null == receivedEventsUrl ? _self.receivedEventsUrl : receivedEventsUrl // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,siteAdmin: null == siteAdmin ? _self.siteAdmin : siteAdmin // ignore: cast_nullable_to_non_nullable
as bool,gravatarId: freezed == gravatarId ? _self.gravatarId : gravatarId // ignore: cast_nullable_to_non_nullable
as String?,userViewType: freezed == userViewType ? _self.userViewType : userViewType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _GHUser implements GHUser {
  const _GHUser({required this.login, required this.id, required this.nodeId, required this.avatarUrl, required this.url, required this.htmlUrl, required this.followersUrl, required this.followingUrl, required this.gistsUrl, required this.starredUrl, required this.subscriptionsUrl, required this.organizationsUrl, required this.reposUrl, required this.eventsUrl, required this.receivedEventsUrl, required this.type, required this.siteAdmin, this.gravatarId, this.userViewType});
  factory _GHUser.fromJson(Map<String, dynamic> json) => _$GHUserFromJson(json);

@override final  String login;
@override final  int id;
@override final  String nodeId;
@override final  String avatarUrl;
@override final  String url;
@override final  String htmlUrl;
@override final  String followersUrl;
@override final  String followingUrl;
@override final  String gistsUrl;
@override final  String starredUrl;
@override final  String subscriptionsUrl;
@override final  String organizationsUrl;
@override final  String reposUrl;
@override final  String eventsUrl;
@override final  String receivedEventsUrl;
@override final  String type;
@override final  bool siteAdmin;
@override final  String? gravatarId;
@override final  String? userViewType;

/// Create a copy of GHUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GHUserCopyWith<_GHUser> get copyWith => __$GHUserCopyWithImpl<_GHUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GHUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHUser&&(identical(other.login, login) || other.login == login)&&(identical(other.id, id) || other.id == id)&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.url, url) || other.url == url)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.followersUrl, followersUrl) || other.followersUrl == followersUrl)&&(identical(other.followingUrl, followingUrl) || other.followingUrl == followingUrl)&&(identical(other.gistsUrl, gistsUrl) || other.gistsUrl == gistsUrl)&&(identical(other.starredUrl, starredUrl) || other.starredUrl == starredUrl)&&(identical(other.subscriptionsUrl, subscriptionsUrl) || other.subscriptionsUrl == subscriptionsUrl)&&(identical(other.organizationsUrl, organizationsUrl) || other.organizationsUrl == organizationsUrl)&&(identical(other.reposUrl, reposUrl) || other.reposUrl == reposUrl)&&(identical(other.eventsUrl, eventsUrl) || other.eventsUrl == eventsUrl)&&(identical(other.receivedEventsUrl, receivedEventsUrl) || other.receivedEventsUrl == receivedEventsUrl)&&(identical(other.type, type) || other.type == type)&&(identical(other.siteAdmin, siteAdmin) || other.siteAdmin == siteAdmin)&&(identical(other.gravatarId, gravatarId) || other.gravatarId == gravatarId)&&(identical(other.userViewType, userViewType) || other.userViewType == userViewType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,login,id,nodeId,avatarUrl,url,htmlUrl,followersUrl,followingUrl,gistsUrl,starredUrl,subscriptionsUrl,organizationsUrl,reposUrl,eventsUrl,receivedEventsUrl,type,siteAdmin,gravatarId,userViewType]);
}

@override
String toString() {
    return 'GHUser(login: $login, id: $id, nodeId: $nodeId, avatarUrl: $avatarUrl, url: $url, htmlUrl: $htmlUrl, followersUrl: $followersUrl, followingUrl: $followingUrl, gistsUrl: $gistsUrl, starredUrl: $starredUrl, subscriptionsUrl: $subscriptionsUrl, organizationsUrl: $organizationsUrl, reposUrl: $reposUrl, eventsUrl: $eventsUrl, receivedEventsUrl: $receivedEventsUrl, type: $type, siteAdmin: $siteAdmin, gravatarId: $gravatarId, userViewType: $userViewType)';
}


}

/// @nodoc
abstract mixin class _$GHUserCopyWith<$Res> implements $GHUserCopyWith<$Res> {
  factory _$GHUserCopyWith(_GHUser value, $Res Function(_GHUser) _then) = __$GHUserCopyWithImpl;
@override @useResult
$Res call({
 String login, int id, String nodeId, String avatarUrl, String url, String htmlUrl, String followersUrl, String followingUrl, String gistsUrl, String starredUrl, String subscriptionsUrl, String organizationsUrl, String reposUrl, String eventsUrl, String receivedEventsUrl, String type, bool siteAdmin, String? gravatarId, String? userViewType
});




}
/// @nodoc
class __$GHUserCopyWithImpl<$Res>
    implements _$GHUserCopyWith<$Res> {
  __$GHUserCopyWithImpl(this._self, this._then);

  final _GHUser _self;
  final $Res Function(_GHUser) _then;

/// Create a copy of GHUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? login = null,Object? id = null,Object? nodeId = null,Object? avatarUrl = null,Object? url = null,Object? htmlUrl = null,Object? followersUrl = null,Object? followingUrl = null,Object? gistsUrl = null,Object? starredUrl = null,Object? subscriptionsUrl = null,Object? organizationsUrl = null,Object? reposUrl = null,Object? eventsUrl = null,Object? receivedEventsUrl = null,Object? type = null,Object? siteAdmin = null,Object? gravatarId = freezed,Object? userViewType = freezed,}) {
  return _then(_GHUser(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,followersUrl: null == followersUrl ? _self.followersUrl : followersUrl // ignore: cast_nullable_to_non_nullable
as String,followingUrl: null == followingUrl ? _self.followingUrl : followingUrl // ignore: cast_nullable_to_non_nullable
as String,gistsUrl: null == gistsUrl ? _self.gistsUrl : gistsUrl // ignore: cast_nullable_to_non_nullable
as String,starredUrl: null == starredUrl ? _self.starredUrl : starredUrl // ignore: cast_nullable_to_non_nullable
as String,subscriptionsUrl: null == subscriptionsUrl ? _self.subscriptionsUrl : subscriptionsUrl // ignore: cast_nullable_to_non_nullable
as String,organizationsUrl: null == organizationsUrl ? _self.organizationsUrl : organizationsUrl // ignore: cast_nullable_to_non_nullable
as String,reposUrl: null == reposUrl ? _self.reposUrl : reposUrl // ignore: cast_nullable_to_non_nullable
as String,eventsUrl: null == eventsUrl ? _self.eventsUrl : eventsUrl // ignore: cast_nullable_to_non_nullable
as String,receivedEventsUrl: null == receivedEventsUrl ? _self.receivedEventsUrl : receivedEventsUrl // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,siteAdmin: null == siteAdmin ? _self.siteAdmin : siteAdmin // ignore: cast_nullable_to_non_nullable
as bool,gravatarId: freezed == gravatarId ? _self.gravatarId : gravatarId // ignore: cast_nullable_to_non_nullable
as String?,userViewType: freezed == userViewType ? _self.userViewType : userViewType // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$GHReleaseAsset {

 String get url; int get id; String get nodeId; String get name; String get contentType; String get state; int get size; int get downloadCount; DateTime get createdAt; DateTime get updatedAt; String get browserDownloadUrl; String? get label; GHUser? get uploader; String? get digest;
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GHReleaseAsset&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nodeId, _this.nodeId) || other.nodeId == _this.nodeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.downloadCount, _this.downloadCount) || other.downloadCount == _this.downloadCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.browserDownloadUrl, _this.browserDownloadUrl) || other.browserDownloadUrl == _this.browserDownloadUrl)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.uploader, _this.uploader) || other.uploader == _this.uploader)&&(identical(other.digest, _this.digest) || other.digest == _this.digest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GHReleaseAsset;
  return Object.hash(runtimeType,_this.url,_this.id,_this.nodeId,_this.name,_this.contentType,_this.state,_this.size,_this.downloadCount,_this.createdAt,_this.updatedAt,_this.browserDownloadUrl,_this.label,_this.uploader,_this.digest);
}

@override
String toString() {
  final _this = this as GHReleaseAsset;
  return 'GHReleaseAsset(url: ${_this.url}, id: ${_this.id}, nodeId: ${_this.nodeId}, name: ${_this.name}, contentType: ${_this.contentType}, state: ${_this.state}, size: ${_this.size}, downloadCount: ${_this.downloadCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, browserDownloadUrl: ${_this.browserDownloadUrl}, label: ${_this.label}, uploader: ${_this.uploader}, digest: ${_this.digest})';
}


}

/// @nodoc
abstract mixin class $GHReleaseAssetCopyWith<$Res>  {
  factory $GHReleaseAssetCopyWith(GHReleaseAsset value, $Res Function(GHReleaseAsset) _then) = _$GHReleaseAssetCopyWithImpl;
@useResult
$Res call({
 String url, int id, String nodeId, String name, String contentType, String state, int size, int downloadCount, DateTime createdAt, DateTime updatedAt, String browserDownloadUrl, String? label, GHUser? uploader, String? digest
});


$GHUserCopyWith<$Res>? get uploader;

}
/// @nodoc
class _$GHReleaseAssetCopyWithImpl<$Res>
    implements $GHReleaseAssetCopyWith<$Res> {
  _$GHReleaseAssetCopyWithImpl(this._self, this._then);

  final GHReleaseAsset _self;
  final $Res Function(GHReleaseAsset) _then;

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? id = null,Object? nodeId = null,Object? name = null,Object? contentType = null,Object? state = null,Object? size = null,Object? downloadCount = null,Object? createdAt = null,Object? updatedAt = null,Object? browserDownloadUrl = null,Object? label = freezed,Object? uploader = freezed,Object? digest = freezed,}) {
  return _then(GHReleaseAsset(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,downloadCount: null == downloadCount ? _self.downloadCount : downloadCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,browserDownloadUrl: null == browserDownloadUrl ? _self.browserDownloadUrl : browserDownloadUrl // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,uploader: freezed == uploader ? _self.uploader : uploader // ignore: cast_nullable_to_non_nullable
as GHUser?,digest: freezed == digest ? _self.digest : digest // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GHUserCopyWith<$Res>? get uploader {
    if (_self.uploader == null) {
    return null;
  }

  return $GHUserCopyWith<$Res>(_self.uploader!, (value) {
    return _then(_self.copyWith(uploader: value));
  });
}
}



/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _GHReleaseAsset implements GHReleaseAsset {
  const _GHReleaseAsset({required this.url, required this.id, required this.nodeId, required this.name, required this.contentType, required this.state, required this.size, required this.downloadCount, required this.createdAt, required this.updatedAt, required this.browserDownloadUrl, this.label, this.uploader, this.digest});
  factory _GHReleaseAsset.fromJson(Map<String, dynamic> json) => _$GHReleaseAssetFromJson(json);

@override final  String url;
@override final  int id;
@override final  String nodeId;
@override final  String name;
@override final  String contentType;
@override final  String state;
@override final  int size;
@override final  int downloadCount;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String browserDownloadUrl;
@override final  String? label;
@override final  GHUser? uploader;
@override final  String? digest;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GHReleaseAsset&&(identical(other.url, url) || other.url == url)&&(identical(other.id, id) || other.id == id)&&(identical(other.nodeId, nodeId) || other.nodeId == nodeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.state, state) || other.state == state)&&(identical(other.size, size) || other.size == size)&&(identical(other.downloadCount, downloadCount) || other.downloadCount == downloadCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.browserDownloadUrl, browserDownloadUrl) || other.browserDownloadUrl == browserDownloadUrl)&&(identical(other.label, label) || other.label == label)&&(identical(other.uploader, uploader) || other.uploader == uploader)&&(identical(other.digest, digest) || other.digest == digest));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,url,id,nodeId,name,contentType,state,size,downloadCount,createdAt,updatedAt,browserDownloadUrl,label,uploader,digest);
}

@override
String toString() {
    return 'GHReleaseAsset(url: $url, id: $id, nodeId: $nodeId, name: $name, contentType: $contentType, state: $state, size: $size, downloadCount: $downloadCount, createdAt: $createdAt, updatedAt: $updatedAt, browserDownloadUrl: $browserDownloadUrl, label: $label, uploader: $uploader, digest: $digest)';
}


}

/// @nodoc
abstract mixin class _$GHReleaseAssetCopyWith<$Res> implements $GHReleaseAssetCopyWith<$Res> {
  factory _$GHReleaseAssetCopyWith(_GHReleaseAsset value, $Res Function(_GHReleaseAsset) _then) = __$GHReleaseAssetCopyWithImpl;
@override @useResult
$Res call({
 String url, int id, String nodeId, String name, String contentType, String state, int size, int downloadCount, DateTime createdAt, DateTime updatedAt, String browserDownloadUrl, String? label, GHUser? uploader, String? digest
});


@override $GHUserCopyWith<$Res>? get uploader;

}
/// @nodoc
class __$GHReleaseAssetCopyWithImpl<$Res>
    implements _$GHReleaseAssetCopyWith<$Res> {
  __$GHReleaseAssetCopyWithImpl(this._self, this._then);

  final _GHReleaseAsset _self;
  final $Res Function(_GHReleaseAsset) _then;

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? id = null,Object? nodeId = null,Object? name = null,Object? contentType = null,Object? state = null,Object? size = null,Object? downloadCount = null,Object? createdAt = null,Object? updatedAt = null,Object? browserDownloadUrl = null,Object? label = freezed,Object? uploader = freezed,Object? digest = freezed,}) {
  return _then(_GHReleaseAsset(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nodeId: null == nodeId ? _self.nodeId : nodeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,downloadCount: null == downloadCount ? _self.downloadCount : downloadCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,browserDownloadUrl: null == browserDownloadUrl ? _self.browserDownloadUrl : browserDownloadUrl // ignore: cast_nullable_to_non_nullable
as String,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,uploader: freezed == uploader ? _self.uploader : uploader // ignore: cast_nullable_to_non_nullable
as GHUser?,digest: freezed == digest ? _self.digest : digest // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GHReleaseAsset
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GHUserCopyWith<$Res>? get uploader {
    if (_self.uploader == null) {
    return null;
  }

  return $GHUserCopyWith<$Res>(_self.uploader!, (value) {
    return _then(_self.copyWith(uploader: value));
  });
}
}

// dart format on
