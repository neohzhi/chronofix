import 'dart:io';
import 'dart:typed_data';

import 'package:chronofix/features/media/data/google_takeout_service.dart';
import 'package:chronofix/features/media/data/media_scanner.dart';
import 'package:chronofix/features/media/data/metadata_service.dart';
import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/media/domain/media_item.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';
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

    const long = 'Screenshot_20200913-101010_Some_Long_App_Name_app';
    final cut = long.substring(0, 46);

    Future<String> media(String name) async =>
        (await File(p.join(tempDir.path, name)).writeAsBytes([1])).path;

    Future<void> sidecar(String name, int ts, [String? title]) =>
        File(p.join(tempDir.path, name)).writeAsString(
          '{${title == null ? '' : '"title":"$title",'}'
          '"photoTakenTime":{"timestamp":"$ts"}}',
        );

    Future<(int, bool)?> find(String path) async {
      final match = await const GoogleTakeoutService().findAndParseSidecar(
        path,
      );
      return match == null
          ? null
          : (match.date.millisecondsSinceEpoch ~/ 1000, match.isUncertain);
    }

    test('a long duplicate takes its own numbered sidecar', () async {
      await sidecar('$cut.json', 1600000000, '$long.jpg');
      await sidecar('$cut(1).json', 1700000000, '$long.jpg');

      expect(await find(await media('$long.jpg')), (1600000000, false));
      expect(await find(await media('$long(1).jpg')), (1700000000, false));
    });

    test('a long duplicate never borrows the original sidecar', () async {
      await sidecar('$cut.json', 1600000000, '$long.jpg');

      expect(await find(await media('$long(1).jpg')), isNull);
    });

    test('a real "(1)" in the original name still matches', () async {
      await sidecar('$cut.json', 1600000000, '$long(1).jpg');

      expect(await find(await media('$long(1).jpg')), (1600000000, false));
    });

    test('long names sharing a prefix are told apart by title', () async {
      await sidecar('$cut.json', 1600000000, '${long}_one.jpg');
      await sidecar('$cut(1).json', 1700000000, '${long}_two.jpg');

      expect(await find(await media('${long}_two.jpg')), (1700000000, false));
      expect(await find(await media('${long}_six.jpg')), (1600000000, true));
    });

    test('a shortened media name matches its longer title', () async {
      final short = long.substring(0, 47);
      await sidecar('$cut.json', 1600000000, '${long}_and_more.jpg');

      expect(await find(await media('$short.jpg')), (1600000000, false));
    });

    test('a shortened sidecar without a title is accepted', () async {
      await sidecar('$cut.json', 1600000000);

      expect(await find(await media('$long.jpg')), (1600000000, false));
    });

    test('an unconfirmed match is offered but not selected', () async {
      await sidecar('$cut.json', 1600000000, 'someone_else.jpg');
      final path = await media('$long.jpg');

      final items = await MediaScanner().scanFiles(
        [path],
        strategy: FixStrategy.googleTakeout,
        settings: const AppSettings(),
        patterns: const [],
      );

      expect(items.single.status, ItemStatus.warning);
      expect(items.single.selected, isFalse);
      expect(items.single.warnings, contains('Takeout match not confirmed.'));
    });
  });

  group('MetadataService.readImageExif', () {
    List<int> u32(int v) => (ByteData(4)..setUint32(0, v)).buffer.asUint8List();

    List<int> chunk(String type, List<int> data) {
      var crc = 0xffffffff;
      for (final byte in [...type.codeUnits, ...data]) {
        crc ^= byte;
        for (var k = 0; k < 8; k++) {
          crc = crc.isOdd ? 0xedb88320 ^ (crc >> 1) : crc >> 1;
        }
      }
      return [
        ...u32(data.length),
        ...type.codeUnits,
        ...data,
        ...u32(crc ^ 0xffffffff),
      ];
    }

    /// A PNG whose image data runs past the first 2 MB read.
    Future<File> largePng([List<int>? exif]) =>
        File(p.join(tempDir.path, 'big.png')).writeAsBytes([
          ...[137, 80, 78, 71, 13, 10, 26, 10],
          ...chunk('IHDR', [0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0]),
          ...chunk('IDAT', Uint8List(3 << 20)),
          if (exif != null) ...chunk('eXIf', exif),
          ...chunk('IEND', []),
        ]);

    test('a large PNG without EXIF reports no error', () async {
      final meta = await const MetadataService().readImageExif(
        await largePng(),
      );
      expect(meta.exifDateTimeOriginal, isNull);
      expect(meta.warnings, isEmpty);
    });

    test('EXIF after the image data is found', () async {
      List<int> le(int v, int n) => [
        for (var i = 0; i < n; i++) (v >> (8 * i)) & 0xff,
      ];
      // A TIFF block: IFD0 points to the EXIF IFD holding DateTimeOriginal.
      final tiff = [
        ...[0x49, 0x49, 42, 0],
        ...le(8, 4),
        ...[...le(1, 2), ...le(0x8769, 2), ...le(4, 2), ...le(1, 4)],
        ...[...le(26, 4), ...le(0, 4)],
        ...[...le(1, 2), ...le(0x9003, 2), ...le(2, 2), ...le(20, 4)],
        ...[...le(44, 4), ...le(0, 4)],
        ...'2021:03:04 05:06:07\x00'.codeUnits,
      ];

      final meta = await const MetadataService().readImageExif(
        await largePng(tiff),
      );

      expect(meta.exifDateTimeOriginal, DateTime(2021, 3, 4, 5, 6, 7));
    });
  });
}
