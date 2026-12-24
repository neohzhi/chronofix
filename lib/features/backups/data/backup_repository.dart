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
    final dbPath = p.join(dbDir, 'chronofix_backups.db');
    _db = await openDatabase(
      dbPath,
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE `$_tableName` ADD COLUMN `exifBackup` TEXT',
          );
        }
      },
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
            `exifDateTime` TEXT,
            `exifDateTimeOriginal` TEXT,
            `exifDateTimeDigitized` TEXT,
            `exifBackup` TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_backup_session ON `$_tableName`(`sessionId`)',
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

  Future<List<BackupSessionSummary>> listSessions() async {
    final db = await _database();
    final rows = await db.rawQuery('''
      SELECT sessionId, operationType, MAX(operationDate) AS operationDate, COUNT(*) AS fileCount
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
