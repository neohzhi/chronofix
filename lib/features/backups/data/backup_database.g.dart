// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_database.dart';

// ignore_for_file: type=lint
class $TimestampBackupsTable extends TimestampBackups
    with TableInfo<$TimestampBackupsTable, BackupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimestampBackupsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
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
  static const VerificationMeta _originalTimestampMsMeta =
      const VerificationMeta('originalTimestampMs');
  @override
  late final GeneratedColumn<int> originalTimestampMs = GeneratedColumn<int>(
    'original_timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newTimestampMsMeta = const VerificationMeta(
    'newTimestampMs',
  );
  @override
  late final GeneratedColumn<int> newTimestampMs = GeneratedColumn<int>(
    'new_timestamp_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationTypeMeta = const VerificationMeta(
    'operationType',
  );
  @override
  late final GeneratedColumn<String> operationType = GeneratedColumn<String>(
    'operation_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationDateMsMeta = const VerificationMeta(
    'operationDateMs',
  );
  @override
  late final GeneratedColumn<int> operationDateMs = GeneratedColumn<int>(
    'operation_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalSizeBytesMeta = const VerificationMeta(
    'originalSizeBytes',
  );
  @override
  late final GeneratedColumn<int> originalSizeBytes = GeneratedColumn<int>(
    'original_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedSizeBytesMeta = const VerificationMeta(
    'savedSizeBytes',
  );
  @override
  late final GeneratedColumn<int> savedSizeBytes = GeneratedColumn<int>(
    'saved_size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restoredMeta = const VerificationMeta(
    'restored',
  );
  @override
  late final GeneratedColumn<bool> restored = GeneratedColumn<bool>(
    'restored',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restored" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _exifBackupMeta = const VerificationMeta(
    'exifBackup',
  );
  @override
  late final GeneratedColumn<String> exifBackup = GeneratedColumn<String>(
    'exif_backup',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    filePath,
    originalTimestampMs,
    newTimestampMs,
    operationType,
    operationDateMs,
    originalSizeBytes,
    savedSizeBytes,
    restored,
    exifBackup,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timestamp_backup';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('original_timestamp_ms')) {
      context.handle(
        _originalTimestampMsMeta,
        originalTimestampMs.isAcceptableOrUnknown(
          data['original_timestamp_ms']!,
          _originalTimestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalTimestampMsMeta);
    }
    if (data.containsKey('new_timestamp_ms')) {
      context.handle(
        _newTimestampMsMeta,
        newTimestampMs.isAcceptableOrUnknown(
          data['new_timestamp_ms']!,
          _newTimestampMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newTimestampMsMeta);
    }
    if (data.containsKey('operation_type')) {
      context.handle(
        _operationTypeMeta,
        operationType.isAcceptableOrUnknown(
          data['operation_type']!,
          _operationTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationTypeMeta);
    }
    if (data.containsKey('operation_date_ms')) {
      context.handle(
        _operationDateMsMeta,
        operationDateMs.isAcceptableOrUnknown(
          data['operation_date_ms']!,
          _operationDateMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationDateMsMeta);
    }
    if (data.containsKey('original_size_bytes')) {
      context.handle(
        _originalSizeBytesMeta,
        originalSizeBytes.isAcceptableOrUnknown(
          data['original_size_bytes']!,
          _originalSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalSizeBytesMeta);
    }
    if (data.containsKey('saved_size_bytes')) {
      context.handle(
        _savedSizeBytesMeta,
        savedSizeBytes.isAcceptableOrUnknown(
          data['saved_size_bytes']!,
          _savedSizeBytesMeta,
        ),
      );
    }
    if (data.containsKey('restored')) {
      context.handle(
        _restoredMeta,
        restored.isAcceptableOrUnknown(data['restored']!, _restoredMeta),
      );
    }
    if (data.containsKey('exif_backup')) {
      context.handle(
        _exifBackupMeta,
        exifBackup.isAcceptableOrUnknown(data['exif_backup']!, _exifBackupMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      originalTimestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_timestamp_ms'],
      )!,
      newTimestampMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_timestamp_ms'],
      )!,
      operationType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_type'],
      )!,
      operationDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}operation_date_ms'],
      )!,
      originalSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_size_bytes'],
      )!,
      savedSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_size_bytes'],
      ),
      restored: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}restored'],
      )!,
      exifBackup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exif_backup'],
      ),
    );
  }

  @override
  $TimestampBackupsTable createAlias(String alias) {
    return $TimestampBackupsTable(attachedDatabase, alias);
  }
}

