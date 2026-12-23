// Runs the real app with real storage and real audio on a device:
//
//   flutter test integration_test
//
// It deletes all collections first, so use a simulator, not your own phone.
// With --dart-define=SHOTS=true it stops at each "SHOT <name>" line for a few
// seconds; tool/screenshots.sh uses that to take the README pictures.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:soundbox/data/database.dart';
import 'package:soundbox/data/sound_repository.dart';
import 'package:soundbox/main.dart';
import 'package:soundbox/state/player.dart';
import 'package:soundbox/ui/screens/collections_screen.dart';
import 'package:soundbox/ui/widgets/pad_tile.dart';

const _shots = bool.fromEnvironment('SHOTS');

/// A short tone that fades out, as a WAV file.
Uint8List _tone(double seconds, double pitch) {
  const rate = 22050;
  final count = (seconds * rate).round();
  final data = ByteData(44 + count * 2);
  void text(int at, String value) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(at + i, value.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + count * 2, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, count * 2, Endian.little);
  for (var i = 0; i < count; i++) {
    final value = sin(2 * pi * pitch * i / rate) * (1 - i / count) * 6000;
    data.setInt16(44 + i * 2, value.round(), Endian.little);
  }
  return data.buffer.asUint8List();
}

const _keep = [
  ('Rain', 'rain', PadColor.blue, true),
  ('Dungeon drip', 'drip', PadColor.blue, true),
  ('Tavern crowd', 'tavern', PadColor.blue, true),
  ('War drums', 'drums', PadColor.blue, true),
  ('Door creak', 'door', PadColor.green, false),
  ('Coins', 'coins', PadColor.green, false),
  ('Bell', 'bell', PadColor.green, false),
  ('Torch', 'torch', PadColor.green, false),
  ('Sword hit', 'sword', PadColor.red, false),
  ('Arrow', 'arrow', PadColor.red, false),
  ('Spell cast', 'spell', PadColor.purple, false),
  ('Explosion', 'explosion', PadColor.red, false),
  ('Dragon roar', 'dragon', PadColor.red, false),
  ('Wolf howl', 'wolf', PadColor.blue, false),
  ('Ghost', 'ghost', PadColor.purple, false),
];

String _result(int id, String name, double length, String license) =>
    '{"id":$id,"name":"$name","username":"demo","license":"https://creativecommons.org/$license",'
    '"duration":$length,"url":"https://freesound.org/s/$id/",'
    '"previews":{"preview-hq-mp3":"https://example.org/$id.wav"}}';

