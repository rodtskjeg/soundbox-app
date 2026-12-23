import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soundbox/data/database.dart';
import 'package:soundbox/data/media_store.dart';
import 'package:soundbox/data/sound_repository.dart';
import 'package:soundbox/state/player.dart';

import '../fakes.dart';

PadWithSound item(
  int id, {
  bool loop = false,
  int collection = 1,
  String? file,
}) => PadWithSound(
  Pad(
    id: id,
    collectionId: collection,
    slot: id,
    soundId: id,
    label: 'Pad $id',
    color: PadColor.red,
    icon: 'dragon',
    volume: 0.8,
    loop: loop,
  ),
  Sound(
    id: id,
    name: 'Sound $id',
    filePath: file ?? 'sounds/$id.mp3',
    source: SoundSource.file,
  ),
);

void main() {
  late FakeAudioEngine engine;
  late Player player;

  setUp(() {
    engine = FakeAudioEngine();
    player = Player(engine, MediaStore(Directory('/media')));
  });

  tearDown(() => player.dispose());

  test('several pads sound at the same time', () async {
    await player.tap(item(1, loop: true));
    await player.tap(item(2));
    expect(engine.voices, hasLength(2));
    expect(player.playing, hasLength(2));
  });

  test('a second tap stops a loop but restarts an effect', () async {
    await player.tap(item(1, loop: true));
    await player.tap(item(2));
    final firstEffect = engine.voices.keys.last;

    await player.tap(item(1, loop: true));
    await player.tap(item(2));

    expect(engine.voices, hasLength(1));
    expect(engine.voices.keys.single, isNot(firstEffect));
    expect(player.playingPad(1), isNull);
    expect(player.playingPad(2), isNotNull);
  });

  test('stop all also stops a sound that is still loading', () async {
    final gate = Completer<void>();
    engine.loadGate = gate.future;
    final tap = player.tap(item(1, loop: true));
    await player.stopAll();
    gate.complete();
    await tap;
    expect(engine.voices, isEmpty);
    expect(player.playing, isEmpty);
  });

  testWidgets('a pad goes back to idle when its sound ends', (tester) async {
    await player.tap(item(1));
    engine.voices.values.single.progress = 0.5;
    await tester.pump(const Duration(milliseconds: 60));
    expect(player.playingPad(1)!.progress.value, 0.5);

    engine.voices.clear();
    await tester.pump(const Duration(milliseconds: 60));
    expect(player.playing, isEmpty);
  });

  test('a missing file marks the pad and a new file repairs it', () async {
    engine.broken.add('1.mp3');
    expect(await player.tap(item(1)), PlayResult.broken);
    expect(player.isBroken(1), isTrue);

    await player.showCollection(1, [item(1, file: 'sounds/new.mp3')]);
    expect(player.isBroken(1), isFalse);
  });

  test('a phone call does not mark sounds as broken', () async {
    engine.unavailable = true;
    expect(await player.tap(item(1)), PlayResult.unavailable);
    expect(
      await player.preview('a', File('/tmp/a.mp3')),
      PlayResult.unavailable,
    );
    expect(player.isBroken(1), isFalse);
    expect(player.playing, isEmpty);
    expect(player.previewKey, isNull);
  });

  test(
    'a sound tapped while loading survives a change of collection',
    () async {
      await player.showCollection(1, [item(1, loop: true)]);
      final gate = Completer<void>();
      engine.loadGate = gate.future;
      final tap = player.tap(item(1, loop: true));
      final show = player.showCollection(2, const []);
      gate.complete();
      await Future.wait([tap, show]);
      expect(engine.loaded.single, endsWith('1.mp3'));
      expect(player.playing, hasLength(1));
    },
  );

  test('switching quickly does not leave old sounds in memory', () async {
    await player.showCollection(1, [item(1, loop: true)]);
    await player.tap(item(1, loop: true));
    // The first call has to stop pad 1, so the second one overtakes it.
    await Future.wait([
      player.showCollection(1, [item(5)]),
      player.showCollection(2, [item(6, collection: 2)]),
    ]);
    expect(engine.loaded.map((p) => p.split('/').last), {'6.mp3'});
  });

  test('removing a playing pad stops it', () async {
    await player.showCollection(1, [item(1, loop: true), item(2)]);
    await player.tap(item(1, loop: true));
    await player.showCollection(1, [item(2)]);
    expect(engine.voices, isEmpty);
  });

  test('sounds go on in another collection and idle ones are freed', () async {
    await player.showCollection(1, [item(1, loop: true), item(2)]);
    await player.tap(item(1, loop: true));
    await player.showCollection(2, [item(3, collection: 2)]);

    expect(engine.playingPaths.single, endsWith('1.mp3'));
    expect(engine.loaded.map((p) => p.split('/').last), {'1.mp3', '3.mp3'});

    await player.stopAll();
    expect(engine.loaded.map((p) => p.split('/').last), {'3.mp3'});
  });

  test('volume changes are heard at once', () async {
    await player.tap(item(1, loop: true));
    player.setVolume(1, 0.2);
    expect(engine.voices.values.single.volume, 0.2);
    expect(player.playingPad(1)!.pad.volume, 0.2);
  });

  test('only loops and long sounds get a slider', () async {
    await player.tap(item(1, loop: true));
    await player.tap(item(2));
    engine.soundLength = const Duration(minutes: 2);
    await player.tap(item(3));
    expect(player.playing.where((p) => p.showInMixer).map((p) => p.pad.id), [
      1,
      3,
    ]);
  });

  test('a new preview replaces the old one', () async {
    await player.preview('a', File('/tmp/a.mp3'));
    await player.preview('b', File('/tmp/b.mp3'));
    expect(player.previewKey, 'b');
    expect(engine.playingPaths, ['/tmp/b.mp3']);
    await player.stopPreview();
    expect(engine.loaded, isEmpty);
  });
}
