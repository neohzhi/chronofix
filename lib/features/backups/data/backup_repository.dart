import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepository(),
);

/// Persistent SQLite backup & rollback store.
/// Schema mirrors safe per-session timestamp backup (`timestamp_backup`).
class BackupRepository {
  BackupRepository({Database? testDb}) : _db = testDb;

  Database? _db;
  static const String _tableName = 'timestamp_backup';

  Future<Database> _database() async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    // Not `chronofix_backups.db`: test installs hold that one at version 2,
    // and reusing it would keep the old columns.
    final dbPath = p.join(dbDir, 'chronofix_undo.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS `$_tableName` (
            `id` INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
            `sessionId` TEXT NOT NULL,
            `filePath` TEXT NOT NULL,
            `originalTimestamp` INTEGER NOT NULL,
            `newTimestamp` INTEGER NOT NULL,
            `operationType` TEXT NOT NULL,
            `operationDate` INTEGER NOT NULL,
            `originalSize` INTEGER NOT NULL,
            `savedSize` INTEGER,
            `restored` INTEGER NOT NULL DEFAULT 0,
            `exifBackup` TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_backup_session ON `$_tableName`(`sessionId`)',
        );
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_backup_path ON `$_tableName`(`filePath`)',
        );
      },
    );
    return _db!;
  }

  /// Returns the row id so a failed write can discard its own backup.
  Future<int> insertEntry(BackupEntry entry) async {
    final db = await _database();
    return db.insert(_tableName, entry.toMap());
  }

  Future<void> deleteEntry(int id) async {
    final db = await _database();
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSavedSize(int id, int size) async {
    final db = await _database();
    await db.update(
      _tableName,
      {'savedSize': size},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markRestored(int id) async {
    final db = await _database();
    await db.update(
      _tableName,
      {'restored': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// The newest change to [filePath] before row [beforeId] not yet undone.
  Future<BackupEntry?> previousPending(
    String filePath, {
    required int beforeId,
  }) async {
    final db = await _database();
    final rows = await db.query(
      _tableName,
      where: 'filePath = ? AND id < ? AND restored = 0',
      whereArgs: [filePath, beforeId],
      orderBy: 'id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : BackupEntry.fromMap(rows.first);
  }

  Future<List<BackupSessionSummary>> listSessions() async {
    final db = await _database();
    final rows = await db.rawQuery('''
      SELECT sessionId, operationType, MAX(operationDate) AS operationDate,
        COUNT(*) AS fileCount, SUM(restored) AS restoredCount
      FROM `$_tableName`
      GROUP BY sessionId
      ORDER BY operationDate DESC
    ''');

    return rows
        .map(
          (r) => BackupSessionSummary(
            sessionId: r['sessionId'] as String? ?? '',
            operationType: r['operationType'] as String? ?? 'unknown',
            operationDateMs: (r['operationDate'] as num?)?.toInt() ?? 0,
            fileCount: (r['fileCount'] as num?)?.toInt() ?? 0,
            restoredCount: (r['restoredCount'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  Future<List<BackupEntry>> entriesForSession(String sessionId) async {
    final db = await _database();
    final rows = await db.query(
      _tableName,
      where: 'sessionId = ?',
      whereArgs: [sessionId],
      orderBy: 'id ASC',
    );
    return rows.map(BackupEntry.fromMap).toList();
  }

  Future<void> deleteSession(String sessionId) async {
    final db = await _database();
    await db.delete(_tableName, where: 'sessionId = ?', whereArgs: [sessionId]);
  }
}