class BackupRow extends DataClass implements Insertable<BackupRow> {
  final int id;
  final String sessionId;
  final String filePath;
  final int originalTimestampMs;
  final int newTimestampMs;
  final String operationType;
  final int operationDateMs;
  final int originalSizeBytes;
  final int? savedSizeBytes;
  final bool restored;
  final String? exifBackup;
  const BackupRow({
    required this.id,
    required this.sessionId,
    required this.filePath,
    required this.originalTimestampMs,
    required this.newTimestampMs,
    required this.operationType,
    required this.operationDateMs,
    required this.originalSizeBytes,
    this.savedSizeBytes,
    required this.restored,
    this.exifBackup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['file_path'] = Variable<String>(filePath);
    map['original_timestamp_ms'] = Variable<int>(originalTimestampMs);
    map['new_timestamp_ms'] = Variable<int>(newTimestampMs);
    map['operation_type'] = Variable<String>(operationType);
    map['operation_date_ms'] = Variable<int>(operationDateMs);
    map['original_size_bytes'] = Variable<int>(originalSizeBytes);
    if (!nullToAbsent || savedSizeBytes != null) {
      map['saved_size_bytes'] = Variable<int>(savedSizeBytes);
    }
    map['restored'] = Variable<bool>(restored);
    if (!nullToAbsent || exifBackup != null) {
      map['exif_backup'] = Variable<String>(exifBackup);
    }
    return map;
  }

  TimestampBackupsCompanion toCompanion(bool nullToAbsent) {
    return TimestampBackupsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      filePath: Value(filePath),
      originalTimestampMs: Value(originalTimestampMs),
      newTimestampMs: Value(newTimestampMs),
      operationType: Value(operationType),
      operationDateMs: Value(operationDateMs),
      originalSizeBytes: Value(originalSizeBytes),
      savedSizeBytes: savedSizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(savedSizeBytes),
      restored: Value(restored),
      exifBackup: exifBackup == null && nullToAbsent
          ? const Value.absent()
          : Value(exifBackup),
    );
  }

