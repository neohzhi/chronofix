import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/patterns/domain/filename_parser.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

void main() {
  const parser = FilenameParserService();
  DateTime? parse(String name) =>
      parser.parse(name, patterns: FilenamePattern.builtInDefaults())?.date;

  test('camera name', () {
    expect(
      parse('IMG_20240815_143022.jpg'),
      equals(DateTime(2024, 8, 15, 14, 30, 22)),
    );
  });

  test('Pixel names are UTC', () {
    expect(
      parse('PXL_20240815_063022123.MP.jpg'),
      equals(DateTime.utc(2024, 8, 15, 6, 30, 22).toLocal()),
    );
  });

  test('"date at time" names keep the time', () {
    final expected = DateTime(2024, 8, 15, 14, 30, 22);
    for (final name in [
      'WhatsApp Image 2024-08-15 at 14.30.22.jpeg',
      'WhatsApp Video 2024-08-15 at 2.30.22 PM.mp4',
      'WhatsApp Image 2024-08-15 at 2.30.22\u202fp.m. (1).jpeg',
      'Screenshot 2024-08-15 at 14.30.22.png',
    ]) {
      expect(parse(name), equals(expected), reason: name);
    }
    expect(
      parse('WhatsApp Image 2024-08-15 at 12.00.05 AM.jpeg'),
      equals(DateTime(2024, 8, 15, 0, 0, 5)),
    );
  });

  test('an unclear "date at time" name falls back to the date alone', () {
    for (final name in [
      'WhatsApp Image 2024-08-15 at 2.30.22 ptg.jpeg',
      'WhatsApp Image 2024-08-15 at 14.30.22 PM.jpeg',
    ]) {
      expect(parse(name), equals(DateTime(2024, 8, 15, 12)), reason: name);
    }
  });

  test('WhatsApp name uses the fallback time', () {
    expect(parse('IMG-20230512-WA0001.jpg'), equals(DateTime(2023, 5, 12, 12)));
  });

  test('impossible calendar date is rejected', () {
    expect(parse('IMG_20230230.jpg'), isNull);
  });

  test('a later valid date is found after an invalid one', () {
    expect(parse('99999999_20240101.jpg'), equals(DateTime(2024, 1, 1, 12)));
  });

  FilenameParseMatch match(String name, {bool asUtc = false}) => parser.parse(
    name,
    patterns: FilenamePattern.builtInDefaults(),
    asUtc: asUtc,
  )!;

  test('a date without a time needs review, except WhatsApp media', () {
    for (final name in ['Screenshot_20240815.png', 'Photo_2024-08-15.jpg']) {
      expect(match(name).needsReview, isTrue, reason: name);
    }
    for (final name in ['IMG-20230512-WA0001.jpg', 'VID-20230512-WA0002.mp4']) {
      expect(match(name).needsReview, isFalse, reason: name);
    }
    expect(match('IMG_20240815_143022.jpg').needsReview, isFalse);
  });

  test('a custom rule without a time needs review and says why', () {
    const rule = FilenamePattern(
      id: 'custom_1',
      label: 'Scan',
      regexSource: r'scan_(?<y>\d{4})(?<m>\d{2})(?<d>\d{2})',
      example: 'scan_20240815.jpg',
    );
    final found = parser.parse('scan_20240815.jpg', patterns: const [rule])!;

    expect(found.hasTime, isFalse);
    expect(found.needsReview, isTrue);
    expect(found.warnings, hasLength(1));
  });

  test('10 digits inside a longer name need review', () {
    expect(match('document_1234567890.jpg').needsReview, isTrue);
    expect(match('download_1723732222.png').needsReview, isTrue);
    expect(match('1723732222.jpg').needsReview, isFalse);
    expect(match('FB_IMG_1723732222000.jpg').needsReview, isFalse);
  });

  test('the UTC camera setting applies to names without their own zone', () {
    final utc = DateTime.utc(2024, 8, 15, 14, 30, 22).toLocal();
    expect(match('IMG_20240815_143022.jpg', asUtc: true).date, utc);
    expect(match('2024-08-15 14-30-22.png', asUtc: true).date, utc);

    // Already zoned, so the setting changes nothing.
    for (final name in ['PXL_20240815_143022123.jpg', '1723732222.jpg']) {
      expect(match(name, asUtc: true).date, match(name).date, reason: name);
    }
    // The fallback time is the person's own, not the camera's.
    expect(
      match('IMG-20230512-WA0001.jpg', asUtc: true).date,
      DateTime(2023, 5, 12, 12),
    );
  });
}
