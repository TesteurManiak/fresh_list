// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gh_release_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GHReleaseResponse _$GHReleaseResponseFromJson(Map<String, dynamic> json) =>
    _GHReleaseResponse(
      url: json['url'] as String,
      assetsUrl: json['assetsUrl'] as String,
      uploadUrl: json['uploadUrl'] as String,
      htmlUrl: json['htmlUrl'] as String,
      id: (json['id'] as num).toInt(),
      author: GHUser.fromJson(json['author'] as Map<String, dynamic>),
      nodeId: json['nodeId'] as String,
      tagName: json['tagName'] as String,
      targetCommitish: json['targetCommitish'] as String,
      draft: json['draft'] as bool,
      prerelease: json['prerelease'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      assets: (json['assets'] as List<dynamic>)
          .map((e) => GHReleaseAsset.fromJson(e as Map<String, dynamic>))
          .toList(),
      name: json['name'] as String?,
      immutable: json['immutable'] as bool?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      publishedAt: json['publishedAt'] == null
          ? null
          : DateTime.parse(json['publishedAt'] as String),
      tarballUrl: json['tarballUrl'] as String?,
      zipballUrl: json['zipballUrl'] as String?,
      body: json['body'] as String?,
      mentionsCount: (json['mentionsCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GHReleaseResponseToJson(_GHReleaseResponse instance) =>
    <String, dynamic>{
      'url': instance.url,
      'assetsUrl': instance.assetsUrl,
      'uploadUrl': instance.uploadUrl,
      'htmlUrl': instance.htmlUrl,
      'id': instance.id,
      'author': instance.author,
      'nodeId': instance.nodeId,
      'tagName': instance.tagName,
      'targetCommitish': instance.targetCommitish,
      'draft': instance.draft,
      'prerelease': instance.prerelease,
      'createdAt': instance.createdAt.toIso8601String(),
      'assets': instance.assets,
      'name': instance.name,
      'immutable': instance.immutable,
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'publishedAt': instance.publishedAt?.toIso8601String(),
      'tarballUrl': instance.tarballUrl,
      'zipballUrl': instance.zipballUrl,
      'body': instance.body,
      'mentionsCount': instance.mentionsCount,
    };

_GHUser _$GHUserFromJson(Map<String, dynamic> json) => _GHUser(
  login: json['login'] as String,
  id: (json['id'] as num).toInt(),
  nodeId: json['node_id'] as String,
  avatarUrl: json['avatar_url'] as String,
  url: json['url'] as String,
  htmlUrl: json['html_url'] as String,
  followersUrl: json['followers_url'] as String,
  followingUrl: json['following_url'] as String,
  gistsUrl: json['gists_url'] as String,
  starredUrl: json['starred_url'] as String,
  subscriptionsUrl: json['subscriptions_url'] as String,
  organizationsUrl: json['organizations_url'] as String,
  reposUrl: json['repos_url'] as String,
  eventsUrl: json['events_url'] as String,
  receivedEventsUrl: json['received_events_url'] as String,
  type: json['type'] as String,
  siteAdmin: json['site_admin'] as bool,
  gravatarId: json['gravatar_id'] as String?,
  userViewType: json['user_view_type'] as String?,
);

Map<String, dynamic> _$GHUserToJson(_GHUser instance) => <String, dynamic>{
  'login': instance.login,
  'id': instance.id,
  'node_id': instance.nodeId,
  'avatar_url': instance.avatarUrl,
  'url': instance.url,
  'html_url': instance.htmlUrl,
  'followers_url': instance.followersUrl,
  'following_url': instance.followingUrl,
  'gists_url': instance.gistsUrl,
  'starred_url': instance.starredUrl,
  'subscriptions_url': instance.subscriptionsUrl,
  'organizations_url': instance.organizationsUrl,
  'repos_url': instance.reposUrl,
  'events_url': instance.eventsUrl,
  'received_events_url': instance.receivedEventsUrl,
  'type': instance.type,
  'site_admin': instance.siteAdmin,
  'gravatar_id': instance.gravatarId,
  'user_view_type': instance.userViewType,
};

_GHReleaseAsset _$GHReleaseAssetFromJson(Map<String, dynamic> json) =>
    _GHReleaseAsset(
      url: json['url'] as String,
      id: (json['id'] as num).toInt(),
      nodeId: json['node_id'] as String,
      name: json['name'] as String,
      contentType: json['content_type'] as String,
      state: json['state'] as String,
      size: (json['size'] as num).toInt(),
      downloadCount: (json['download_count'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      browserDownloadUrl: json['browser_download_url'] as String,
      label: json['label'] as String?,
      uploader: json['uploader'] == null
          ? null
          : GHUser.fromJson(json['uploader'] as Map<String, dynamic>),
      digest: json['digest'] as String?,
    );

Map<String, dynamic> _$GHReleaseAssetToJson(_GHReleaseAsset instance) =>
    <String, dynamic>{
      'url': instance.url,
      'id': instance.id,
      'node_id': instance.nodeId,
      'name': instance.name,
      'content_type': instance.contentType,
      'state': instance.state,
      'size': instance.size,
      'download_count': instance.downloadCount,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
      'browser_download_url': instance.browserDownloadUrl,
      'label': instance.label,
      'uploader': instance.uploader,
      'digest': instance.digest,
    };