  factory BackupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      originalTimestampMs: serializer.fromJson<int>(
        json['originalTimestampMs'],
      ),
      newTimestampMs: serializer.fromJson<int>(json['newTimestampMs']),
      operationType: serializer.fromJson<String>(json['operationType']),
      operationDateMs: serializer.fromJson<int>(json['operationDateMs']),
      originalSizeBytes: serializer.fromJson<int>(json['originalSizeBytes']),
      savedSizeBytes: serializer.fromJson<int?>(json['savedSizeBytes']),
      restored: serializer.fromJson<bool>(json['restored']),
      exifBackup: serializer.fromJson<String?>(json['exifBackup']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'filePath': serializer.toJson<String>(filePath),
      'originalTimestampMs': serializer.toJson<int>(originalTimestampMs),
      'newTimestampMs': serializer.toJson<int>(newTimestampMs),
      'operationType': serializer.toJson<String>(operationType),
      'operationDateMs': serializer.toJson<int>(operationDateMs),
      'originalSizeBytes': serializer.toJson<int>(originalSizeBytes),
      'savedSizeBytes': serializer.toJson<int?>(savedSizeBytes),
      'restored': serializer.toJson<bool>(restored),
      'exifBackup': serializer.toJson<String?>(exifBackup),
    };
  }

  BackupRow copyWith({
    int? id,
    String? sessionId,
    String? filePath,
    int? originalTimestampMs,
    int? newTimestampMs,
    String? operationType,
    int? operationDateMs,
    int? originalSizeBytes,
    Value<int?> savedSizeBytes = const Value.absent(),
    bool? restored,
    Value<String?> exifBackup = const Value.absent(),
  }) => BackupRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    filePath: filePath ?? this.filePath,
    originalTimestampMs: originalTimestampMs ?? this.originalTimestampMs,
    newTimestampMs: newTimestampMs ?? this.newTimestampMs,
    operationType: operationType ?? this.operationType,
    operationDateMs: operationDateMs ?? this.operationDateMs,
    originalSizeBytes: originalSizeBytes ?? this.originalSizeBytes,
    savedSizeBytes: savedSizeBytes.present
        ? savedSizeBytes.value
        : this.savedSizeBytes,
    restored: restored ?? this.restored,
    exifBackup: exifBackup.present ? exifBackup.value : this.exifBackup,
  );
  BackupRow copyWithCompanion(TimestampBackupsCompanion data) {
    return BackupRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      originalTimestampMs: data.originalTimestampMs.present
          ? data.originalTimestampMs.value
          : this.originalTimestampMs,
      newTimestampMs: data.newTimestampMs.present
          ? data.newTimestampMs.value
          : this.newTimestampMs,
      operationType: data.operationType.present
          ? data.operationType.value
          : this.operationType,
      operationDateMs: data.operationDateMs.present
          ? data.operationDateMs.value
          : this.operationDateMs,
      originalSizeBytes: data.originalSizeBytes.present
          ? data.originalSizeBytes.value
          : this.originalSizeBytes,
      savedSizeBytes: data.savedSizeBytes.present
          ? data.savedSizeBytes.value
          : this.savedSizeBytes,
      restored: data.restored.present ? data.restored.value : this.restored,
      exifBackup: data.exifBackup.present
          ? data.exifBackup.value
          : this.exifBackup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('filePath: $filePath, ')
          ..write('originalTimestampMs: $originalTimestampMs, ')
          ..write('newTimestampMs: $newTimestampMs, ')
          ..write('operationType: $operationType, ')
          ..write('operationDateMs: $operationDateMs, ')
          ..write('originalSizeBytes: $originalSizeBytes, ')
          ..write('savedSizeBytes: $savedSizeBytes, ')
          ..write('restored: $restored, ')
          ..write('exifBackup: $exifBackup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    filePath,
    originalTimestampMs,
    newTimestampMs,
    operationType,
    operationDateMs,
    originalSizeBytes,
    savedSizeBytes,
    restored,
    exifBackup,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.filePath == this.filePath &&
          other.originalTimestampMs == this.originalTimestampMs &&
          other.newTimestampMs == this.newTimestampMs &&
          other.operationType == this.operationType &&
          other.operationDateMs == this.operationDateMs &&
          other.originalSizeBytes == this.originalSizeBytes &&
          other.savedSizeBytes == this.savedSizeBytes &&
          other.restored == this.restored &&
          other.exifBackup == this.exifBackup);
}

