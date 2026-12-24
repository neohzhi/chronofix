import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/patterns/domain/filename_parser.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

void main() {
  const parser = FilenameParserService();
  DateTime? parse(String name) =>
      parser.parse(name, patterns: FilenamePattern.builtInDefaults())?.date;

  test('camera name', () {
    expect(
      parse('PXL_20240815_143022123.jpg'),
      equals(DateTime(2024, 8, 15, 14, 30, 22)),
    );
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
}
