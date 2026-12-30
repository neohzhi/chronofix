import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/core/date/date_validator.dart';
import 'package:chronofix/features/media/domain/exif_tags.dart';

void main() {
  final clock = DateTime(2024, 3, 15, 14, 30);

  test('uses the recorded zone', () {
    expect(applyExifOffset(clock, '+08:00'), DateTime.utc(2024, 3, 15, 6, 30));
    expect(applyExifOffset(clock, '-05:30'), DateTime.utc(2024, 3, 15, 20));
  });

  test('writes the local clock time with the local offset', () {
    final instant = DateTime.utc(2024, 3, 15, 6, 30);
    final local = instant.toLocal();

    final tags = exifTagsFor(instant, existing: const {}, onlyMissing: false);

    expect(tags['DateTimeOriginal'], DateValidator.formatExif(local));
    expect(
      applyExifOffset(
        DateValidator.parseExifDate(tags['DateTimeOriginal']),
        tags['OffsetTimeOriginal'],
      )!.isAtSameMomentAs(instant),
      isTrue,
    );
  });

  test('ignores missing or impossible offsets', () {
    for (final offset in [null, '', '   :  ', '+99:00', '+08:75']) {
      expect(applyExifOffset(clock, offset), clock);
    }
  });
}