class TimestampBackupsCompanion extends UpdateCompanion<BackupRow> {
  final Value<int> id;
  final Value<String> sessionId;
  final Value<String> filePath;
  final Value<int> originalTimestampMs;
  final Value<int> newTimestampMs;
  final Value<String> operationType;
  final Value<int> operationDateMs;
  final Value<int> originalSizeBytes;
  final Value<int?> savedSizeBytes;
  final Value<bool> restored;
  final Value<String?> exifBackup;
  const TimestampBackupsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.originalTimestampMs = const Value.absent(),
    this.newTimestampMs = const Value.absent(),
    this.operationType = const Value.absent(),
    this.operationDateMs = const Value.absent(),
    this.originalSizeBytes = const Value.absent(),
    this.savedSizeBytes = const Value.absent(),
    this.restored = const Value.absent(),
    this.exifBackup = const Value.absent(),
  });
  TimestampBackupsCompanion.insert({
    this.id = const Value.absent(),
    required String sessionId,
    required String filePath,
    required int originalTimestampMs,
    required int newTimestampMs,
    required String operationType,
    required int operationDateMs,
    required int originalSizeBytes,
    this.savedSizeBytes = const Value.absent(),
    this.restored = const Value.absent(),
    this.exifBackup = const Value.absent(),
  }) : sessionId = Value(sessionId),
       filePath = Value(filePath),
       originalTimestampMs = Value(originalTimestampMs),
       newTimestampMs = Value(newTimestampMs),
       operationType = Value(operationType),
       operationDateMs = Value(operationDateMs),
       originalSizeBytes = Value(originalSizeBytes);
  static Insertable<BackupRow> custom({
    Expression<int>? id,
    Expression<String>? sessionId,
    Expression<String>? filePath,
    Expression<int>? originalTimestampMs,
    Expression<int>? newTimestampMs,
    Expression<String>? operationType,
    Expression<int>? operationDateMs,
    Expression<int>? originalSizeBytes,
    Expression<int>? savedSizeBytes,
    Expression<bool>? restored,
    Expression<String>? exifBackup,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (filePath != null) 'file_path': filePath,
      if (originalTimestampMs != null)
        'original_timestamp_ms': originalTimestampMs,
      if (newTimestampMs != null) 'new_timestamp_ms': newTimestampMs,
      if (operationType != null) 'operation_type': operationType,
      if (operationDateMs != null) 'operation_date_ms': operationDateMs,
      if (originalSizeBytes != null) 'original_size_bytes': originalSizeBytes,
      if (savedSizeBytes != null) 'saved_size_bytes': savedSizeBytes,
      if (restored != null) 'restored': restored,
      if (exifBackup != null) 'exif_backup': exifBackup,
    });
  }

  TimestampBackupsCompanion copyWith({
    Value<int>? id,
    Value<String>? sessionId,
    Value<String>? filePath,
    Value<int>? originalTimestampMs,
    Value<int>? newTimestampMs,
    Value<String>? operationType,
    Value<int>? operationDateMs,
    Value<int>? originalSizeBytes,
    Value<int?>? savedSizeBytes,
    Value<bool>? restored,
    Value<String?>? exifBackup,
  }) {
    return TimestampBackupsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      filePath: filePath ?? this.filePath,
      originalTimestampMs: originalTimestampMs ?? this.originalTimestampMs,
      newTimestampMs: newTimestampMs ?? this.newTimestampMs,
      operationType: operationType ?? this.operationType,
      operationDateMs: operationDateMs ?? this.operationDateMs,
      originalSizeBytes: originalSizeBytes ?? this.originalSizeBytes,
      savedSizeBytes: savedSizeBytes ?? this.savedSizeBytes,
      restored: restored ?? this.restored,
      exifBackup: exifBackup ?? this.exifBackup,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (originalTimestampMs.present) {
      map['original_timestamp_ms'] = Variable<int>(originalTimestampMs.value);
    }
    if (newTimestampMs.present) {
      map['new_timestamp_ms'] = Variable<int>(newTimestampMs.value);
    }
    if (operationType.present) {
      map['operation_type'] = Variable<String>(operationType.value);
    }
    if (operationDateMs.present) {
      map['operation_date_ms'] = Variable<int>(operationDateMs.value);
    }
    if (originalSizeBytes.present) {
      map['original_size_bytes'] = Variable<int>(originalSizeBytes.value);
    }
    if (savedSizeBytes.present) {
      map['saved_size_bytes'] = Variable<int>(savedSizeBytes.value);
    }
    if (restored.present) {
      map['restored'] = Variable<bool>(restored.value);
    }
    if (exifBackup.present) {
      map['exif_backup'] = Variable<String>(exifBackup.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimestampBackupsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('filePath: $filePath, ')
          ..write('originalTimestampMs: $originalTimestampMs, ')
          ..write('newTimestampMs: $newTimestampMs, ')
          ..write('operationType: $operationType, ')
          ..write('operationDateMs: $operationDateMs, ')
          ..write('originalSizeBytes: $originalSizeBytes, ')
          ..write('savedSizeBytes: $savedSizeBytes, ')
          ..write('restored: $restored, ')
          ..write('exifBackup: $exifBackup')
          ..write(')'))
        .toString();
  }
}

