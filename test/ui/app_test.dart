import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soundbox/app.dart';
import 'package:soundbox/data/database.dart';
import 'package:soundbox/data/freesound_api.dart';
import 'package:soundbox/data/link_importer.dart';
import 'package:soundbox/data/media_store.dart';
import 'package:soundbox/data/pickers.dart';
import 'package:soundbox/data/sound_repository.dart';
import 'package:soundbox/state/settings.dart';
import 'package:soundbox/ui/pad_icons.dart';
import 'package:soundbox/ui/widgets/pad_tile.dart';
import 'package:soundbox/ui/widgets/photo_cropper.dart';

import '../fakes.dart';

class FakePickers extends Pickers {
  FakePickers() : super(() async => Directory.systemTemp);

  File? nextAudio;
  File? nextPhoto;

  @override
  Future<File?> audio() async => nextAudio;

  @override
  Future<File?> photo() async => nextPhoto;
}

void main() {
  late Directory temp;
  late AppDatabase db;
  late SoundRepository repository;
  late FakeAudioEngine engine;
  late FakePickers pickers;
  late MemoryKeyStore keys;
  late MockClientHandler web;
  late List<bool> screenOn;

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    // Real fonts, so overflow checks mean something.
    for (final (family, files) in const [
      (
        'Alegreya Sans',
        [
          'AlegreyaSans-Medium.ttf',
          'AlegreyaSans-Bold.ttf',
          'AlegreyaSans-ExtraBold.ttf',
        ],
      ),
      ('Grenze Gotisch', ['GrenzeGotisch.ttf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/fonts/$file').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }
  });

  setUp(() {
    temp = Directory.systemTemp.createTempSync('soundbox_ui');
    db = AppDatabase(NativeDatabase.memory());
    repository = SoundRepository(db, MediaStore(Directory('${temp.path}/m')));
    engine = FakeAudioEngine();
    pickers = FakePickers();
    keys = MemoryKeyStore();
    screenOn = [];
    web = (_) async => http.Response('', 404);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'SoundBox',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  tearDown(() => temp.deleteSync(recursive: true));

  NewSound newSound(String name) {
    final file = File('${temp.path}/$name.mp3')..writeAsStringSync(name);
    return NewSound(name: name, file: file, source: SoundSource.file);
  }

  Future<void> settle(WidgetTester tester) async {
    // Database and file work happens outside the test's fake clock.
    for (var i = 0; i < 9; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final settings = (await tester.runAsync(
      () async => Settings.load(await SharedPreferences.getInstance(), keys),
    ))!;
    final client = MockClient((request) => web(request));
    await tester.pumpWidget(
      SoundBoxApp(
        repository: repository,
        engine: engine,
        settings: settings,
        links: LinkImporter(client, () async => temp),
        freesound: FreesoundApi(client),
        pickers: pickers,
        keepScreenOn: screenOn.add,
      ),
    );
    await settle(tester);
  }

  /// Closes everything, so no timer outlives the test.
  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    // Not awaited: it only finishes while the test's clock moves.
    unawaited(db.close());
    await settle(tester);
  }

  Future<int> seed(WidgetTester tester, {bool full = false}) async =>
      (await tester.runAsync(() async {
        final id = await repository.createCollection(
          'The Sunken Keep',
          const CoverChoice.scene('keep'),
        );
        final names = full
            ? List.generate(16, (i) => i == 1 ? 'Dungeon drip' : 'Sound $i')
            : ['Rain', 'Door creak'];
        for (final (slot, name) in names.indexed) {
          await repository.addPad(
            collectionId: id,
            slot: slot,
            sound: newSound(name),
            color: PadColor.values[slot % 4],
            icon: suggestPadIcon(name),
            loop: slot == 0,
          );
        }
        return id;
      }))!;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  /// The back button of the page on top.
  Finder back() => find
      .byWidgetPredicate(
        (w) =>
            (w is IconButton && w.tooltip == 'Back') ||
            (w is Semantics && w.properties.label == 'Back'),
      )
      .last;

  testWidgets('from first start to a playing pad', (tester) async {
    await start(tester);
    expect(find.text('Make your first collection'), findsOneWidget);

    await tap(tester, find.text('New collection'));
    await tap(tester, find.text('Create collection'));
    expect(find.text('Give your collection a name.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Tavern nights');
    await tap(tester, find.text('Create collection'));

    expect(find.text('No sounds yet'), findsOneWidget);
    expect(find.byType(EmptyPadFace), findsNWidgets(16));

    pickers.nextAudio = File('${temp.path}/door_creak.mp3')
      ..writeAsStringSync('x');
    await tap(tester, find.byType(EmptyPadFace).first);
    await tap(tester, find.text('Choose a file'));
    expect(find.text('Door creak'), findsOneWidget);

    await tap(tester, find.text('Door creak'));
    expect(engine.voices, hasLength(1));
    expect(find.text('1 sound playing'), findsOneWidget);

    await tap(tester, find.text('Stop all'));
    expect(engine.voices, isEmpty);
    expect(screenOn, [true, false]);
    expect(find.text('1 sound playing'), findsNothing);
    await stop(tester);
  });

  testWidgets('a loop gets a slider and keeps playing on the way back', (
    tester,
  ) async {
    await seed(tester);
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.text('Rain'));
    await tap(tester, find.text('Door creak'));
    expect(find.text('2 sounds playing'), findsOneWidget);

    await tester.drag(find.byType(Slider), const Offset(-60, 0));
    await settle(tester);
    expect(engine.voices.values.first.volume, lessThan(0.8));
    final saved = await tester.runAsync(() => repository.watchPads(1).first);
    expect(saved!.first.pad.volume, engine.voices.values.first.volume);

    await tap(tester, back());
    expect(find.text('2 sounds playing'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('changing, moving and removing pads', (tester) async {
    final id = await seed(tester);
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.bySemanticsLabel('Edit'));

    await tap(tester, find.text('Rain'));
    await tester.enterText(find.byType(TextField), 'Storm');
    await tap(tester, find.text('Play once'));
    await tap(tester, find.bySemanticsLabel('Purple'));
    await tap(tester, find.text('Save pad'));
    var pads = (await tester.runAsync(() => repository.watchPads(id).first))!;
    expect(pads.first.pad.label, 'Storm');
    expect(pads.first.pad.loop, isFalse);
    expect(pads.first.pad.color, PadColor.purple);

    final drag = await tester.startGesture(
      tester.getCenter(find.text('Storm')),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await drag.moveTo(tester.getCenter(find.byType(EmptyPadFace).last));
    await tester.pump();
    await drag.up();
    await settle(tester);
    pads = (await tester.runAsync(() => repository.watchPads(id).first))!;
    expect(
      {for (final p in pads) p.pad.label: p.pad.slot},
      {'Door creak': 1, 'Storm': 15},
    );

    await tap(tester, find.bySemanticsLabel('Remove Storm'));
    await tap(tester, find.text('Remove sound'));
    expect(find.text('Storm'), findsNothing);
    await stop(tester);
  });

  testWidgets('going back while a key is checked closes only one screen', (
    tester,
  ) async {
    await seed(tester);
    final answer = Completer<http.Response>();
    web = (_) => answer.future;
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.byType(EmptyPadFace).first);
    await tap(tester, find.text('Search Freesound'));
    await tester.enterText(find.byType(TextField), 'key');
    await tester.tap(find.text('Save key'));
    await tester.pump();
    await tester.tap(back());
    await tester.pump(const Duration(milliseconds: 20));
    answer.complete(http.Response('{"next":null,"results":[]}', 200));
    await settle(tester);
    expect(find.text('Rain'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a tall photo can be moved and saved from a scrolled page', (
    tester,
  ) async {
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      paths,
      (_) async => temp.path,
    );
    // Red at the top, blue below.
    pickers.nextPhoto = await tester.runAsync(() async {
      final recorder = PictureRecorder();
      Canvas(recorder)
        ..drawColor(const Color(0xFF0000FF), BlendMode.src)
        ..drawRect(
          const Rect.fromLTWH(0, 0, 300, 100),
          Paint()..color = const Color(0xFFFF0000),
        );
      final image = await recorder.endRecording().toImage(300, 600);
      final bytes = await image.toByteData(format: ImageByteFormat.png);
      return File('${temp.path}/tall.png')
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    await start(tester, size: const Size(844, 390));
    await tap(tester, find.text('New collection'));
    final page = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byType(TextField),
      80,
      scrollable: page,
    );
    await tester.enterText(find.byType(TextField), 'Tower');
    await tester.scrollUntilVisible(find.text('Photo'), 80, scrollable: page);
    await tap(tester, find.text('Photo'));
    await tap(tester, find.text('Choose a photo'));
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await settle(tester);
    await tester.drag(find.byType(PhotoCropper), const Offset(0, 800));
    await tester.pump();
    final position = tester.state<ScrollableState>(page).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
    expect(find.byType(PhotoCropper), findsNothing);
    await settle(tester);
    await tap(tester, find.text('Create collection'));
    await settle(tester);
    await settle(tester);
    expect(find.text('No sounds yet'), findsOneWidget);
    final saved = (await tester.runAsync(() async {
      final collection = (await repository.watchCollection(1).first)!;
      final file = repository.media.resolve(collection.coverValue);
      final image = await decodeImageFromList(file.readAsBytesSync());
      final pixels = (await image.toByteData())!;
      return pixels.getUint32(0);
    }))!;
    expect(saved, 0xFF0000FF, reason: 'the red top was moved into view');
    await stop(tester);
  });

  testWidgets('deleting a collection asks first', (tester) async {
    await seed(tester);
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.bySemanticsLabel('Edit'));
    await tap(tester, find.text('Delete collection'));
    expect(find.textContaining('This removes its 2 pads'), findsOneWidget);
    await tap(tester, find.text('Keep it'));
    await tap(tester, find.text('Delete collection'));
    await tap(tester, find.text('Delete collection').last);
    expect(find.text('Make your first collection'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a missing file can be chosen again', (tester) async {
    await seed(tester);
    engine.broken.add('.mp3');
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    expect(find.byIcon(Icons.warning_amber_rounded), findsNWidgets(2));
    await tap(tester, find.text('Rain'));
    expect(find.text('Rain can’t play'), findsOneWidget);

    pickers.nextAudio = File('${temp.path}/new.wav')..writeAsStringSync('x');
    await tap(tester, find.text('Choose file'));
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    await stop(tester);
  });

  testWidgets('a wrong link explains itself, a good one lands on the pad', (
    tester,
  ) async {
    await seed(tester);
    web = (request) async => request.url.path.endsWith('.mp3')
        ? http.Response.bytes(
            [1, 2],
            200,
            headers: {'content-type': 'audio/mpeg'},
          )
        : http.Response('<html>', 200, headers: {'content-type': 'text/html'});
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.byType(EmptyPadFace).first);
    await tap(tester, find.text('Paste a link'));

    await tester.enterText(find.byType(TextField).first, 'a.com/thunder');
    await tap(tester, find.text('Add to pad'));
    expect(find.textContaining('isn’t an audio file'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'a.com/thunder.mp3');
    await tap(tester, find.text('Add to pad'));
    expect(find.text('Thunder'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('Freesound asks for a key, then finds and adds a sound', (
    tester,
  ) async {
    final id = await seed(tester);
    web = (request) async {
      if (request.url.path.endsWith('.mp3')) {
        return http.Response.bytes(
          [1],
          200,
          headers: {'content-type': 'audio/mpeg'},
        );
      }
      if (request.headers['Authorization'] != 'Token good') {
        return http.Response('', 401);
      }
      return http.Response(
        '{"next":null,"results":[{"id":1,"name":"Bell.wav","username":"ann",'
        '"license":"https://creativecommons.org/licenses/by/4.0/",'
        '"duration":3,"url":"https://freesound.org/s/1/",'
        '"previews":{"preview-hq-mp3":"https://cdn.org/1.mp3"}}]}',
        200,
      );
    };
    await start(tester);
    await tap(tester, find.text('The Sunken Keep'));
    await tap(tester, find.byType(EmptyPadFace).first);
    await tap(tester, find.text('Search Freesound'));

    await tester.enterText(find.byType(TextField), 'bad');
    await tap(tester, find.text('Save key'));
    expect(find.textContaining('doesn’t accept this key'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'good');
    await tap(tester, find.text('Save key'));
    expect(keys.key, 'good');

    await tester.enterText(find.byType(TextField), 'bell');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(find.text('0:03, credit needed (CC BY 4.0)'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Listen to Bell'));
    expect(engine.voices, hasLength(1));

    await tap(tester, find.text('Add'));
    expect(engine.voices, isEmpty);
    final pads = (await tester.runAsync(() => repository.watchPads(id).first))!;
    expect(pads.last.sound.creator, 'ann');
    expect(pads.last.pad.icon, 'bell');
    await stop(tester);
  });

  for (final (name, size) in const [
    ('small phone', Size(320, 568)),
    ('phone', Size(390, 844)),
    ('phone on its side', Size(844, 390)),
    ('tablet', Size(1194, 834)),
    ('upright tablet', Size(834, 1194)),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$name fits at text size $scale', (tester) async {
        await seed(tester, full: true);
        await start(tester, size: size, textScale: scale);
        await tap(tester, find.text('The Sunken Keep'));
        final pad = tester.getSize(find.byType(PadFace).first);
        expect(pad.width, greaterThanOrEqualTo(48));
        await tap(tester, find.text('Sound 5'));
        await tap(tester, find.byType(PadFace).first);
        expect(find.text('2 sounds playing'), findsOneWidget);
        await tap(tester, find.bySemanticsLabel('Edit'));
        await tap(
          tester,
          scale < 1.5
              ? find.text('Name and cover')
              : find.bySemanticsLabel('Name and cover'),
        );
        await tester.scrollUntilVisible(
          find.text('Color'),
          80,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await settle(tester);
        await tap(tester, find.text('Color').first);
        await tap(tester, back());
        await tap(tester, find.text('Sound 5'));
        await tap(tester, back());
        await tap(tester, find.text('Done'));
        await tap(tester, back());
        await tap(tester, find.byTooltip('Settings'));
        await stop(tester);
      });
    }
  }

  testWidgets('targets, labels and contrast are accessible', (tester) async {
    final handle = tester.ensureSemantics();
    await seed(tester);
    await start(tester);
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await check();
    await tap(tester, find.text('The Sunken Keep'));
    await check();
    await tap(tester, find.text('Rain'));
    await check();
    await tap(tester, find.bySemanticsLabel('Edit'));
    await tap(tester, find.text('Rain'));
    await check();
    handle.dispose();
    await stop(tester);
  });

  test('icons are suggested from whole words', () {
    expect(suggestPadIcon('Door creak'), 'door');
    expect(suggestPadIcon('Church bells'), 'bell');
    expect(suggestPadIcon('Monkey'), fallbackPadIcon);
    expect(suggestPadIcon('Battle music'), fallbackPadIcon);
  });
}
