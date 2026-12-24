import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/app/theme/app_theme.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  for (final (name, theme) in [
    ('dark', AppTheme.dark()),
    ('light', AppTheme.light()),
  ]) {
    test('$name theme meets WCAG AA', () {
      final c = theme.colorScheme;
      final canvas = theme.scaffoldBackgroundColor;
      for (final (foreground, background) in [
        (c.onSurface, c.surface),
        (c.onSurfaceVariant, c.surface),
        (c.onSurfaceVariant, canvas),
        (c.onPrimary, c.primary),
        (c.primary, c.surface),
        (c.primary, canvas),
        (c.onSecondaryContainer, c.secondaryContainer),
      ]) {
        expect(_ratio(foreground, background), greaterThanOrEqualTo(4.5));
      }
      // Control borders need 3:1 against what surrounds them.
      expect(_ratio(c.outline, c.surface), greaterThanOrEqualTo(3));
      expect(_ratio(c.outline, canvas), greaterThanOrEqualTo(3));
    });
  }
}
