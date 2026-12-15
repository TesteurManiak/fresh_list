import 'package:freezed_annotation/freezed_annotation.dart';

part 'gh_release_response.freezed.dart';
part 'gh_release_response.g.dart';

@freezed
abstract class GHReleaseResponse with _$GHReleaseResponse {
  const new _();

  @JsonSerializable(fieldRename: .snake, explicitToJson: true)
  const factory({
    required Uri htmlUrl,
    required String tagName,
    @Default([]) List<GHReleaseAsset> assets,
  }) = _GHReleaseResponse;

  factory fromJson(Map<String, dynamic> json) =>
      _$GHReleaseResponseFromJson(json);

  /// Returns the `.apk` release asset if present.
  GHReleaseAsset? get apkAsset {
    for (final asset in assets) {
      if (asset.name.toLowerCase().endsWith('.apk')) return asset;
    }
    return null;
  }
}

@freezed
abstract class GHReleaseAsset with _$GHReleaseAsset {
  @JsonSerializable(fieldRename: .snake)
  const factory({
    required String name,
    required Uri browserDownloadUrl,
    required String contentType,
    required int size,
  }) = _GHReleaseAsset;

  factory fromJson(Map<String, dynamic> json) => _$GHReleaseAssetFromJson(json);
}
