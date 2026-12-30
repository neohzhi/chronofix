import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:chronofix/core/constants/legal_copy.dart';

void main() {
  String sectionText(List<LegalSection> sections) =>
      sections.map((s) => '${s.heading}\n${s.body}').join('\n\n');

  test('defines publisher as we, us, or our in both documents', () {
    final privacy = sectionText(LegalCopy.privacyPolicy);
    final terms = sectionText(LegalCopy.termsOfService);

    expect(
      privacy,
      contains('${LegalCopy.publisher} ("we", "us", or "our")'),
    );
    expect(
      terms,
      contains('${LegalCopy.publisher} ("we", "us", or "our")'),
    );
    expect(privacy, isNot(contains('(the "App", "we"')));
    expect(terms, isNot(contains('(the "App", "we"')));
  });

  test('terms include Malaysia governing law clause with consumer carve-out', () {
    final terms = sectionText(LegalCopy.termsOfService);
    expect(
      terms,
      contains(
        'These Terms are governed by the laws of Malaysia, except where the '
        'mandatory consumer protection laws of your own country override this '
        'and give you additional rights.',
      ),
    );
  });

  test('hosted legal docs carry matching last updated date', () {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final d = LegalCopy.lastUpdatedDate;
    final expected = 'Last updated: ${months[d.month]} ${d.day}, ${d.year}';

    for (final stem in ['privacy-policy', 'terms-of-service']) {
      final md = File('docs/legal/$stem.md').readAsStringSync();
      expect(
        md,
        contains(expected),
        reason: 'Run: python3 tool/generate_legal_docs.py',
      );
      expect(File('docs/legal/$stem.html').existsSync(), isTrue);
    }
  });
}
