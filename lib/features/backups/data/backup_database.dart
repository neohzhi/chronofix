import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'backup_database.g.dart';

/// One row per file changed by a save, kept so Undo can put it back.
@DataClassName('BackupRow')
@TableIndex(name: 'idx_backup_session', columns: {#sessionId})
@TableIndex(name: 'idx_backup_path', columns: {#filePath})
class TimestampBackups extends Table {
  @override
  String get tableName => 'timestamp_backup';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  TextColumn get filePath => text()();

  // Milliseconds since epoch. Drift's DateTime columns keep whole seconds by
  // default, and Undo has to restore the exact timestamp.
  IntColumn get originalTimestampMs => integer()();
  IntColumn get newTimestampMs => integer()();
  TextColumn get operationType => text()();
  IntColumn get operationDateMs => integer()();
  IntColumn get originalSizeBytes => integer()();
  IntColumn get savedSizeBytes => integer().nullable()();
  BoolColumn get restored => boolean().withDefault(const Constant(false))();
  TextColumn get exifBackup => text().nullable()();
}

@DriftDatabase(tables: [TimestampBackups])
class BackupDatabase extends _$BackupDatabase {
  BackupDatabase() : super(_openConnection());

  /// For tests: `BackupDatabase.forTesting(NativeDatabase.memory())`.
  BackupDatabase.forTesting(super.executor);

  /// Version 1 is the first release schema. Once a build has shipped, every
  /// schema change needs a version bump and an `onUpgrade` step.
  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() => LazyDatabase(() async {
  final directory = await getApplicationSupportDirectory();
  return NativeDatabase.createInBackground(
    File(p.join(directory.path, 'chronofix_backups.db')),
  );
});
