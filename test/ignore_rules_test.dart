import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/features/media/domain/ignore_rules.dart';

void main() {
  const rules = ['.thumbnails', 'cache', 'temp', '*sticker*'];

  test('matches whole folder names and wildcards', () {
    expect(isIgnoredPath('.thumbnails/a.jpg', rules), isTrue);
    expect(isIgnoredPath('WhatsApp Stickers/a.webp', rules), isTrue);
  });

  test('does not match part of a word', () {
    expect(isIgnoredPath('temple.jpg', rules), isFalse);
    expect(isIgnoredPath('Temporary/a.jpg', rules), isFalse);
  });
}
