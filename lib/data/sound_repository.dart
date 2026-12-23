import 'dart:io';

import 'package:drift/drift.dart';

import 'database.dart';
import 'media_store.dart';

/// A sound that is ready to be added: its file still lives in a temporary
/// place and gets copied into the app when it is saved.
class NewSound {
  const NewSound({
    required this.name,
    required this.file,
    required this.source,
    this.sourceUrl,
    this.creator,
    this.license,
  });

  final String name;
  final File file;
  final SoundSource source;
  final String? sourceUrl;
  final String? creator;
  final String? license;
}

/// What a cover should become. For photos, [value] is ignored and [photo] is
/// copied into the app.
class CoverChoice {
  const CoverChoice.scene(String scene)
    : kind = CoverKind.scene,
      value = scene,
      color = PadColor.purple,
      photo = null;

  const CoverChoice.icon(String icon, this.color)
    : kind = CoverKind.icon,
      value = icon,
      photo = null;

  const CoverChoice.photo(File this.photo)
    : kind = CoverKind.photo,
      value = '',
      color = PadColor.purple;

  final CoverKind kind;
  final String value;
  final PadColor color;
  final File? photo;
}

class CollectionSummary {
  const CollectionSummary(this.collection, this.soundCount);

  final SoundCollection collection;
  final int soundCount;
}

class PadWithSound {
  const PadWithSound(this.pad, this.sound);

  final Pad pad;
  final Sound sound;
}

/// The single source of truth for collections, pads and sounds.
class SoundRepository {
  SoundRepository(this._db, this.media);

  final AppDatabase _db;
  final MediaStore media;

  Stream<List<CollectionSummary>> watchCollections() {
    final count = _db.pads.id.count();
    final query =
        _db.select(_db.collections).join([
            leftOuterJoin(
              _db.pads,
              _db.pads.collectionId.equalsExp(_db.collections.id),
              useColumns: false,
            ),
          ])
          ..addColumns([count])
          ..groupBy([_db.collections.id])
          ..orderBy([OrderingTerm.asc(_db.collections.position)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          CollectionSummary(
            row.readTable(_db.collections),
            row.read(count) ?? 0,
          ),
      ],
    );
  }

  /// Emits null once the collection has been deleted.
  Stream<SoundCollection?> watchCollection(int id) => (_db.select(
    _db.collections,
  )..where((c) => c.id.equals(id))).watchSingleOrNull();

  Stream<List<PadWithSound>> watchPads(int collectionId) {
    final query =
        _db.select(_db.pads).join([
            innerJoin(_db.sounds, _db.sounds.id.equalsExp(_db.pads.soundId)),
          ])
          ..where(_db.pads.collectionId.equals(collectionId))
          ..orderBy([OrderingTerm.asc(_db.pads.slot)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          PadWithSound(row.readTable(_db.pads), row.readTable(_db.sounds)),
      ],
    );
  }

  /// Sounds that came from somewhere else and need to be credited.
  Stream<List<Sound>> watchCredits() =>
      (_db.select(_db.sounds)
            ..where((s) => s.creator.isNotNull() | s.sourceUrl.isNotNull())
            ..orderBy([(s) => OrderingTerm.asc(s.name)]))
          .watch();

  Future<int> createCollection(String name, CoverChoice cover) async {
    final value = await _storeCover(cover);
    try {
      return await _db.transaction(() async {
        final max = _db.collections.position.max();
        final last = await (_db.selectOnly(
          _db.collections,
        )..addColumns([max])).map((row) => row.read(max)).getSingle();
        return _db
            .into(_db.collections)
            .insert(
              CollectionsCompanion.insert(
                name: _cleanName(name),
                position: (last ?? -1) + 1,
                coverKind: cover.kind,
                coverValue: value,
                coverColor: Value(cover.color),
              ),
            );
      });
    } catch (_) {
      if (cover.kind == CoverKind.photo) await media.delete(value);
      rethrow;
    }
  }

  /// Pass no [cover] to keep the current one.
  Future<void> updateCollection(
    SoundCollection collection, {
    required String name,
    CoverChoice? cover,
  }) async {
    final value = cover == null ? null : await _storeCover(cover);
    try {
      await (_db.update(
        _db.collections,
      )..where((c) => c.id.equals(collection.id))).write(
        CollectionsCompanion(
          name: Value(_cleanName(name)),
          coverKind: Value.absentIfNull(cover?.kind),
          coverValue: Value.absentIfNull(value),
          coverColor: Value.absentIfNull(cover?.color),
        ),
      );
    } catch (_) {
      if (cover?.kind == CoverKind.photo) await media.delete(value!);
      rethrow;
    }
    if (cover != null && collection.coverKind == CoverKind.photo) {
      await media.delete(collection.coverValue);
    }
  }