Future<http.Response> _web(http.Request request) async {
  if (request.url.path.endsWith('.wav')) {
    return http.Response.bytes(
      _tone(3, 330),
      200,
      headers: {'content-type': 'audio/wav'},
    );
  }
  const by = 'licenses/by/4.0/';
  const zero = 'publicdomain/zero/1.0/';
  final results = [
    _result(1, 'Old wooden door', 3, zero),
    _result(2, 'Heavy dungeon door', 6, by),
    _result(3, 'Squeaky hinge', 2, zero),
    _result(4, 'Castle gate opening', 11, by),
    _result(5, 'Cellar door slam', 4, zero),
    _result(6, 'Rusty iron gate', 8, by),
  ].join(',');
  return http.Response('{"next":null,"results":[$results]}', 200);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('the whole app works on a device', (tester) async {
    Future<void> wait([int milliseconds = 900]) =>
        tester.pump(Duration(milliseconds: milliseconds));
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await wait();
    }

    Finder back() => find
        .byWidgetPredicate(
          (w) =>
              (w is IconButton && w.tooltip == 'Back') ||
              (w is Semantics && w.properties.label == 'Back'),
        )
        .last;
    Finder labelled(String text) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == text,
    );
    Future<void> shot(String name) async {
      if (!_shots) return;
      FocusManager.instance.primaryFocus?.unfocus();
      await wait(600);
      debugPrint('SHOT $name');
      await wait(2500);
    }

    final app = await createApp(client: MockClient(_web));
    final repository = app.repository;
    for (final item in await repository.watchCollections().first) {
      await repository.deleteCollection(item.collection);
    }
    await app.settings.setFreesoundKey('demo');
    await tester.pumpWidget(app);
    await wait(1500);
    expect(find.text('Make your first collection'), findsOneWidget);
    await shot('02-first-start');

    // Fill the app with sounds.
    final folder = await Directory.systemTemp.createTemp('tones');
    final keep = await repository.createCollection(
      'The Sunken Keep',
      const CoverChoice.scene('keep'),
    );
    Future<void> fill(int id, int count) async {
      for (final (slot, (name, icon, color, loop)) in _keep.indexed) {
        if (slot >= count) return;
        final file = File('${folder.path}/$id-$slot.wav');
        await file.writeAsBytes(
          _tone(switch (name) {
            'Bell' => 0.4,
            // Too big for memory, so it is read while it plays.
            'Rain' when id == keep => 60,
            _ => 4,
          }, 180 + slot * 45),
        );
        await repository.addPad(
          collectionId: id,
          slot: slot,
          sound: NewSound(name: name, file: file, source: SoundSource.file),
          color: color,
          icon: icon,
          loop: loop,
        );
      }
    }

    await fill(keep, 15);
    for (final (name, scene, count) in const [
      ('Tavern nights', 'tavern', 9),
      ('The Whispering Wood', 'forest', 12),
      ('Saltmarsh voyage', 'sea', 7),
    ]) {
      await fill(
        await repository.createCollection(name, CoverChoice.scene(scene)),
        count,
      );
    }
    await wait();
    await shot('01-collections');

    // Play several sounds at once with the real engine.
    await tap(find.text('The Sunken Keep'));
    final player = tester.element(find.byType(PadFace).first).read<Player>();
    await tap(find.text('Rain'));
    await tap(find.text('Dungeon drip'));
    await tap(find.text('Door creak'));
    expect(player.playing, hasLength(3));
    final rain = player.playing.first;
    expect(rain.length.inSeconds, 60);
    expect(rain.progress.value, greaterThan(0));
    final door = player.playing.last.progress;
    expect(door.value, greaterThan(0));
    expect(player.playing.last.length.inMilliseconds, closeTo(4000, 60));
    await shot('05-pads-playing');

    await tap(find.text('Bell'));
    await wait(700);
    expect(
      player.playing.map((p) => p.pad.label),
      isNot(contains('Bell')),
      reason: 'a short sound ends by itself',
    );
    await wait(4500);
    expect(player.playing, hasLength(2), reason: 'loops go on');

    await tap(find.text('Stop all'));
    expect(player.playing, isEmpty);

    // A file that vanished.
    final pads = await repository.watchPads(keep).first;
    final torch = pads.firstWhere((p) => p.pad.label == 'Torch');
    await tap(back());
    await tap(find.text('Tavern nights'));
    await tap(back());
    await repository.media.delete(torch.sound.filePath);
    await tap(find.text('The Sunken Keep'));
    await tap(find.text('Torch'));
    expect(find.text('Torch can’t play'), findsOneWidget);
    await shot('09-missing-file');
    await tap(find.byTooltip('Close'));

    // Editing.
    await tap(labelled('Edit'));
    await shot('07-editing');
    await tap(find.text('Dragon roar'));
    await tap(find.text('Test'));
    expect(player.previewKey, isNotNull);
    await tap(find.text('Stop'));
    await shot('14-pad-settings');
    await tap(back());
    await tap(find.text('Name and cover'));
    await tap(find.text('Color').first);
    await shot('04-cover');
    await tap(back());
    await tap(find.text('Done'));

    // Freesound with prepared answers.
    await tap(find.byType(EmptyPadFace));
    await shot('08-add-a-sound');
    await tap(find.text('Search Freesound'));
    await tester.enterText(find.byType(TextField), 'door creak');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await wait();
    await tap(labelled('Listen to Old wooden door'));
    expect(player.previewKey, isNotNull);
    await shot('12-freesound');
    await tap(find.text('Add').at(1));
    expect(find.text('Heavy dungeon door'), findsOneWidget);
    await tap(back());

    await tap(find.byTooltip('Settings'));
    await shot('15-settings');
    await tap(find.text('Credits'));
    expect(find.textContaining('demo, Freesound, CC BY 4.0'), findsOneWidget);
    await shot('17-credits');
    await tap(back());
    await tap(find.text('Light'));
    await tap(back());
    await shot('light-01-collections');
    await tap(find.text('The Sunken Keep'));
    await tap(find.text('Rain'));
    await tap(find.text('Door creak'));
    await shot('light-05-pads-playing');
    await tap(find.text('Stop all'));
    await tap(back());
    await tap(find.byTooltip('Settings'));
    await tap(find.text('System'));
    await tap(back());
    expect(find.byType(CollectionsScreen), findsOneWidget);
    await app.settings.setFreesoundKey(null);
    await folder.delete(recursive: true);
  });
}
