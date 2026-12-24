import 'dart:io';
import 'dart:typed_data';

import 'package:chronofix/features/media/data/google_takeout_service.dart';
import 'package:chronofix/features/media/data/metadata_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('chronofix_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('MetadataService.readVideoCreationDate', () {
    test('parses MP4 moov/mvhd version 0 creation time accurately', () async {
      const quickTimeEpochOffset = 2082844800;
      final expectedUtc = DateTime.utc(2024, 8, 15, 14, 30, 22);
      final qtSeconds =
          (expectedUtc.millisecondsSinceEpoch ~/ 1000) + quickTimeEpochOffset;

      // Build minimal moov(mvhd v0) atom
      final mvhdPayload = ByteData(20);
      mvhdPayload.setUint8(0, 0); // version 0
      mvhdPayload.setUint32(4, qtSeconds, Endian.big);
      final mvhdSize = 8 + mvhdPayload.lengthInBytes;
      final moovSize = 8 + mvhdSize;

      final bytes = BytesBuilder();
      final moovHeader = ByteData(4)..setUint32(0, moovSize, Endian.big);
      bytes.add(moovHeader.buffer.asUint8List());
      bytes.add('moov'.codeUnits);

      final mvhdHeader = ByteData(4)..setUint32(0, mvhdSize, Endian.big);
      bytes.add(mvhdHeader.buffer.asUint8List());
      bytes.add('mvhd'.codeUnits);
      bytes.add(mvhdPayload.buffer.asUint8List());

      final file = File(p.join(tempDir.path, 'sample.mp4'));
      await file.writeAsBytes(bytes.toBytes());

      const service = MetadataService();
      final meta = await service.readVideoCreationDate(file);
      expect(meta.videoCreationDate!.isAtSameMomentAs(expectedUtc), isTrue);
      expect(meta.warnings, isEmpty);
    });

    test(
      'guards against corrupt box sizes without looping or crashing',
      () async {
        final corrupt = ByteData(16);
        corrupt.setUint32(0, 0, Endian.big); // size=0
        final bytes = corrupt.buffer.asUint8List();
        bytes[4] = 'f'.codeUnitAt(0);
        bytes[5] = 'r'.codeUnitAt(0);
        bytes[6] = 'e'.codeUnitAt(0);
        bytes[7] = 'e'.codeUnitAt(0);

        final file = File(p.join(tempDir.path, 'corrupt.mp4'));
        await file.writeAsBytes(bytes);

        const service = MetadataService();
        final meta = await service.readVideoCreationDate(file);
        expect(meta.videoCreationDate, isNull);
      },
    );
  });

  group('GoogleTakeoutService', () {
    test(
      'matches exact, supplemental-metadata, and duplicate (1) JSON',
      () async {
        const ts = 1723732222; // 2024-08-15T14:30:22Z
        final expected = DateTime.fromMillisecondsSinceEpoch(
          ts * 1000,
          isUtc: true,
        );

        final photo = File(p.join(tempDir.path, 'IMG_001.jpg'));
        await photo.writeAsBytes([1, 2, 3]);
        final json1 = File(
          p.join(tempDir.path, 'IMG_001.jpg.supplemental-metadata.json'),
        );
        await json1.writeAsString('{"photoTakenTime":{"timestamp":"$ts"}}');

        final dupPhoto = File(p.join(tempDir.path, 'IMG_002(1).jpg'));
        await dupPhoto.writeAsBytes([1, 2, 3]);
        final dupJson = File(p.join(tempDir.path, 'IMG_002.jpg(1).json'));
        await dupJson.writeAsString('{"creationTime":{"timestamp":"$ts"}}');

        const service = GoogleTakeoutService();
        final match1 = await service.findAndParseSidecar(photo.path);
        expect(match1, isNotNull);
        expect(match1!.date.isAtSameMomentAs(expected), isTrue);
        expect(match1.fieldUsed, 'photoTakenTime');

        final match2 = await service.findAndParseSidecar(dupPhoto.path);
        expect(match2, isNotNull);
        expect(match2!.date.isAtSameMomentAs(expected), isTrue);
        expect(match2.fieldUsed, 'creationTime');
      },
    );
  });
}
