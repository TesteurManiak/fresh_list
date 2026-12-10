import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/gen/version.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/extensions/http_response_extensions.dart';
import 'package:fresh_list/src/core/extensions/map_extensions.dart';
import 'package:fresh_list/src/core/models/gh_release_response.dart';
import 'package:fresh_list/src/core/update_checker/version.dart';
import 'package:http/http.dart' as http;

final gitHubApiClientProvider = Provider<GitHubApiClient>((ref) {
  final client = GitHubApiClient();
  ref.onDispose(client.close);
  return client;
});

class GitHubApiClient({
  http.Client? httpClient,
  final String currentVersion = packageVersion,
}) {
  final _httpClient = httpClient ?? http.Client();
  final _ownsClient = httpClient == null;

  static final baseUri = Uri.https(
    'api.github.com',
    '/repos/TesteurManiak/fresh_list',
  );

  static const _timeout = Duration(seconds: 10);

  Map<String, String> _buildHeader() {
    return {
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      'User-Agent': '${AppConstants.appName}/$currentVersion',
    };
  }

  /// Queries the latest GitHub release and compares its version against
  /// [currentVersion].
  Future<UpdateCheckResult> checkForUpdate() async {
    final uri = baseUri.replace(
      pathSegments: [...baseUri.pathSegments, 'releases', 'latest'],
    );

    final http.Response response;
    try {
      response = await _httpClient
          .get(uri, headers: _buildHeader())
          .timeout(_timeout);
    } on Exception {
      return const UpdateCheckFailed();
    }

    if (!response.isSuccessful) return const UpdateCheckFailed();

    final decoded = response.jsonBody()?.decode(GHReleaseResponse.fromJson);
    if (decoded == null) return const UpdateCheckFailed();

    final latest = Version.tryParse(decoded.tagName);
    final current = Version.tryParse(currentVersion);
    if (latest == null || current == null) return const UpdateCheckFailed();

    if (latest > current) return UpdateAvailable(releaseUrl: decoded.htmlUrl);

    return const UpToDate();
  }

  void close() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}

sealed class const UpdateCheckResult();

final class const UpdateAvailable({required final String releaseUrl})
    extends UpdateCheckResult;

final class const UpToDate() extends UpdateCheckResult;

final class const UpdateCheckFailed() extends UpdateCheckResult;
