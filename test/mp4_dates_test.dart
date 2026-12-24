import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/data/mp4_dates.dart';

List<int> _box(String type, List<int> body) => [
  ...(ByteData(4)..setUint32(0, body.length + 8)).buffer.asUint8List(),
  ...type.codeUnits,
  ...body,
];

void main() {
  late Directory dir;
  late File file;
  // Version 0 header with both times unset.
  final bytes = [
    ..._box('ftyp', List.filled(8, 0)),
    ..._box('moov', _box('mvhd', List.filled(20, 0))),
  ];
  final time = DateTime.utc(2024, 3, 15, 12);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('mp4');
    file = await File('${dir.path}/a.mp4').writeAsBytes(bytes);
  });
  tearDown(() => dir.delete(recursive: true));

  test('writes in place and restores byte for byte', () async {
    final plan = (await Mp4Dates.plan(file, time, onlyMissing: true))!;
    await Mp4Dates.write(file, plan.after);
    expect(await file.length(), bytes.length);
    // A date that is now set is kept by automatic fixes.
    expect(await Mp4Dates.plan(file, time, onlyMissing: true), isNull);
    await Mp4Dates.write(file, plan.before);
    expect(await file.readAsBytes(), bytes);
  });

  test('leaves unreadable or changed files alone', () async {
    final plan = (await Mp4Dates.plan(file, time, onlyMissing: false))!;
    await file.writeAsBytes([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    expect(await Mp4Dates.plan(file, time, onlyMissing: false), isNull);
    await expectLater(
      Mp4Dates.write(file, plan.after),
      throwsA(isA<FileSystemException>()),
    );
    expect(await file.length(), 9);
  });

  test('refuses a year a 32 bit header cannot hold', () async {
    expect(
      await Mp4Dates.plan(file, DateTime.utc(2041), onlyMissing: false),
      isNull,
    );
  });
}
