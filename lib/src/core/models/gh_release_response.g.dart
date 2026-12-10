// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gh_release_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GHReleaseResponse _$GHReleaseResponseFromJson(Map<String, dynamic> json) =>
    _GHReleaseResponse(
      htmlUrl: json['html_url'] as String,
      tagName: json['tag_name'] as String,
    );

Map<String, dynamic> _$GHReleaseResponseToJson(_GHReleaseResponse instance) =>
    <String, dynamic>{
      'html_url': instance.htmlUrl,
      'tag_name': instance.tagName,
    };
