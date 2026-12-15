// Ignored to avoid having failing tests due to redundant argument values.
// ignore_for_file: avoid_redundant_argument_values

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fresh_list/src/core/update_checker/github_api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('GitHubApiClient.checkForUpdate', () {
    const htmlUrl =
        'https://github.com/TesteurManiak/fresh_list/releases/v2.5.0';
    const apkDownloadUrl =
        'https://github.com/TesteurManiak/fresh_list/releases/download/v2.5.0/freshlist-2.5.0.apk';

    test(
      'returns APK browserDownloadUrl when an .apk asset is present',
      () async {
        final client = GitHubApiClient(
          currentVersion: '2.4.0+9',
          httpClient: MockClient((_) async {
            return http.Response(
              jsonEncode({
                'html_url': htmlUrl,
                'tag_name': 'v2.5.0+10',
                'assets': [
                  {
                    'name': 'checksums.txt',
                    'browser_download_url': 'https://github.com/TesteurManiak/fresh_list/releases/download/v2.5.0/checksums.txt',
                    'content_type': 'text/plain',
                    'size': 128,
                  },
                  {
                    'name': 'freshlist-2.5.0.apk',
                    'browser_download_url': apkDownloadUrl,
                    'content_type': 'application/vnd.android.package-archive',
                    'size': 12345678,
                  },
                ],
              }),
              200,
            );
          }),
        );

        final result = await client.checkForUpdate();

        expect(
          result,
          isA<UpdateAvailable>().having(
            (r) => r.downloadUrl,
            'downloadUrl',
            Uri.parse(apkDownloadUrl),
          ),
        );
      },
    );

    test('falls back to htmlUrl when no .apk asset is present', () async {
      final client = GitHubApiClient(
        currentVersion: '2.4.0+9',
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'html_url': htmlUrl,
              'tag_name': 'v2.5.0+10',
              'assets': <Map<String, dynamic>>[],
            }),
            200,
          );
        }),
      );

      final result = await client.checkForUpdate();

      expect(
        result,
        isA<UpdateAvailable>().having(
          (r) => r.downloadUrl,
          'downloadUrl',
          Uri.parse(htmlUrl),
        ),
      );
    });

    test('returns UpToDate when latest version is not newer', () async {
      final client = GitHubApiClient(
        currentVersion: '2.5.0+10',
        httpClient: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'html_url': htmlUrl,
              'tag_name': 'v2.5.0+10',
              'assets': <Map<String, dynamic>>[],
            }),
            200,
          );
        }),
      );

      final result = await client.checkForUpdate();

      expect(result, isA<UpToDate>());
    });

    test('returns UpdateCheckFailed on non-2xx response', () async {
      final client = GitHubApiClient(
        httpClient: MockClient((_) async => http.Response('error', 500)),
      );

      final result = await client.checkForUpdate();

      expect(result, isA<UpdateCheckFailed>());
    });
  });
}
