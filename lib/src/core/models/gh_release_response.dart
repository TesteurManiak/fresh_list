import 'package:freezed_annotation/freezed_annotation.dart';

part 'gh_release_response.freezed.dart';
part 'gh_release_response.g.dart';

@freezed
abstract class GHReleaseResponse with _$GHReleaseResponse {
  @JsonSerializable(fieldRename: .snake)
  const factory({
    required String url,
    required String assetsUrl,
    required String uploadUrl,
    required String htmlUrl,
    required int id,
    required GHUser author,
    required String nodeId,
    required String tagName,
    required String targetCommitish,
    required bool draft,
    required bool prerelease,
    required DateTime createdAt,
    required List<GHReleaseAsset> assets,
    String? name,
    bool? immutable,
    DateTime? updatedAt,
    DateTime? publishedAt,
    String? tarballUrl,
    String? zipballUrl,
    String? body,
    int? mentionsCount,
  }) = _GHReleaseResponse;

  factory fromJson(Map<String, dynamic> json) =>
      _$GHReleaseResponseFromJson(json);
}

@freezed
abstract class GHUser with _$GHUser {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory({
    required String login,
    required int id,
    required String nodeId,
    required String avatarUrl,
    required String url,
    required String htmlUrl,
    required String followersUrl,
    required String followingUrl,
    required String gistsUrl,
    required String starredUrl,
    required String subscriptionsUrl,
    required String organizationsUrl,
    required String reposUrl,
    required String eventsUrl,
    required String receivedEventsUrl,
    required String type,
    required bool siteAdmin,
    String? gravatarId,
    String? userViewType,
  }) = _GHUser;

  factory fromJson(Map<String, dynamic> json) => _$GHUserFromJson(json);
}

@freezed
abstract class GHReleaseAsset with _$GHReleaseAsset {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory({
    required String url,
    required int id,
    required String nodeId,
    required String name,
    required String contentType,
    required String state,
    required int size,
    required int downloadCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String browserDownloadUrl,
    String? label,
    GHUser? uploader,
    String? digest,
  }) = _GHReleaseAsset;

  factory fromJson(Map<String, dynamic> json) => _$GHReleaseAssetFromJson(json);
}
