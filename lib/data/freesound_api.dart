import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

enum FreesoundProblem { offline, badKey, tooManyRequests, server }

class FreesoundException implements Exception {
  const FreesoundException(this.problem);

  final FreesoundProblem problem;

  @override
  String toString() => 'FreesoundException($problem)';
}

enum SoundLength {
  any(null),
  short('duration:[0 TO 5]'),
  long('duration:[30 TO *]');

  const SoundLength(this.filter);

  final String? filter;
}

class FreesoundResult {
  const FreesoundResult({
    required this.id,
    required this.name,
    required this.creator,
    required this.license,
    required this.duration,
    required this.previewUrl,
    required this.pageUrl,
  });

  factory FreesoundResult.fromJson(Map<String, dynamic> json) {
    final previews = json['previews'] as Map<String, dynamic>;
    return FreesoundResult(
      id: json['id'] as int,
      name: cleanName(json['name'] as String),
      creator: json['username'] as String,
      license: licenseLabel(json['license'] as String),
      duration: Duration(
        milliseconds: ((json['duration'] as num) * 1000).round(),
      ),
      previewUrl: Uri.parse(previews['preview-hq-mp3'] as String),
      pageUrl: json['url'] as String,
    );
  }

  final int id;
  final String name;
  final String creator;
  final String license;
  final Duration duration;
  final Uri previewUrl;
  final String pageUrl;

  bool get needsCredit => license != 'CC0';

  /// Many uploads are still called something like `old_door-creak.wav`.
  static String cleanName(String name) {
    final clean = name
        .replaceFirst(
          RegExp(r'\.(wav|mp3|ogg|flac|aiff?|m4a)$', caseSensitive: false),
          '',
        )
        .replaceAll(RegExp(r'[_\s]+'), ' ')
        .trim();
    return clean.isEmpty ? name : clean;
  }

  /// `https://creativecommons.org/licenses/by/4.0/` becomes `CC BY 4.0`.
  static String licenseLabel(String url) {
    if (url.contains('publicdomain/zero')) return 'CC0';
    final match = RegExp(r'licenses/([a-z+-]+)/([\d.]+)').firstMatch(url);
    if (match == null) return url;
    final kind = match.group(1)!;
    if (kind.startsWith('sampling')) return 'Sampling+ ${match.group(2)}';
    return 'CC ${kind.toUpperCase()} ${match.group(2)}';
  }
}

class FreesoundPage {
  const FreesoundPage(this.results, {required this.hasMore});

  final List<FreesoundResult> results;
  final bool hasMore;
}

/// Freesound's official search API. Every person uses their own free key.
class FreesoundApi {
  FreesoundApi(this._client);

  final http.Client _client;

  Future<FreesoundPage> search(
    String query, {
    required String key,
    SoundLength length = SoundLength.any,
    int page = 1,
  }) async {
    final uri = Uri.https('freesound.org', '/apiv2/search/', {
      'query': query,
      'fields': 'id,name,username,license,duration,previews,url',
      'page': '$page',
      'page_size': '20',
      'filter': ?length.filter,
    });
    final http.Response response;
    try {
      response = await _client
          // In the header, so the key does not end up in logged addresses.
          .get(uri, headers: {'Authorization': 'Token $key'})
          .timeout(const Duration(seconds: 15));
    } on SocketException {
      throw const FreesoundException(FreesoundProblem.offline);
    } on http.ClientException {
      throw const FreesoundException(FreesoundProblem.offline);
    } on TimeoutException {
      throw const FreesoundException(FreesoundProblem.offline);
    }
    switch (response.statusCode) {
      case 200:
        break;
      case 401 || 403:
        throw const FreesoundException(FreesoundProblem.badKey);
      case 429:
        throw const FreesoundException(FreesoundProblem.tooManyRequests);
      default:
        throw const FreesoundException(FreesoundProblem.server);
    }
    try {
      final json =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      return FreesoundPage([
        for (final item in json['results'] as List)
          FreesoundResult.fromJson(item as Map<String, dynamic>),
      ], hasMore: json['next'] != null);
    } on Object {
      throw const FreesoundException(FreesoundProblem.server);
    }
  }
}
