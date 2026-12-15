// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gh_release_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GHReleaseResponse _$GHReleaseResponseFromJson(Map<String, dynamic> json) =>
    _GHReleaseResponse(
      htmlUrl: Uri.parse(json['html_url'] as String),
      tagName: json['tag_name'] as String,
      assets:
          (json['assets'] as List<dynamic>?)
              ?.map((e) => GHReleaseAsset.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$GHReleaseResponseToJson(_GHReleaseResponse instance) =>
    <String, dynamic>{
      'html_url': instance.htmlUrl.toString(),
      'tag_name': instance.tagName,
      'assets': instance.assets.map((e) => e.toJson()).toList(),
    };

_GHReleaseAsset _$GHReleaseAssetFromJson(Map<String, dynamic> json) =>
    _GHReleaseAsset(
      name: json['name'] as String,
      browserDownloadUrl: Uri.parse(json['browser_download_url'] as String),
      contentType: json['content_type'] as String,
      size: (json['size'] as num).toInt(),
    );

Map<String, dynamic> _$GHReleaseAssetToJson(_GHReleaseAsset instance) =>
    <String, dynamic>{
      'name': instance.name,
      'browser_download_url': instance.browserDownloadUrl.toString(),
      'content_type': instance.contentType,
      'size': instance.size,
    };
