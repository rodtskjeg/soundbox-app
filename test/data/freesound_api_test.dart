import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soundbox/data/freesound_api.dart';

void main() {
  test('sends the key in the header and reads the results', () async {
    late http.Request sent;
    final api = FreesoundApi(
      MockClient((request) async {
        sent = request;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'next': 'https://freesound.org/apiv2/search/?page=2',
              'results': [
                {
                  'id': 7,
                  'name': 'old_door creak.wav',
                  'username': 'Jörg',
                  'license': 'https://creativecommons.org/licenses/by/4.0/',
                  'duration': 3.21,
                  'url': 'https://freesound.org/s/7/',
                  'previews': {'preview-hq-mp3': 'https://cdn/x.mp3'},
                },
              ],
            }),
          ),
          200,
        );
      }),
    );
    final page = await api.search('door', key: 'k', length: SoundLength.short);

    expect(sent.headers['Authorization'], 'Token k');
    expect(sent.url.toString(), isNot(contains('token')));
    expect(sent.url.path, '/apiv2/search/');
    expect(sent.url.queryParameters['filter'], 'duration:[0 TO 5]');
    expect(page.hasMore, isTrue);
    final result = page.results.single;
    expect(result.name, 'old door creak');
    expect(result.creator, 'Jörg');
    expect(result.license, 'CC BY 4.0');
    expect(result.duration.inMilliseconds, 3210);
    expect(result.needsCredit, isTrue);
  });

  test('license names', () {
    String label(String s) => FreesoundResult.licenseLabel(s);
    expect(label('http://creativecommons.org/publicdomain/zero/1.0/'), 'CC0');
    expect(
      label('https://creativecommons.org/licenses/by-nc/3.0/'),
      'CC BY-NC 3.0',
    );
    expect(
      label('http://creativecommons.org/licenses/sampling+/1.0/'),
      'Sampling+ 1.0',
    );
  });

  test('explains what went wrong', () async {
    Future<FreesoundProblem> problem(MockClientHandler handler) async {
      try {
        await FreesoundApi(MockClient(handler)).search('x', key: 'k');
      } on FreesoundException catch (e) {
        return e.problem;
      }
      fail('expected an error');
    }

    http.Response status(int code) => http.Response('', code);
    expect(await problem((_) async => status(401)), FreesoundProblem.badKey);
    expect(
      await problem((_) async => status(429)),
      FreesoundProblem.tooManyRequests,
    );
    expect(await problem((_) async => status(500)), FreesoundProblem.server);
    expect(await problem((_) async => status(200)), FreesoundProblem.server);
    expect(
      await problem((_) => throw const SocketException('x')),
      FreesoundProblem.offline,
    );
  });
}
