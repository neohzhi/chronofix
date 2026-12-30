import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/core/job/cancellation_token.dart';
import 'package:chronofix/features/backups/domain/backup_models.dart';
import 'package:chronofix/features/media/data/timestamp_writer.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';
import 'package:chronofix/features/media/domain/media_item.dart';

import 'fakes.dart';

/// Rewriting tags changes the file size on a device, so this one does too.
class _GrowingPlatform extends FakePlatform {
  var failAfterWriting = false;

  @override
  Future<void> writeExif(String path, Map<String, String?> values) async {
    await super.writeExif(path, values);
    await File(path).writeAsString('tag', mode: FileMode.append);
    if (failAfterWriting) throw Exception('lost power');
  }
}

void main() {
  late Directory dir;
  late File photo;
  late FakeBackups backups;
  late _GrowingPlatform platform;
  late TimestampWriter writer;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('chronofix_undo_');
    photo = File('${dir.path}/a.jpg')..writeAsStringSync('x');
    photo.setLastModifiedSync(DateTime(2015));
    backups = FakeBackups();
    platform = _GrowingPlatform();
    writer = TimestampWriter(backups, platform);
  });

  tearDown(() async => dir.delete(recursive: true));

  Future<FixBatchResult> save(DateTime date) async {
    // Sessions are named by the millisecond.
    await Future<void>.delayed(const Duration(milliseconds: 2));
    return writer.apply(
      [
        MediaItem(
          path: photo.path,
          name: 'a.jpg',
          extension: '.jpg',
          kind: MediaKind.image,
          sizeBytes: photo.lengthSync(),
          fileModified: photo.statSync().modified,
          proposedDate: date,
          dateSource: DateSource.manual,
          status: ItemStatus.ready,
        ),
      ],
      operationType: 'test',
      createBackup: true,
      writeExif: true,
      cancelToken: CancellationToken(),
    );
  }

  Future<FixBatchResult> undo(FixBatchResult saved) =>
      writer.restore(saved.sessionId!, cancelToken: CancellationToken());

  int year() => photo.statSync().modified.year;

  test('a save records both sizes', () async {
    await save(DateTime(2020));

    final row = backups.rows.values.single;
    expect(row.originalSizeBytes, 1);
    expect(row.savedSizeBytes, photo.lengthSync());
    expect(row.restored, isFalse);
  });

  test('a file changed after the save is skipped and stays undoable', () async {
    final saved = await save(DateTime(2020));
    final bytes = photo.readAsBytesSync();
    photo.writeAsStringSync('edited elsewhere');
    final editedTags = {...platform.tags[photo.path]!};

    final result = await undo(saved);

    expect(result.skipped, hasLength(1));
    expect(result.updated, 0);
    expect(result.failed, 0);
    expect(platform.tags[photo.path], editedTags);
    expect(backups.rows.values.single.restored, isFalse);

    // Once the saved version is back, Undo works.
    photo.writeAsBytesSync(bytes);
    expect((await undo(saved)).updated, 1);
    expect(year(), 2015);
  });

  test('a restored file is marked and not touched again', () async {
    final saved = await save(DateTime(2020));
    expect((await undo(saved)).updated, 1);
    expect(backups.rows.values.single.restored, isTrue);

    final again = await undo(saved);

    expect(again.totalAttempted, 0);
  });

  test('a failed undo can be retried', () async {
    final saved = await save(DateTime(2020));
    platform.failWrites = true;
    expect((await undo(saved)).failed, 1);
    expect(backups.rows.values.single.restored, isFalse);

    platform.failWrites = false;

    expect((await undo(saved)).updated, 1);
    expect(year(), 2015);
  });

  test('an undo that fails after touching the file can be retried', () async {
    final saved = await save(DateTime(2020));
    platform.failAfterWriting = true;
    expect((await undo(saved)).failed, 1);

    platform.failAfterWriting = false;
    final retry = await undo(saved);

    expect(retry.skipped, isEmpty);
    expect(retry.updated, 1);
    expect(year(), 2015);
  });

  test('two saves can be undone newest first', () async {
    final first = await save(DateTime(2020));
    final second = await save(DateTime(2021));

    expect((await undo(second)).updated, 1);
    final result = await undo(first);

    expect(result.skipped, isEmpty);
    expect(result.updated, 1);
    expect(year(), 2015);
  });

  test('the older of two saves is not undone over the newer one', () async {
    final first = await save(DateTime(2020));
    await save(DateTime(2021));

    final result = await undo(first);

    expect(result.skipped, hasLength(1));
    expect(year(), 2021);
  });

  test('rows and summaries keep the new fields', () {
    const entry = BackupEntry(
      id: 1,
      sessionId: 's',
      filePath: 'a',
      originalTimestampMs: 1,
      newTimestampMs: 2,
      operationType: 't',
      operationDateMs: 3,
      originalSizeBytes: 4,
      savedSizeBytes: 5,
      restored: true,
    );
    expect(BackupEntry.fromMap(entry.toMap()).toMap(), entry.toMap());

    BackupSessionSummary summary(int restored) => BackupSessionSummary(
      sessionId: 's',
      operationType: 't',
      operationDateMs: 0,
      fileCount: 3,
      restoredCount: restored,
    );
    expect(summary(2).isRestored, isFalse);
    expect(summary(2).pendingCount, 1);
    expect(summary(3).isRestored, isTrue);
  });
}
