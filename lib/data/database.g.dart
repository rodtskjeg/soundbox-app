// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, SoundCollection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CoverKind, String> coverKind =
      GeneratedColumn<String>(
        'cover_kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CoverKind>($CollectionsTable.$convertercoverKind);
  static const VerificationMeta _coverValueMeta = const VerificationMeta(
    'coverValue',
  );
  @override
  late final GeneratedColumn<String> coverValue = GeneratedColumn<String>(
    'cover_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PadColor, String> coverColor =
      GeneratedColumn<String>(
        'cover_color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(PadColor.purple.name),
      ).withConverter<PadColor>($CollectionsTable.$convertercoverColor);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    position,
    coverKind,
    coverValue,
    coverColor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoundCollection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('cover_value')) {
      context.handle(
        _coverValueMeta,
        coverValue.isAcceptableOrUnknown(data['cover_value']!, _coverValueMeta),
      );
    } else if (isInserting) {
      context.missing(_coverValueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoundCollection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoundCollection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      coverKind: $CollectionsTable.$convertercoverKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cover_kind'],
        )!,
      ),
      coverValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_value'],
      )!,
      coverColor: $CollectionsTable.$convertercoverColor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cover_color'],
        )!,
      ),
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CoverKind, String, String> $convertercoverKind =
      const EnumNameConverter<CoverKind>(CoverKind.values);
  static JsonTypeConverter2<PadColor, String, String> $convertercoverColor =
      const EnumNameConverter<PadColor>(PadColor.values);
}

class SoundCollection extends DataClass implements Insertable<SoundCollection> {
  final int id;
  final String name;
  final int position;
  final CoverKind coverKind;
  final String coverValue;
  final PadColor coverColor;
  const SoundCollection({
    required this.id,
    required this.name,
    required this.position,
    required this.coverKind,
    required this.coverValue,
    required this.coverColor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    {
      map['cover_kind'] = Variable<String>(
        $CollectionsTable.$convertercoverKind.toSql(coverKind),
      );
    }
    map['cover_value'] = Variable<String>(coverValue);
    {
      map['cover_color'] = Variable<String>(
        $CollectionsTable.$convertercoverColor.toSql(coverColor),
      );
    }
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      name: Value(name),
      position: Value(position),
      coverKind: Value(coverKind),
      coverValue: Value(coverValue),
      coverColor: Value(coverColor),
    );
  }

