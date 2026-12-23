import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soundbox/data/link_importer.dart';

void main() {
  late Directory temp;
  setUp(() async => temp = await Directory.systemTemp.createTemp('links'));
  tearDown(() => temp.delete(recursive: true));

  LinkImporter importer(MockClientHandler handler, {int max = 1000}) =>
      LinkImporter(MockClient(handler), () async => temp, maxBytes: max);

  http.Response audio(List<int> bytes, [String type = 'audio/mpeg']) =>
      http.Response.bytes(bytes, 200, headers: {'content-type': type});

  Matcher fails(LinkProblem problem) => throwsA(
    isA<LinkException>().having((e) => e.problem, 'problem', problem),
  );

  test('accepts links and refuses everything else', () {
    expect(
      LinkImporter.parse(' http://a.com/x.mp3 ').toString(),
      'http://a.com/x.mp3',
    );
    expect(
      LinkImporter.parse('www.myinstants.com/en/instant/boo/')!.host,
      'www.myinstants.com',
    );
    for (final bad in ['', 'thunder', 'ftp://a.com/x', 'two words.mp3']) {
      expect(LinkImporter.parse(bad), isNull, reason: bad);
    }
  });

  test('suggests a readable name', () {
    expect(
      LinkImporter.suggestName(Uri.parse('https://a.com/big_thunder-clap.mp3')),
      'Big thunder clap',
    );
    expect(LinkImporter.suggestName(Uri.parse('https://a.com')), '');
  });

  test('downloads a sound and reports progress', () async {
    final progress = <double?>[];
    final file = await importer(
      (_) async => audio([1, 2, 3]),
    ).download(Uri.parse('https://a.com/file?id=1'), onProgress: progress.add);
    expect(await file.readAsBytes(), [1, 2, 3]);
    expect(file.path, endsWith('.mp3'));
    expect(progress.last, 1);
  });

  test('refuses web pages, missing files and huge files', () async {
    final uri = Uri.parse('https://a.com/x.mp3');
    await expectLater(
      importer((_) async => audio([1], 'text/html')).download(uri),
      fails(LinkProblem.notAudio),
    );
    await expectLater(
      importer((_) async => http.Response('', 404)).download(uri),
      fails(LinkProblem.notFound),
    );
    await expectLater(
      importer((_) async => audio(List.filled(20, 0)), max: 10).download(uri),
      fails(LinkProblem.tooLarge),
    );
    await expectLater(
      importer((_) => throw const SocketException('x')).download(uri),
      fails(LinkProblem.offline),
    );
    expect(temp.listSync(), isEmpty);
  });

  test('cancelling does not wait for a slow server', () async {
    final cancel = CancelToken();
    final download = importer(
      (_) => Completer<http.Response>().future,
    ).download(Uri.parse('https://a.com/x.mp3'), cancel: cancel);
    final expectation = expectLater(download, fails(LinkProblem.cancelled));
    cancel.cancel();
    await expectation.timeout(const Duration(seconds: 1));
  });

  test('a cancelled download leaves nothing behind', () async {
    final cancel = CancelToken();
    final body = StreamController<List<int>>();
    final client = MockClient.streaming(
      (_, _) async => http.StreamedResponse(
        body.stream,
        200,
        headers: {'content-type': 'audio/mpeg'},
      ),
    );
    final download = LinkImporter(
      client,
      () async => temp,
    ).download(Uri.parse('https://a.com/x.mp3'), cancel: cancel);
    final expectation = expectLater(download, fails(LinkProblem.cancelled));
    body.add([1]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    cancel.cancel();
    await expectation;
    expect(temp.listSync(), isEmpty);
    await body.close();
  });

  test('finds the sound on the pasted myinstants page', () async {
    final asked = <String>[];
    final file = await importer((request) async {
      asked.add(request.url.toString());
      return request.url.path.endsWith('.mp3')
          ? audio([9])
          : http.Response(
              "<button onclick=\"play('/media/sounds/boo_2.mp3', 'x')\">",
              200,
            );
    }).download(Uri.parse('https://www.myinstants.com/en/instant/boo-123/'));
    expect(await file.readAsBytes(), [9]);
    expect(asked, [
      'https://www.myinstants.com/en/instant/boo-123/',
      'https://www.myinstants.com/media/sounds/boo_2.mp3',
    ]);
  });
}
