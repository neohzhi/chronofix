import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/core/job/cancellation_token.dart';
import 'package:chronofix/features/media/data/ordered_copy.dart';

void main() {
  test('copies oldest first without touching or overwriting', () async {
    final dir = await Directory.systemTemp.createTemp('order');
    addTearDown(() => dir.delete(recursive: true));
    final a = await File('${dir.path}/x/a.jpg').create(recursive: true);
    final b = await File('${dir.path}/y/a.jpg').create(recursive: true);
    await a.writeAsString('new');
    await b.writeAsString('old');
    final indexed = <String>[];

    final result = await copyInDateOrder(
      [
        (a.path, DateTime(2024)),
        (b.path, DateTime(2020)),
        ('${dir.path}/missing.jpg', DateTime(2022)),
      ],
      destination: Directory('${dir.path}/out'),
      cancelToken: CancellationToken(),
      index: (path) async => indexed.add(path),
      gap: Duration.zero,
    );

    expect(result.copied, 2);
    expect(result.errors, hasLength(1));
    expect(await File(indexed.first).readAsString(), 'old');
    expect(await File(indexed.last).readAsString(), 'new');
    expect(indexed.toSet(), hasLength(2));
    expect(await a.readAsString(), 'new');
    expect(await File('${dir.path}/out/.chronofix-part').exists(), isFalse);
  });

  test('files with the same date copy in name order', () async {
    final dir = await Directory.systemTemp.createTemp('order');
    addTearDown(() => dir.delete(recursive: true));
    // More than 32, where List.sort stops being stable.
    final names = [for (var i = 1; i <= 100; i++) 'img$i.jpg'];
    for (final name in names) {
      await File('${dir.path}/$name').writeAsString(name);
    }
    final copied = <String>[];

    await copyInDateOrder(
      [for (final name in names) ('${dir.path}/$name', DateTime(2024))],
      destination: Directory('${dir.path}/out'),
      cancelToken: CancellationToken(),
      index: (path) async => copied.add(path.split(RegExp(r'[/\\]')).last),
      gap: Duration.zero,
    );

    expect(copied, names);
  });
}
