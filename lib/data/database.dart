import 'package:drift/drift.dart';

part 'database.g.dart';

/// How a collection's cover is drawn. What `coverValue` means depends on this.
enum CoverKind {
  /// One of the built-in pictures. `coverValue` is a [coverScenes] key.
  scene,

  /// The user's own photo. `coverValue` is a path relative to the media folder.
  photo,

  /// An icon on a plain color. `coverValue` is a pad icon key.
  icon,
}

/// Built-in cover pictures: file name in `assets/covers/` and spoken name.
const Map<String, String> coverScenes = {
  'keep': 'Castle at sunset',
  'forest': 'Forest at night',
  'tavern': 'Village at night',
  'sea': 'Ship at sea',
};

enum PadColor { red, purple, blue, green }

enum SoundSource { file, link, freesound }

/// Pads per collection. The grid is always four by four.
const int padsPerCollection = 16;

@DataClassName('SoundCollection')
class Collections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get position => integer()();
  TextColumn get coverKind => textEnum<CoverKind>()();
  TextColumn get coverValue => text()();
  TextColumn get coverColor =>
      textEnum<PadColor>().withDefault(Constant(PadColor.purple.name))();
}

@DataClassName('Sound')
class Sounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Relative to the media folder: the absolute path of an app's folder can
  /// change on iOS, so it must never be stored.
  TextColumn get filePath => text()();
  TextColumn get source => textEnum<SoundSource>()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get creator => text().nullable()();
  TextColumn get license => text().nullable()();
}

@DataClassName('Pad')
class Pads extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get collectionId =>
      integer().references(Collections, #id, onDelete: KeyAction.cascade)();
  IntColumn get slot => integer()();
  IntColumn get soundId => integer().references(Sounds, #id)();
  TextColumn get label => text()();
  TextColumn get color => textEnum<PadColor>()();
  TextColumn get icon => text()();
  RealColumn get volume => real().withDefault(const Constant(0.8))();
  BoolColumn get loop => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {collectionId, slot},
  ];
}

@DriftDatabase(tables: [Collections, Sounds, Pads])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
