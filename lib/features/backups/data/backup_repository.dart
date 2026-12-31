import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/features/backups/data/backup_database.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

final backupDatabaseProvider = Provider<BackupDatabase>((ref) {
  final database = BackupDatabase();
  ref.onDispose(database.close);
  return database;
});

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepository(ref.watch(backupDatabaseProvider)),
);

/// Persistent SQLite backup and rollback store.
class BackupRepository {
  BackupRepository(this._db);

  final BackupDatabase _db;

  $TimestampBackupsTable get _table => _db.timestampBackups;

  /// Returns the row id so a failed write can discard its own backup.
  Future<int> insertEntry(BackupEntry entry) => _db
      .into(_table)
      .insert(
        TimestampBackupsCompanion.insert(
          id: Value.absentIfNull(entry.id),
          sessionId: entry.sessionId,
          filePath: entry.filePath,
          originalTimestampMs: entry.originalTimestampMs,
          newTimestampMs: entry.newTimestampMs,
          operationType: entry.operationType,
          operationDateMs: entry.operationDateMs,
          originalSizeBytes: entry.originalSizeBytes,
          savedSizeBytes: Value(entry.savedSizeBytes),
          restored: Value(entry.restored),
          exifBackup: Value(entry.exifBackup),
        ),
      );

  Future<void> deleteEntry(int id) =>
      (_db.delete(_table)..where((t) => t.id.equals(id))).go();

  Future<void> setSavedSize(int id, int size) =>
      _update(id, TimestampBackupsCompanion(savedSizeBytes: Value(size)));

  Future<void> markRestored(int id) =>
      _update(id, const TimestampBackupsCompanion(restored: Value(true)));

  Future<void> _update(int id, TimestampBackupsCompanion values) =>
      (_db.update(_table)..where((t) => t.id.equals(id))).write(values);

  /// The newest change to [filePath] before row [beforeId] not yet undone.
  Future<BackupEntry?> previousPending(
    String filePath, {
    required int beforeId,
  }) async {
    final query = _db.select(_table)
      ..where(
        (t) =>
            t.filePath.equals(filePath) &
            t.id.isSmallerThanValue(beforeId) &
            t.restored.equals(false),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _toEntry(row);
  }

  Future<List<BackupSessionSummary>> listSessions() async {
    final latest = _table.operationDateMs.max();
    final files = countAll();
    final restored = countAll(filter: _table.restored.equals(true));
    final query = _db.selectOnly(_table)
      ..addColumns([
        _table.sessionId,
        _table.operationType,
        latest,
        files,
        restored,
      ])
      ..groupBy([_table.sessionId])
      ..orderBy([OrderingTerm.desc(latest)]);

    final rows = await query.get();
    return [
      for (final row in rows)
        BackupSessionSummary(
          sessionId: row.read(_table.sessionId)!,
          operationType: row.read(_table.operationType)!,
          operationDateMs: row.read(latest)!,
          fileCount: row.read(files)!,
          restoredCount: row.read(restored)!,
        ),
    ];
  }

  Future<List<BackupEntry>> entriesForSession(String sessionId) async {
    final query = _db.select(_table)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    final rows = await query.get();
    return rows.map(_toEntry).toList();
  }

  Future<void> deleteSession(String sessionId) =>
      (_db.delete(_table)..where((t) => t.sessionId.equals(sessionId))).go();

  BackupEntry _toEntry(BackupRow row) => BackupEntry(
    id: row.id,
    sessionId: row.sessionId,
    filePath: row.filePath,
    originalTimestampMs: row.originalTimestampMs,
    newTimestampMs: row.newTimestampMs,
    operationType: row.operationType,
    operationDateMs: row.operationDateMs,
    originalSizeBytes: row.originalSizeBytes,
    savedSizeBytes: row.savedSizeBytes,
    restored: row.restored,
    exifBackup: row.exifBackup,
  );
}
