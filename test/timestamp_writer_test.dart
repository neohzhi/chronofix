import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/core/job/cancellation_token.dart';
import 'package:chronofix/features/media/data/timestamp_writer.dart';
import 'package:chronofix/features/media/domain/fix_batch_result.dart';
import 'package:chronofix/features/media/domain/media_item.dart';

import 'fakes.dart';

void main() {
  late Directory dir;
  late File photo;
  late FakeBackups backups;
  late FakePlatform platform;
  late TimestampWriter writer;
  final target = DateTime(2020, 1, 2, 3, 4, 5);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('chronofix_writer_');
    photo = File('${dir.path}/a.jpg')..writeAsStringSync('x');
    backups = FakeBackups();
    platform = FakePlatform();
    writer = TimestampWriter(backups, platform);
  });

  tearDown(() async => dir.delete(recursive: true));

  Future<FixBatchResult> apply(DateSource source) => writer.apply(
    [
      MediaItem(
        path: photo.path,
        name: 'a.jpg',
        extension: '.jpg',
        kind: MediaKind.image,
        sizeBytes: 1,
        fileModified: photo.statSync().modified,
        proposedDate: target,
        dateSource: source,
        status: ItemStatus.ready,
      ),
    ],
    operationType: 'test',
    createBackup: true,
    writeExif: true,
    cancelToken: CancellationToken(),
  );

  test('writes both dates and undo restores them', () async {
    final before = photo.lastModifiedSync();
    final result = await apply(DateSource.manual);
    expect(photo.lastModifiedSync(), target);
    expect(platform.tags[photo.path]!['DateTimeOriginal'], isNotNull);

    await writer.restore(result.sessionId!, cancelToken: CancellationToken());
    expect(
      photo.lastModifiedSync().difference(before).inSeconds.abs() <= 1,
      isTrue,
    );
    expect(platform.tags[photo.path]!['DateTimeOriginal'], isNull);
  });

  test('an automatic fix keeps an existing photo date', () async {
    platform.tags[photo.path] = {'DateTimeOriginal': '2019:05:05 10:00:00'};
    await apply(DateSource.filename);
    expect(
      platform.tags[photo.path]!['DateTimeOriginal'],
      '2019:05:05 10:00:00',
    );
  });

  test('a file dated before 1970 can still be changed and undone', () async {
    photo.setLastModifiedSync(DateTime(1965, 6, 1));

    final result = await apply(DateSource.manual);
    expect(result.errors, isEmpty);
    expect(photo.lastModifiedSync(), target);

    await writer.restore(result.sessionId!, cancelToken: CancellationToken());
    expect(photo.statSync().modified.year, 1965);
  });

  test('a failed write reports nothing as updated', () async {
    platform.failWrites = true;
    final result = await apply(DateSource.manual);
    expect(result.updated, 0);
    expect(result.failed, 1);
  });
}
