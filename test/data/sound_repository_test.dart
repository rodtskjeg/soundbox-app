import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundbox/data/database.dart';
import 'package:soundbox/data/media_store.dart';
import 'package:soundbox/data/sound_repository.dart';

void main() {
  late Directory temp;
  late AppDatabase db;
  late SoundRepository repo;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    temp = await Directory.systemTemp.createTemp('soundbox_test');
    db = AppDatabase(NativeDatabase.memory());
    repo = SoundRepository(db, MediaStore(Directory('${temp.path}/media')));
  });

  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });

  Future<NewSound> sound(String name) async {
    final file = File('${temp.path}/$name.MP3');
    await file.writeAsString(name);
    return NewSound(name: name, file: file, source: SoundSource.file);
  }

  Future<int> pad(int collection, int slot, String name) async => repo.addPad(
    collectionId: collection,
    slot: slot,
    sound: await sound(name),
    color: PadColor.red,
    icon: 'dragon',
  );

  int storedFiles() {
    final dir = Directory('${temp.path}/media');
    if (!dir.existsSync()) return 0;
    return dir.listSync(recursive: true).whereType<File>().length;
  }

  test('collections keep their order and sound count', () async {
    final a = await repo.createCollection(
      ' Keep ',
      const CoverChoice.scene('keep'),
    );
    final b = await repo.createCollection(
      'Tavern',
      const CoverChoice.scene('tavern'),
    );
    await pad(a, 0, 'rain');
    await pad(a, 5, 'door');

    await repo.reorderCollections([b, a]);
    final list = await repo.watchCollections().first;

    expect(list.map((c) => c.collection.name), ['Tavern', 'Keep']);
    expect(list.map((c) => c.soundCount), [0, 2]);
  });

  test('an empty name is refused', () {
    expect(
      repo.createCollection('   ', const CoverChoice.scene('keep')),
      throwsArgumentError,
    );
  });

  test('data and files survive a restart', () async {
    final file = File('${temp.path}/app.db');
    final first = AppDatabase(NativeDatabase(file));
    final media = MediaStore(Directory('${temp.path}/media'));
    final before = SoundRepository(first, media);
    final id = await before.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    await before.addPad(
      collectionId: id,
      slot: 3,
      sound: await sound('rain'),
      color: PadColor.blue,
      icon: 'rain',
      loop: true,
    );
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    final after = SoundRepository(second, media);
    final loaded = (await after.watchPads(id).first).single;
    expect(loaded.pad.slot, 3);
    expect(loaded.pad.loop, isTrue);
    expect(loaded.sound.filePath, startsWith('sounds/'));
    expect(loaded.sound.filePath, endsWith('.mp3'));
    expect(media.resolve(loaded.sound.filePath).existsSync(), isTrue);
    await second.close();
  });

  test('moving a pad swaps with a taken slot and fills a free one', () async {
    final id = await repo.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    await pad(id, 0, 'rain');
    await pad(id, 1, 'door');

    await repo.movePad(id, 0, 1);
    await repo.movePad(id, 0, 15);

    final pads = await repo.watchPads(id).first;
    expect(
      {for (final p in pads) p.pad.label: p.pad.slot},
      {'rain': 1, 'door': 15},
    );
  });

  test('a taken slot is refused and leaves no file behind', () async {
    final id = await repo.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    await pad(id, 0, 'rain');
    await expectLater(pad(id, 0, 'door'), throwsA(anything));
    expect(storedFiles(), 1);
  });

  test('removing pads and collections removes their files', () async {
    final id = await repo.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    final first = await pad(id, 0, 'rain');
    await pad(id, 1, 'door');
    expect(storedFiles(), 2);

    await repo.removePad(first);
    expect(storedFiles(), 1);

    await repo.deleteCollection((await repo.watchCollection(id).first)!);
    expect(storedFiles(), 0);
    expect(await repo.watchCollection(id).first, isNull);
  });

  test('replacing a sound keeps the pad settings', () async {
    final id = await repo.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    final padId = await pad(id, 0, 'rain');
    await repo.updatePad(padId, label: 'Storm', volume: 0.3, loop: true);

    await repo.replaceSound(padId, await sound('thunder'));

    final p = (await repo.watchPads(id).first).single;
    expect(p.pad.label, 'Storm');
    expect(p.pad.volume, 0.3);
    expect(p.pad.loop, isTrue);
    expect(p.sound.name, 'thunder');
    expect(storedFiles(), 1);
  });

  test('changing a photo cover deletes the old photo', () async {
    final photo = File('${temp.path}/me.jpg')..writeAsStringSync('photo');
    final id = await repo.createCollection('Keep', CoverChoice.photo(photo));
    expect(storedFiles(), 1);

    final before = (await repo.watchCollection(id).first)!;
    await repo.updateCollection(before, name: 'The Keep');
    expect(storedFiles(), 1);

    await repo.updateCollection(
      before,
      name: 'The Keep',
      cover: const CoverChoice.icon('dragon', PadColor.green),
    );
    final after = (await repo.watchCollection(id).first)!;
    expect(storedFiles(), 0);
    expect(after.name, 'The Keep');
    expect(after.coverKind, CoverKind.icon);
    expect(after.coverColor, PadColor.green);
  });

  test('credits list only sounds with a source or creator', () async {
    final id = await repo.createCollection(
      'Keep',
      const CoverChoice.scene('keep'),
    );
    await pad(id, 0, 'mine');
    final other = await sound('creak');
    await repo.addPad(
      collectionId: id,
      slot: 1,
      color: PadColor.green,
      icon: 'door',
      sound: NewSound(
        name: 'Creak',
        file: other.file,
        source: SoundSource.freesound,
        creator: 'someone',
        license: 'CC BY 4.0',
        sourceUrl: 'https://freesound.org/s/1/',
      ),
    );
    final credits = await repo.watchCredits().first;
    expect(credits.single.creator, 'someone');
  });
}
