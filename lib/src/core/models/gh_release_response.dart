import 'package:freezed_annotation/freezed_annotation.dart';

part 'gh_release_response.freezed.dart';
part 'gh_release_response.g.dart';

@freezed
abstract class GHReleaseResponse with _$GHReleaseResponse {
  @JsonSerializable(fieldRename: .snake)
  const factory({required String htmlUrl, required String tagName}) =
      _GHReleaseResponse;

  factory fromJson(Map<String, dynamic> json) =>
      _$GHReleaseResponseFromJson(json);
}