abstract class _$BackupDatabase extends GeneratedDatabase {
  _$BackupDatabase(QueryExecutor e) : super(e);
  $BackupDatabaseManager get managers => $BackupDatabaseManager(this);
  late final $TimestampBackupsTable timestampBackups = $TimestampBackupsTable(
    this,
  );
  late final Index idxBackupSession = Index(
    'idx_backup_session',
    'CREATE INDEX idx_backup_session ON timestamp_backup (session_id)',
  );
  late final Index idxBackupPath = Index(
    'idx_backup_path',
    'CREATE INDEX idx_backup_path ON timestamp_backup (file_path)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    timestampBackups,
    idxBackupSession,
    idxBackupPath,
  ];
}

typedef $$TimestampBackupsTableCreateCompanionBuilder =
    TimestampBackupsCompanion Function({
      Value<int> id,
      required String sessionId,
      required String filePath,
      required int originalTimestampMs,
      required int newTimestampMs,
      required String operationType,
      required int operationDateMs,
      required int originalSizeBytes,
      Value<int?> savedSizeBytes,
      Value<bool> restored,
      Value<String?> exifBackup,
    });
typedef $$TimestampBackupsTableUpdateCompanionBuilder =
    TimestampBackupsCompanion Function({
      Value<int> id,
      Value<String> sessionId,
      Value<String> filePath,
      Value<int> originalTimestampMs,
      Value<int> newTimestampMs,
      Value<String> operationType,
      Value<int> operationDateMs,
      Value<int> originalSizeBytes,
      Value<int?> savedSizeBytes,
      Value<bool> restored,
      Value<String?> exifBackup,
    });

