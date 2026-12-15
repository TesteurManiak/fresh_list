import 'package:freezed_annotation/freezed_annotation.dart';

part 'gh_release_response.freezed.dart';
part 'gh_release_response.g.dart';

@freezed
abstract class GHReleaseResponse with _$GHReleaseResponse {
  @JsonSerializable(fieldRename: .snake, explicitToJson: true)
  const factory({
    required Uri htmlUrl,
    required String tagName,
    @Default([]) List<GHReleaseAsset> assets,
  }) = _GHReleaseResponse;

  factory fromJson(Map<String, dynamic> json) =>
      _$GHReleaseResponseFromJson(json);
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
