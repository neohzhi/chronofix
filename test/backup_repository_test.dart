import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/backups/data/backup_database.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';

void main() {
  late BackupDatabase database;
  late BackupRepository backups;

  setUp(() {
    database = BackupDatabase.forTesting(NativeDatabase.memory());
    backups = BackupRepository(database);
  });
  tearDown(() => database.close());

  BackupEntry entry({
    String session = 's1',
    String path = 'a.jpg',
    int operationDate = 1000,
  }) => BackupEntry(
    sessionId: session,
    filePath: path,
    originalTimestampMs: 1234567,
    newTimestampMs: 7654321,
    operationType: 'filename',
    operationDateMs: operationDate,
    originalSizeBytes: 10,
    exifBackup: '{"DateTime":null}',
  );

  test('keeps every field, including milliseconds', () async {
    final id = await backups.insertEntry(entry());
    final saved = (await backups.entriesForSession('s1')).single;

    expect(saved.id, id);
    expect(saved.filePath, 'a.jpg');
    expect(saved.originalTimestampMs, 1234567);
    expect(saved.newTimestampMs, 7654321);
    expect(saved.operationType, 'filename');
    expect(saved.operationDateMs, 1000);
    expect(saved.originalSizeBytes, 10);
    expect(saved.savedSizeBytes, isNull);
    expect(saved.restored, isFalse);
    expect(saved.exifBackup, '{"DateTime":null}');
  });

  test('updates only the chosen row', () async {
    final first = await backups.insertEntry(entry());
    await backups.insertEntry(entry(path: 'b.jpg'));

    await backups.setSavedSize(first, 20);
    await backups.markRestored(first);

    final rows = await backups.entriesForSession('s1');
    expect(rows.map((e) => e.savedSizeBytes), [20, null]);
    expect(rows.map((e) => e.restored), [true, false]);
  });

  test('finds the newest earlier change that is not undone', () async {
    final first = await backups.insertEntry(entry());
    final second = await backups.insertEntry(entry(session: 's2'));
    final third = await backups.insertEntry(entry(session: 's3'));
    await backups.insertEntry(entry(path: 'b.jpg'));

    Future<int?> before(int id) async =>
        (await backups.previousPending('a.jpg', beforeId: id))?.id;

    expect(await before(third), second);
    await backups.markRestored(second);
    expect(await before(third), first);
    expect(await before(first), isNull);
  });

  test('summarises sessions, newest first, and deletes one', () async {
    final old = await backups.insertEntry(entry());
    await backups.insertEntry(entry(path: 'b.jpg'));
    await backups.insertEntry(entry(session: 's2', operationDate: 2000));
    await backups.markRestored(old);

    final sessions = await backups.listSessions();
    expect(sessions.map((s) => s.sessionId), ['s2', 's1']);
    expect(sessions.map((s) => s.fileCount), [1, 2]);
    expect(sessions.map((s) => s.restoredCount), [0, 1]);

    await backups.deleteSession('s1');
    expect((await backups.listSessions()).single.sessionId, 's2');
  });

  test('deletes a single row', () async {
    final id = await backups.insertEntry(entry());
    await backups.deleteEntry(id);

    expect(await backups.listSessions(), isEmpty);
  });
}
