import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/domain/exif_tags.dart';

void main() {
  final clock = DateTime(2024, 3, 15, 14, 30);

  test('uses the recorded zone', () {
    expect(applyExifOffset(clock, '+08:00'), DateTime.utc(2024, 3, 15, 6, 30));
    expect(applyExifOffset(clock, '-05:30'), DateTime.utc(2024, 3, 15, 20));
  });

  test('ignores missing or impossible offsets', () {
    for (final offset in [null, '', '   :  ', '+99:00', '+08:75']) {
      expect(applyExifOffset(clock, offset), clock);
    }
  });
}