class $$TimestampBackupsTableFilterComposer
    extends Composer<_$BackupDatabase, $TimestampBackupsTable> {
  $$TimestampBackupsTableFilterComposer({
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

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalTimestampMs => $composableBuilder(
    column: $table.originalTimestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newTimestampMs => $composableBuilder(
    column: $table.newTimestampMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get operationDateMs => $composableBuilder(
    column: $table.operationDateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalSizeBytes => $composableBuilder(
    column: $table.originalSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedSizeBytes => $composableBuilder(
    column: $table.savedSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restored => $composableBuilder(
    column: $table.restored,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exifBackup => $composableBuilder(
    column: $table.exifBackup,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TimestampBackupsTableOrderingComposer
    extends Composer<_$BackupDatabase, $TimestampBackupsTable> {
  $$TimestampBackupsTableOrderingComposer({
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

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalTimestampMs => $composableBuilder(
    column: $table.originalTimestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newTimestampMs => $composableBuilder(
    column: $table.newTimestampMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get operationDateMs => $composableBuilder(
    column: $table.operationDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalSizeBytes => $composableBuilder(
    column: $table.originalSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedSizeBytes => $composableBuilder(
    column: $table.savedSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restored => $composableBuilder(
    column: $table.restored,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exifBackup => $composableBuilder(
    column: $table.exifBackup,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TimestampBackupsTableAnnotationComposer
    extends Composer<_$BackupDatabase, $TimestampBackupsTable> {
  $$TimestampBackupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get originalTimestampMs => $composableBuilder(
    column: $table.originalTimestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newTimestampMs => $composableBuilder(
    column: $table.newTimestampMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationType => $composableBuilder(
    column: $table.operationType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get operationDateMs => $composableBuilder(
    column: $table.operationDateMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalSizeBytes => $composableBuilder(
    column: $table.originalSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedSizeBytes => $composableBuilder(
    column: $table.savedSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restored =>
      $composableBuilder(column: $table.restored, builder: (column) => column);

  GeneratedColumn<String> get exifBackup => $composableBuilder(
    column: $table.exifBackup,
    builder: (column) => column,
  );
}

class $$TimestampBackupsTableTableManager
    extends
        RootTableManager<
          _$BackupDatabase,
          $TimestampBackupsTable,
          BackupRow,
          $$TimestampBackupsTableFilterComposer,
          $$TimestampBackupsTableOrderingComposer,
          $$TimestampBackupsTableAnnotationComposer,
          $$TimestampBackupsTableCreateCompanionBuilder,
          $$TimestampBackupsTableUpdateCompanionBuilder,
          (
            BackupRow,
            BaseReferences<_$BackupDatabase, $TimestampBackupsTable, BackupRow>,
          ),
          BackupRow,
          PrefetchHooks Function()
        > {
  $$TimestampBackupsTableTableManager(
    _$BackupDatabase db,
    $TimestampBackupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimestampBackupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimestampBackupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimestampBackupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<int> originalTimestampMs = const Value.absent(),
                Value<int> newTimestampMs = const Value.absent(),
                Value<String> operationType = const Value.absent(),
                Value<int> operationDateMs = const Value.absent(),
                Value<int> originalSizeBytes = const Value.absent(),
                Value<int?> savedSizeBytes = const Value.absent(),
                Value<bool> restored = const Value.absent(),
                Value<String?> exifBackup = const Value.absent(),
              }) => TimestampBackupsCompanion(
                id: id,
                sessionId: sessionId,
                filePath: filePath,
                originalTimestampMs: originalTimestampMs,
                newTimestampMs: newTimestampMs,
                operationType: operationType,
                operationDateMs: operationDateMs,
                originalSizeBytes: originalSizeBytes,
                savedSizeBytes: savedSizeBytes,
                restored: restored,
                exifBackup: exifBackup,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sessionId,
                required String filePath,
                required int originalTimestampMs,
                required int newTimestampMs,
                required String operationType,
                required int operationDateMs,
                required int originalSizeBytes,
                Value<int?> savedSizeBytes = const Value.absent(),
                Value<bool> restored = const Value.absent(),
                Value<String?> exifBackup = const Value.absent(),
              }) => TimestampBackupsCompanion.insert(
                id: id,
                sessionId: sessionId,
                filePath: filePath,
                originalTimestampMs: originalTimestampMs,
                newTimestampMs: newTimestampMs,
                operationType: operationType,
                operationDateMs: operationDateMs,
                originalSizeBytes: originalSizeBytes,
                savedSizeBytes: savedSizeBytes,
                restored: restored,
                exifBackup: exifBackup,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimestampBackupsTable, BackupRow>(table),
                  BaseReferences<
                    _$BackupDatabase,
                    $TimestampBackupsTable,
                    BackupRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TimestampBackupsTableProcessedTableManager =
    ProcessedTableManager<
      _$BackupDatabase,
      $TimestampBackupsTable,
      BackupRow,
      $$TimestampBackupsTableFilterComposer,
      $$TimestampBackupsTableOrderingComposer,
      $$TimestampBackupsTableAnnotationComposer,
      $$TimestampBackupsTableCreateCompanionBuilder,
      $$TimestampBackupsTableUpdateCompanionBuilder,
      (
        BackupRow,
        BaseReferences<_$BackupDatabase, $TimestampBackupsTable, BackupRow>,
      ),
      BackupRow,
      PrefetchHooks Function()
    >;

class $BackupDatabaseManager {
  final _$BackupDatabase _db;
  $BackupDatabaseManager(this._db);
  $$TimestampBackupsTableTableManager get timestampBackups =>
      $$TimestampBackupsTableTableManager(_db, _db.timestampBackups);
}