  factory SoundCollection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoundCollection(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      coverKind: $CollectionsTable.$convertercoverKind.fromJson(
        serializer.fromJson<String>(json['coverKind']),
      ),
      coverValue: serializer.fromJson<String>(json['coverValue']),
      coverColor: $CollectionsTable.$convertercoverColor.fromJson(
        serializer.fromJson<String>(json['coverColor']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'coverKind': serializer.toJson<String>(
        $CollectionsTable.$convertercoverKind.toJson(coverKind),
      ),
      'coverValue': serializer.toJson<String>(coverValue),
      'coverColor': serializer.toJson<String>(
        $CollectionsTable.$convertercoverColor.toJson(coverColor),
      ),
    };
  }

  SoundCollection copyWith({
    int? id,
    String? name,
    int? position,
    CoverKind? coverKind,
    String? coverValue,
    PadColor? coverColor,
  }) => SoundCollection(
    id: id ?? this.id,
    name: name ?? this.name,
    position: position ?? this.position,
    coverKind: coverKind ?? this.coverKind,
    coverValue: coverValue ?? this.coverValue,
    coverColor: coverColor ?? this.coverColor,
  );
  SoundCollection copyWithCompanion(CollectionsCompanion data) {
    return SoundCollection(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      coverKind: data.coverKind.present ? data.coverKind.value : this.coverKind,
      coverValue: data.coverValue.present
          ? data.coverValue.value
          : this.coverValue,
      coverColor: data.coverColor.present
          ? data.coverColor.value
          : this.coverColor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoundCollection(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('coverKind: $coverKind, ')
          ..write('coverValue: $coverValue, ')
          ..write('coverColor: $coverColor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, position, coverKind, coverValue, coverColor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoundCollection &&
          other.id == this.id &&
          other.name == this.name &&
          other.position == this.position &&
          other.coverKind == this.coverKind &&
          other.coverValue == this.coverValue &&
          other.coverColor == this.coverColor);
}

class CollectionsCompanion extends UpdateCompanion<SoundCollection> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> position;
  final Value<CoverKind> coverKind;
  final Value<String> coverValue;
  final Value<PadColor> coverColor;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.coverKind = const Value.absent(),
    this.coverValue = const Value.absent(),
    this.coverColor = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int position,
    required CoverKind coverKind,
    required String coverValue,
    this.coverColor = const Value.absent(),
  }) : name = Value(name),
       position = Value(position),
       coverKind = Value(coverKind),
       coverValue = Value(coverValue);
  static Insertable<SoundCollection> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? position,
    Expression<String>? coverKind,
    Expression<String>? coverValue,
    Expression<String>? coverColor,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (coverKind != null) 'cover_kind': coverKind,
      if (coverValue != null) 'cover_value': coverValue,
      if (coverColor != null) 'cover_color': coverColor,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? position,
    Value<CoverKind>? coverKind,
    Value<String>? coverValue,
    Value<PadColor>? coverColor,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      coverKind: coverKind ?? this.coverKind,
      coverValue: coverValue ?? this.coverValue,
      coverColor: coverColor ?? this.coverColor,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (coverKind.present) {
      map['cover_kind'] = Variable<String>(
        $CollectionsTable.$convertercoverKind.toSql(coverKind.value),
      );
    }
    if (coverValue.present) {
      map['cover_value'] = Variable<String>(coverValue.value);
    }
    if (coverColor.present) {
      map['cover_color'] = Variable<String>(
        $CollectionsTable.$convertercoverColor.toSql(coverColor.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('coverKind: $coverKind, ')
          ..write('coverValue: $coverValue, ')
          ..write('coverColor: $coverColor')
          ..write(')'))
        .toString();
  }
}

class $SoundsTable extends Sounds with TableInfo<$SoundsTable, Sound> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SoundSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SoundSource>($SoundsTable.$convertersource);
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creatorMeta = const VerificationMeta(
    'creator',
  );
  @override
  late final GeneratedColumn<String> creator = GeneratedColumn<String>(
    'creator',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenseMeta = const VerificationMeta(
    'license',
  );
  @override
  late final GeneratedColumn<String> license = GeneratedColumn<String>(
    'license',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    filePath,
    source,
    sourceUrl,
    creator,
    license,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sounds';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sound> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('creator')) {
      context.handle(
        _creatorMeta,
        creator.isAcceptableOrUnknown(data['creator']!, _creatorMeta),
      );
    }
    if (data.containsKey('license')) {
      context.handle(
        _licenseMeta,
        license.isAcceptableOrUnknown(data['license']!, _licenseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sound map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sound(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      source: $SoundsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      creator: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator'],
      ),
      license: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license'],
      ),
    );
  }

  @override
  $SoundsTable createAlias(String alias) {
    return $SoundsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SoundSource, String, String> $convertersource =
      const EnumNameConverter<SoundSource>(SoundSource.values);
}

class Sound extends DataClass implements Insertable<Sound> {
  final int id;
  final String name;

  /// Relative to the media folder: the absolute path of an app's folder can
  /// change on iOS, so it must never be stored.
  final String filePath;
  final SoundSource source;
  final String? sourceUrl;
  final String? creator;
  final String? license;
  const Sound({
    required this.id,
    required this.name,
    required this.filePath,
    required this.source,
    this.sourceUrl,
    this.creator,
    this.license,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['file_path'] = Variable<String>(filePath);
    {
      map['source'] = Variable<String>(
        $SoundsTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || creator != null) {
      map['creator'] = Variable<String>(creator);
    }
    if (!nullToAbsent || license != null) {
      map['license'] = Variable<String>(license);
    }
    return map;
  }

  SoundsCompanion toCompanion(bool nullToAbsent) {
    return SoundsCompanion(
      id: Value(id),
      name: Value(name),
      filePath: Value(filePath),
      source: Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      creator: creator == null && nullToAbsent
          ? const Value.absent()
          : Value(creator),
      license: license == null && nullToAbsent
          ? const Value.absent()
          : Value(license),
    );
  }

  factory Sound.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sound(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      filePath: serializer.fromJson<String>(json['filePath']),
      source: $SoundsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      creator: serializer.fromJson<String?>(json['creator']),
      license: serializer.fromJson<String?>(json['license']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'filePath': serializer.toJson<String>(filePath),
      'source': serializer.toJson<String>(
        $SoundsTable.$convertersource.toJson(source),
      ),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'creator': serializer.toJson<String?>(creator),
      'license': serializer.toJson<String?>(license),
    };
  }

  Sound copyWith({
    int? id,
    String? name,
    String? filePath,
    SoundSource? source,
    Value<String?> sourceUrl = const Value.absent(),
    Value<String?> creator = const Value.absent(),
    Value<String?> license = const Value.absent(),
  }) => Sound(
    id: id ?? this.id,
    name: name ?? this.name,
    filePath: filePath ?? this.filePath,
    source: source ?? this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    creator: creator.present ? creator.value : this.creator,
    license: license.present ? license.value : this.license,
  );
  Sound copyWithCompanion(SoundsCompanion data) {
    return Sound(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      creator: data.creator.present ? data.creator.value : this.creator,
      license: data.license.present ? data.license.value : this.license,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sound(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('filePath: $filePath, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('creator: $creator, ')
          ..write('license: $license')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, filePath, source, sourceUrl, creator, license);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sound &&
          other.id == this.id &&
          other.name == this.name &&
          other.filePath == this.filePath &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.creator == this.creator &&
          other.license == this.license);
}

class SoundsCompanion extends UpdateCompanion<Sound> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> filePath;
  final Value<SoundSource> source;
  final Value<String?> sourceUrl;
  final Value<String?> creator;
  final Value<String?> license;
  const SoundsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.filePath = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.creator = const Value.absent(),
    this.license = const Value.absent(),
  });
  SoundsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String filePath,
    required SoundSource source,
    this.sourceUrl = const Value.absent(),
    this.creator = const Value.absent(),
    this.license = const Value.absent(),
  }) : name = Value(name),
       filePath = Value(filePath),
       source = Value(source);
  static Insertable<Sound> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? filePath,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<String>? creator,
    Expression<String>? license,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (filePath != null) 'file_path': filePath,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (creator != null) 'creator': creator,
      if (license != null) 'license': license,
    });
  }

  SoundsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? filePath,
    Value<SoundSource>? source,
    Value<String?>? sourceUrl,
    Value<String?>? creator,
    Value<String?>? license,
  }) {
    return SoundsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      filePath: filePath ?? this.filePath,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      creator: creator ?? this.creator,
      license: license ?? this.license,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $SoundsTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (creator.present) {
      map['creator'] = Variable<String>(creator.value);
    }
    if (license.present) {
      map['license'] = Variable<String>(license.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoundsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('filePath: $filePath, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('creator: $creator, ')
          ..write('license: $license')
          ..write(')'))
        .toString();
  }
}

class $PadsTable extends Pads with TableInfo<$PadsTable, Pad> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES collections (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _soundIdMeta = const VerificationMeta(
    'soundId',
  );
  @override
  late final GeneratedColumn<int> soundId = GeneratedColumn<int>(
    'sound_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sounds (id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PadColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PadColor>($PadsTable.$convertercolor);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.8),
  );
  static const VerificationMeta _loopMeta = const VerificationMeta('loop');
  @override
  late final GeneratedColumn<bool> loop = GeneratedColumn<bool>(
    'loop',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("loop" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    collectionId,
    slot,
    soundId,
    label,
    color,
    icon,
    volume,
    loop,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pads';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pad> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('sound_id')) {
      context.handle(
        _soundIdMeta,
        soundId.isAcceptableOrUnknown(data['sound_id']!, _soundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_soundIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    }
    if (data.containsKey('loop')) {
      context.handle(
        _loopMeta,
        loop.isAcceptableOrUnknown(data['loop']!, _loopMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {collectionId, slot},
  ];
  @override
  Pad map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pad(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      )!,
      soundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sound_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      color: $PadsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      loop: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}loop'],
      )!,
    );
  }

  @override
  $PadsTable createAlias(String alias) {
    return $PadsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PadColor, String, String> $convertercolor =
      const EnumNameConverter<PadColor>(PadColor.values);
}

class Pad extends DataClass implements Insertable<Pad> {
  final int id;
  final int collectionId;
  final int slot;
  final int soundId;
  final String label;
  final PadColor color;
  final String icon;
  final double volume;
  final bool loop;
  const Pad({
    required this.id,
    required this.collectionId,
    required this.slot,
    required this.soundId,
    required this.label,
    required this.color,
    required this.icon,
    required this.volume,
    required this.loop,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['collection_id'] = Variable<int>(collectionId);
    map['slot'] = Variable<int>(slot);
    map['sound_id'] = Variable<int>(soundId);
    map['label'] = Variable<String>(label);
    {
      map['color'] = Variable<String>($PadsTable.$convertercolor.toSql(color));
    }
    map['icon'] = Variable<String>(icon);
    map['volume'] = Variable<double>(volume);
    map['loop'] = Variable<bool>(loop);
    return map;
  }

  PadsCompanion toCompanion(bool nullToAbsent) {
    return PadsCompanion(
      id: Value(id),
      collectionId: Value(collectionId),
      slot: Value(slot),
      soundId: Value(soundId),
      label: Value(label),
      color: Value(color),
      icon: Value(icon),
      volume: Value(volume),
      loop: Value(loop),
    );
  }

  factory Pad.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pad(
      id: serializer.fromJson<int>(json['id']),
      collectionId: serializer.fromJson<int>(json['collectionId']),
      slot: serializer.fromJson<int>(json['slot']),
      soundId: serializer.fromJson<int>(json['soundId']),
      label: serializer.fromJson<String>(json['label']),
      color: $PadsTable.$convertercolor.fromJson(
        serializer.fromJson<String>(json['color']),
      ),
      icon: serializer.fromJson<String>(json['icon']),
      volume: serializer.fromJson<double>(json['volume']),
      loop: serializer.fromJson<bool>(json['loop']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'collectionId': serializer.toJson<int>(collectionId),
      'slot': serializer.toJson<int>(slot),
      'soundId': serializer.toJson<int>(soundId),
      'label': serializer.toJson<String>(label),
      'color': serializer.toJson<String>(
        $PadsTable.$convertercolor.toJson(color),
      ),
      'icon': serializer.toJson<String>(icon),
      'volume': serializer.toJson<double>(volume),
      'loop': serializer.toJson<bool>(loop),
    };
  }

  Pad copyWith({
    int? id,
    int? collectionId,
    int? slot,
    int? soundId,
    String? label,
    PadColor? color,
    String? icon,
    double? volume,
    bool? loop,
  }) => Pad(
    id: id ?? this.id,
    collectionId: collectionId ?? this.collectionId,
    slot: slot ?? this.slot,
    soundId: soundId ?? this.soundId,
    label: label ?? this.label,
    color: color ?? this.color,
    icon: icon ?? this.icon,
    volume: volume ?? this.volume,
    loop: loop ?? this.loop,
  );
  Pad copyWithCompanion(PadsCompanion data) {
    return Pad(
      id: data.id.present ? data.id.value : this.id,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      slot: data.slot.present ? data.slot.value : this.slot,
      soundId: data.soundId.present ? data.soundId.value : this.soundId,
      label: data.label.present ? data.label.value : this.label,
      color: data.color.present ? data.color.value : this.color,
      icon: data.icon.present ? data.icon.value : this.icon,
      volume: data.volume.present ? data.volume.value : this.volume,
      loop: data.loop.present ? data.loop.value : this.loop,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pad(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('slot: $slot, ')
          ..write('soundId: $soundId, ')
          ..write('label: $label, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('volume: $volume, ')
          ..write('loop: $loop')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    collectionId,
    slot,
    soundId,
    label,
    color,
    icon,
    volume,
    loop,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pad &&
          other.id == this.id &&
          other.collectionId == this.collectionId &&
          other.slot == this.slot &&
          other.soundId == this.soundId &&
          other.label == this.label &&
          other.color == this.color &&
          other.icon == this.icon &&
          other.volume == this.volume &&
          other.loop == this.loop);
}

class PadsCompanion extends UpdateCompanion<Pad> {
  final Value<int> id;
  final Value<int> collectionId;
  final Value<int> slot;
  final Value<int> soundId;
  final Value<String> label;
  final Value<PadColor> color;
  final Value<String> icon;
  final Value<double> volume;
  final Value<bool> loop;
  const PadsCompanion({
    this.id = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.slot = const Value.absent(),
    this.soundId = const Value.absent(),
    this.label = const Value.absent(),
    this.color = const Value.absent(),
    this.icon = const Value.absent(),
    this.volume = const Value.absent(),
    this.loop = const Value.absent(),
  });
  PadsCompanion.insert({
    this.id = const Value.absent(),
    required int collectionId,
    required int slot,
    required int soundId,
    required String label,
    required PadColor color,
    required String icon,
    this.volume = const Value.absent(),
    this.loop = const Value.absent(),
  }) : collectionId = Value(collectionId),
       slot = Value(slot),
       soundId = Value(soundId),
       label = Value(label),
       color = Value(color),
       icon = Value(icon);
  static Insertable<Pad> custom({
    Expression<int>? id,
    Expression<int>? collectionId,
    Expression<int>? slot,
    Expression<int>? soundId,
    Expression<String>? label,
    Expression<String>? color,
    Expression<String>? icon,
    Expression<double>? volume,
    Expression<bool>? loop,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (collectionId != null) 'collection_id': collectionId,
      if (slot != null) 'slot': slot,
      if (soundId != null) 'sound_id': soundId,
      if (label != null) 'label': label,
      if (color != null) 'color': color,
      if (icon != null) 'icon': icon,
      if (volume != null) 'volume': volume,
      if (loop != null) 'loop': loop,
    });
  }

  PadsCompanion copyWith({
    Value<int>? id,
    Value<int>? collectionId,
    Value<int>? slot,
    Value<int>? soundId,
    Value<String>? label,
    Value<PadColor>? color,
    Value<String>? icon,
    Value<double>? volume,
    Value<bool>? loop,
  }) {
    return PadsCompanion(
      id: id ?? this.id,
      collectionId: collectionId ?? this.collectionId,
      slot: slot ?? this.slot,
      soundId: soundId ?? this.soundId,
      label: label ?? this.label,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      volume: volume ?? this.volume,
      loop: loop ?? this.loop,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (soundId.present) {
      map['sound_id'] = Variable<int>(soundId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $PadsTable.$convertercolor.toSql(color.value),
      );
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (loop.present) {
      map['loop'] = Variable<bool>(loop.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PadsCompanion(')
          ..write('id: $id, ')
          ..write('collectionId: $collectionId, ')
          ..write('slot: $slot, ')
          ..write('soundId: $soundId, ')
          ..write('label: $label, ')
          ..write('color: $color, ')
          ..write('icon: $icon, ')
          ..write('volume: $volume, ')
          ..write('loop: $loop')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $SoundsTable sounds = $SoundsTable(this);
  late final $PadsTable pads = $PadsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    collections,
    sounds,
    pads,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'collections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pads', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      required String name,
      required int position,
      required CoverKind coverKind,
      required String coverValue,
      Value<PadColor> coverColor,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> position,
      Value<CoverKind> coverKind,
      Value<String> coverValue,
      Value<PadColor> coverColor,
    });

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, SoundCollection> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PadsTable, List<Pad>> _padsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pads,
    aliasName: 'collections__id__pads__collection_id',
  );

  $$PadsTableProcessedTableManager get padsRefs {
    final manager = $$PadsTableTableManager(
      $_db,
      $_db.pads,
    ).filter((f) => f.collectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_padsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CoverKind, CoverKind, String> get coverKind =>
      $composableBuilder(
        column: $table.coverKind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get coverValue => $composableBuilder(
    column: $table.coverValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PadColor, PadColor, String> get coverColor =>
      $composableBuilder(
        column: $table.coverColor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> padsRefs(
    Expression<bool> Function($$PadsTableFilterComposer f) f,
  ) {
    final $$PadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableFilterComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverKind => $composableBuilder(
    column: $table.coverKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverValue => $composableBuilder(
    column: $table.coverValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverColor => $composableBuilder(
    column: $table.coverColor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoverKind, String> get coverKind =>
      $composableBuilder(column: $table.coverKind, builder: (column) => column);

  GeneratedColumn<String> get coverValue => $composableBuilder(
    column: $table.coverValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PadColor, String> get coverColor =>
      $composableBuilder(
        column: $table.coverColor,
        builder: (column) => column,
      );

  Expression<T> padsRefs<T extends Object>(
    Expression<T> Function($$PadsTableAnnotationComposer a) f,
  ) {
    final $$PadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableAnnotationComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          SoundCollection,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (SoundCollection, $$CollectionsTableReferences),
          SoundCollection,
          PrefetchHooks Function({bool padsRefs})
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<CoverKind> coverKind = const Value.absent(),
                Value<String> coverValue = const Value.absent(),
                Value<PadColor> coverColor = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                name: name,
                position: position,
                coverKind: coverKind,
                coverValue: coverValue,
                coverColor: coverColor,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int position,
                required CoverKind coverKind,
                required String coverValue,
                Value<PadColor> coverColor = const Value.absent(),
              }) => CollectionsCompanion.insert(
                id: id,
                name: name,
                position: position,
                coverKind: coverKind,
                coverValue: coverValue,
                coverColor: coverColor,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CollectionsTable, SoundCollection>(table),
                  $$CollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({padsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (padsRefs) db.pads],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (padsRefs)
                    await $_getPrefetchedDataByColumns<
                      SoundCollection,
                      $CollectionsTable,
                      Pad,
                      $PadsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CollectionsTableReferences
                          ._padsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CollectionsTableReferences(db, table, p0).padsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'collection_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      SoundCollection,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (SoundCollection, $$CollectionsTableReferences),
      SoundCollection,
      PrefetchHooks Function({bool padsRefs})
    >;
typedef $$SoundsTableCreateCompanionBuilder =
    SoundsCompanion Function({
      Value<int> id,
      required String name,
      required String filePath,
      required SoundSource source,
      Value<String?> sourceUrl,
      Value<String?> creator,
      Value<String?> license,
    });
typedef $$SoundsTableUpdateCompanionBuilder =
    SoundsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> filePath,
      Value<SoundSource> source,
      Value<String?> sourceUrl,
      Value<String?> creator,
      Value<String?> license,
    });

final class $$SoundsTableReferences
    extends BaseReferences<_$AppDatabase, $SoundsTable, Sound> {
  $$SoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PadsTable, List<Pad>> _padsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pads,
    aliasName: 'sounds__id__pads__sound_id',
  );

  $$PadsTableProcessedTableManager get padsRefs {
    final manager = $$PadsTableTableManager(
      $_db,
      $_db.pads,
    ).filter((f) => f.soundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_padsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SoundsTableFilterComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SoundSource, SoundSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creator => $composableBuilder(
    column: $table.creator,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> padsRefs(
    Expression<bool> Function($$PadsTableFilterComposer f) f,
  ) {
    final $$PadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableFilterComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creator => $composableBuilder(
    column: $table.creator,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get license => $composableBuilder(
    column: $table.license,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SoundsTable> {
  $$SoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SoundSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<String> get creator =>
      $composableBuilder(column: $table.creator, builder: (column) => column);

  GeneratedColumn<String> get license =>
      $composableBuilder(column: $table.license, builder: (column) => column);

  Expression<T> padsRefs<T extends Object>(
    Expression<T> Function($$PadsTableAnnotationComposer a) f,
  ) {
    final $$PadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pads,
      getReferencedColumn: (t) => t.soundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PadsTableAnnotationComposer(
            $db: $db,
            $table: $db.pads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SoundsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SoundsTable,
          Sound,
          $$SoundsTableFilterComposer,
          $$SoundsTableOrderingComposer,
          $$SoundsTableAnnotationComposer,
          $$SoundsTableCreateCompanionBuilder,
          $$SoundsTableUpdateCompanionBuilder,
          (Sound, $$SoundsTableReferences),
          Sound,
          PrefetchHooks Function({bool padsRefs})
        > {
  $$SoundsTableTableManager(_$AppDatabase db, $SoundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<SoundSource> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> creator = const Value.absent(),
                Value<String?> license = const Value.absent(),
              }) => SoundsCompanion(
                id: id,
                name: name,
                filePath: filePath,
                source: source,
                sourceUrl: sourceUrl,
                creator: creator,
                license: license,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String filePath,
                required SoundSource source,
                Value<String?> sourceUrl = const Value.absent(),
                Value<String?> creator = const Value.absent(),
                Value<String?> license = const Value.absent(),
              }) => SoundsCompanion.insert(
                id: id,
                name: name,
                filePath: filePath,
                source: source,
                sourceUrl: sourceUrl,
                creator: creator,
                license: license,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoundsTable, Sound>(table),
                  $$SoundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({padsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (padsRefs) db.pads],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (padsRefs)
                    await $_getPrefetchedDataByColumns<
                      Sound,
                      $SoundsTable,
                      Pad,
                      $PadsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SoundsTableReferences._padsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$SoundsTableReferences(db, table, p0).padsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'sound_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SoundsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SoundsTable,
      Sound,
      $$SoundsTableFilterComposer,
      $$SoundsTableOrderingComposer,
      $$SoundsTableAnnotationComposer,
      $$SoundsTableCreateCompanionBuilder,
      $$SoundsTableUpdateCompanionBuilder,
      (Sound, $$SoundsTableReferences),
      Sound,
      PrefetchHooks Function({bool padsRefs})
    >;
typedef $$PadsTableCreateCompanionBuilder =
    PadsCompanion Function({
      Value<int> id,
      required int collectionId,
      required int slot,
      required int soundId,
      required String label,
      required PadColor color,
      required String icon,
      Value<double> volume,
      Value<bool> loop,
    });
typedef $$PadsTableUpdateCompanionBuilder =
    PadsCompanion Function({
      Value<int> id,
      Value<int> collectionId,
      Value<int> slot,
      Value<int> soundId,
      Value<String> label,
      Value<PadColor> color,
      Value<String> icon,
      Value<double> volume,
      Value<bool> loop,
    });

final class $$PadsTableReferences
    extends BaseReferences<_$AppDatabase, $PadsTable, Pad> {
  $$PadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CollectionsTable _collectionIdTable(_$AppDatabase db) =>
      db.collections.createAlias('pads__collection_id__collections__id');

  $$CollectionsTableProcessedTableManager get collectionId {
    final $_column = $_itemColumn<int>('collection_id')!;

    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SoundsTable _soundIdTable(_$AppDatabase db) =>
      db.sounds.createAlias('pads__sound_id__sounds__id');

  $$SoundsTableProcessedTableManager get soundId {
    final $_column = $_itemColumn<int>('sound_id')!;

    final manager = $$SoundsTableTableManager(
      $_db,
      $_db.sounds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_soundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PadsTableFilterComposer extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PadColor, PadColor, String> get color =>
      $composableBuilder(
        column: $table.color,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get loop => $composableBuilder(
    column: $table.loop,
    builder: (column) => ColumnFilters(column),
  );

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableFilterComposer get soundId {
    final $$SoundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableFilterComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadsTableOrderingComposer extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get loop => $composableBuilder(
    column: $table.loop,
    builder: (column) => ColumnOrderings(column),
  );

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableOrderingComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableOrderingComposer get soundId {
    final $$SoundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableOrderingComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PadsTable> {
  $$PadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PadColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<bool> get loop =>
      $composableBuilder(column: $table.loop, builder: (column) => column);

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SoundsTableAnnotationComposer get soundId {
    final $$SoundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.soundId,
      referencedTable: $db.sounds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SoundsTableAnnotationComposer(
            $db: $db,
            $table: $db.sounds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PadsTable,
          Pad,
          $$PadsTableFilterComposer,
          $$PadsTableOrderingComposer,
          $$PadsTableAnnotationComposer,
          $$PadsTableCreateCompanionBuilder,
          $$PadsTableUpdateCompanionBuilder,
          (Pad, $$PadsTableReferences),
          Pad,
          PrefetchHooks Function({bool collectionId, bool soundId})
        > {
  $$PadsTableTableManager(_$AppDatabase db, $PadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> collectionId = const Value.absent(),
                Value<int> slot = const Value.absent(),
                Value<int> soundId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<PadColor> color = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<bool> loop = const Value.absent(),
              }) => PadsCompanion(
                id: id,
                collectionId: collectionId,
                slot: slot,
                soundId: soundId,
                label: label,
                color: color,
                icon: icon,
                volume: volume,
                loop: loop,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int collectionId,
                required int slot,
                required int soundId,
                required String label,
                required PadColor color,
                required String icon,
                Value<double> volume = const Value.absent(),
                Value<bool> loop = const Value.absent(),
              }) => PadsCompanion.insert(
                id: id,
                collectionId: collectionId,
                slot: slot,
                soundId: soundId,
                label: label,
                color: color,
                icon: icon,
                volume: volume,
                loop: loop,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PadsTable, Pad>(table),
                  $$PadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({collectionId = false, soundId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (collectionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.collectionId,
                                referencedTable: $$PadsTableReferences
                                    ._collectionIdTable(db),
                                referencedColumn: $$PadsTableReferences
                                    ._collectionIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (soundId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.soundId,
                                referencedTable: $$PadsTableReferences
                                    ._soundIdTable(db),
                                referencedColumn: $$PadsTableReferences
                                    ._soundIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PadsTable,
      Pad,
      $$PadsTableFilterComposer,
      $$PadsTableOrderingComposer,
      $$PadsTableAnnotationComposer,
      $$PadsTableCreateCompanionBuilder,
      $$PadsTableUpdateCompanionBuilder,
      (Pad, $$PadsTableReferences),
      Pad,
      PrefetchHooks Function({bool collectionId, bool soundId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$SoundsTableTableManager get sounds =>
      $$SoundsTableTableManager(_db, _db.sounds);
  $$PadsTableTableManager get pads => $$PadsTableTableManager(_db, _db.pads);
}
