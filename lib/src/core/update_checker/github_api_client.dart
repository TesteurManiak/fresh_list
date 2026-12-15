import 'dart:async';
import 'dart:io' as io;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fresh_list/gen/version.dart';
import 'package:fresh_list/src/core/constants/consts.dart';
import 'package:fresh_list/src/core/extensions/http_response_extensions.dart';
import 'package:fresh_list/src/core/extensions/nullable_extensions.dart';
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
      io.HttpHeaders.acceptHeader: 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2026-03-10',
      io.HttpHeaders.userAgentHeader: '${AppConstants.appName}/$currentVersion',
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

    final decoded = response.jsonBody()?.let(GHReleaseResponse.fromJson);
    if (decoded == null) return const UpdateCheckFailed();

    final latest = Version.tryParse(decoded.tagName);
    final current = Version.tryParse(currentVersion);
    if (latest == null || current == null) return const UpdateCheckFailed();

    if (latest > current) {
      final downloadUrl =
          decoded.apkAsset?.browserDownloadUrl ?? decoded.htmlUrl;
      return UpdateAvailable(downloadUrl);
    }

    return const UpToDate();
  }

  void close() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}

sealed class const UpdateCheckResult();
final class const UpdateAvailable(final Uri downloadUrl)
    extends UpdateCheckResult;
final class const UpToDate() extends UpdateCheckResult;
final class const UpdateCheckFailed() extends UpdateCheckResult;
