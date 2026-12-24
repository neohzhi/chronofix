import 'package:chronofix/features/settings/domain/app_settings.dart';
import 'package:chronofix/core/date/date_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateValidator.tryBuildStrict', () {
    test('accepts valid leap day 2024-02-29', () {
      final dt = DateValidator.tryBuildStrict(
        year: 2024,
        month: 2,
        day: 29,
        hour: 12,
        minute: 30,
        second: 45,
      );
      expect(dt, DateTime(2024, 2, 29, 12, 30, 45));
    });

    test('rejects invalid non-leap day 2023-02-29', () {
      expect(
        DateValidator.tryBuildStrict(year: 2023, month: 2, day: 29),
        isNull,
      );
    });

    test('rejects overflowing dates like 2024-02-30 and 2024-04-31', () {
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 2, day: 30),
        isNull,
      );
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 4, day: 31),
        isNull,
      );
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 13, day: 1),
        isNull,
      );
    });

    test('rejects out-of-range hour/minute/second', () {
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 6, day: 1, hour: 24),
        isNull,
      );
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 6, day: 1, minute: 60),
        isNull,
      );
      expect(
        DateValidator.tryBuildStrict(year: 2024, month: 6, day: 1, second: 60),
        isNull,
      );
    });
  });

  group('DateValidator.parseExifDate', () {
    test('parses canonical EXIF timestamp', () {
      final dt = DateValidator.parseExifDate('2024:08:15 14:30:22');
      expect(dt, DateTime(2024, 8, 15, 14, 30, 22));
    });

    test('rejects blank, zeroed, and malformed strings', () {
      expect(DateValidator.parseExifDate(null), isNull);
      expect(DateValidator.parseExifDate('   '), isNull);
      expect(DateValidator.parseExifDate('0000:00:00 00:00:00'), isNull);
      expect(DateValidator.parseExifDate('not a date'), isNull);
      expect(DateValidator.parseExifDate('2023:02:30 10:00:00'), isNull);
    });
  });

  group('DateValidator.inspectRange', () {
    const settings = AppSettings(minValidYear: 1990, maxFutureYears: 1);

    test('flags Unix epoch reset 1970-01-01', () {
      final res = DateValidator.inspectRange(
        DateTime(1970, 1, 1),
        minValidYear: settings.minValidYear,
        maxValidYear: settings.maxValidYear,
      );
      expect(res.warnings, isNotEmpty);
      expect(res.warnings.first, contains('1970'));
    });

    test('flags QuickTime zero timestamp 1904-01-01', () {
      final res = DateValidator.inspectRange(
        DateTime(1904, 1, 1),
        minValidYear: settings.minValidYear,
        maxValidYear: settings.maxValidYear,
      );
      expect(res.warnings, isNotEmpty);
      expect(res.warnings.first, contains('1904'));
    });

    test('flags far future dates', () {
      final future = DateTime(DateTime.now().year + 5, 1, 1);
      final res = DateValidator.inspectRange(
        future,
        minValidYear: settings.minValidYear,
        maxValidYear: settings.maxValidYear,
      );
      expect(res.warnings, isNotEmpty);
    });

    test('returns no warnings for normal past date', () {
      final res = DateValidator.inspectRange(
        DateTime(2023, 5, 12, 10, 0),
        minValidYear: settings.minValidYear,
        maxValidYear: settings.maxValidYear,
      );
      expect(res.warnings, isEmpty);
    });
  });

  group('DateValidator.formatDelta', () {
    test('formats match, minutes, hours, days, and years', () {
      expect(DateValidator.formatDelta(const Duration(seconds: 1)), 'Match');
      expect(DateValidator.formatDelta(const Duration(minutes: 15)), '+15m');
      expect(
        DateValidator.formatDelta(const Duration(hours: -3, minutes: -5)),
        '-3h 5m',
      );
      expect(
        DateValidator.formatDelta(const Duration(days: 2, hours: 4)),
        '+2d 4h',
      );
    });
  });
}