  Future<void> deleteCollection(SoundCollection collection) async {
    await (_db.delete(
      _db.collections,
    )..where((c) => c.id.equals(collection.id))).go();
    if (collection.coverKind == CoverKind.photo) {
      await media.delete(collection.coverValue);
    }
    await _deleteUnusedSounds();
  }

  Future<void> reorderCollections(List<int> idsInOrder) =>
      _db.transaction(() async {
        for (final (position, id) in idsInOrder.indexed) {
          await (_db.update(_db.collections)..where((c) => c.id.equals(id)))
              .write(CollectionsCompanion(position: Value(position)));
        }
      });

  Future<int> addPad({
    required int collectionId,
    required int slot,
    required NewSound sound,
    required PadColor color,
    required String icon,
    bool loop = false,
  }) {
    if (slot < 0 || slot >= padsPerCollection) {
      throw RangeError.range(slot, 0, padsPerCollection - 1, 'slot');
    }
    return _withStoredSound(
      sound,
      (soundId) => _db
          .into(_db.pads)
          .insert(
            PadsCompanion.insert(
              collectionId: collectionId,
              slot: slot,
              soundId: soundId,
              label: _cleanName(sound.name),
              color: color,
              icon: icon,
              loop: Value(loop),
            ),
          ),
    );
  }

  Future<void> replaceSound(int padId, NewSound sound) async {
    await _withStoredSound(
      sound,
      (soundId) => (_db.update(_db.pads)..where((p) => p.id.equals(padId)))
          .write(PadsCompanion(soundId: Value(soundId))),
    );
    await _deleteUnusedSounds();
  }

  Future<void> updatePad(
    int padId, {
    String? label,
    PadColor? color,
    String? icon,
    double? volume,
    bool? loop,
  }) => (_db.update(_db.pads)..where((p) => p.id.equals(padId))).write(
    PadsCompanion(
      label: label == null ? const Value.absent() : Value(_cleanName(label)),
      color: Value.absentIfNull(color),
      icon: Value.absentIfNull(icon),
      volume: Value.absentIfNull(volume?.clamp(0.0, 1.0)),
      loop: Value.absentIfNull(loop),
    ),
  );

  Future<void> removePad(int padId) async {
    await (_db.delete(_db.pads)..where((p) => p.id.equals(padId))).go();
    await _deleteUnusedSounds();
  }

  /// Moves the pad in [from] to [to]. If [to] is taken, the two swap places.
  Future<void> movePad(int collectionId, int from, int to) async {
    if (from == to) return;
    Future<void> shift(int oldSlot, int newSlot) =>
        (_db.update(_db.pads)..where(
              (p) =>
                  p.collectionId.equals(collectionId) & p.slot.equals(oldSlot),
            ))
            .write(PadsCompanion(slot: Value(newSlot)));
    await _db.transaction(() async {
      // Slots are unique per collection, so one pad waits outside the grid.
      await shift(from, -1);
      await shift(to, from);
      await shift(-1, to);
    });
  }

  Future<String> _storeCover(CoverChoice cover) async =>
      cover.kind == CoverKind.photo
      ? await media.importCover(cover.photo!)
      : cover.value;

  Future<T> _withStoredSound<T>(
    NewSound sound,
    Future<T> Function(int soundId) save,
  ) async {
    final path = await media.importSound(sound.file);
    try {
      return await _db.transaction(() async {
        final id = await _db
            .into(_db.sounds)
            .insert(
              SoundsCompanion.insert(
                name: _cleanName(sound.name),
                filePath: path,
                source: sound.source,
                sourceUrl: Value(sound.sourceUrl),
                creator: Value(sound.creator),
                license: Value(sound.license),
              ),
            );
        return save(id);
      });
    } catch (_) {
      await media.delete(path);
      rethrow;
    }
  }

  /// There is no screen for sounds without a pad, so keeping them would only
  /// fill up the phone.
  Future<void> _deleteUnusedSounds() async {
    final unused = await _db.transaction(() async {
      final used = _db.selectOnly(_db.pads)..addColumns([_db.pads.soundId]);
      final rows = await (_db.select(
        _db.sounds,
      )..where((s) => s.id.isNotInQuery(used))).get();
      await (_db.delete(
        _db.sounds,
      )..where((s) => s.id.isIn(rows.map((r) => r.id)))).go();
      return rows;
    });
    for (final sound in unused) {
      await media.delete(sound.filePath);
    }
  }

  static String _cleanName(String name) {
    final clean = name.trim();
    if (clean.isEmpty) throw ArgumentError.value(name, 'name', 'is empty');
    return clean;
  }
}
