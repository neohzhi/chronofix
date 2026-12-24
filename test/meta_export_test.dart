import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/data/meta_export_service.dart';

void main() {
  test('matches by path and prefers the capture time', () async {
    final dir = await Directory.systemTemp.createTemp('meta');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/posts.json').writeAsString(
      '[{"uri":"media/a/1.jpg","creation_timestamp":2000,'
      '"media_metadata":{"exif_data":[{"taken_timestamp":1000}]}},'
      '{"uri":"media/b/1.jpg","creation_timestamp":3000}]',
    );

    final index = await MetaExportIndex.load(dir.path);
    DateTime at(int s) => DateTime.fromMillisecondsSinceEpoch(s * 1000);

    expect(index.dateFor('${dir.path}/media/a/1.jpg'), at(1000));
    expect(index.dateFor('${dir.path}/media/b/1.jpg'), at(3000));
    // Two different dates for one bare name: do not guess.
    expect(index.dateFor('${dir.path}/1.jpg'), isNull);
  });
}
