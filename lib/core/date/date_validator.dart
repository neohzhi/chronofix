class DateValidationResult {
  const DateValidationResult({
    required this.isValid,
    this.date,
    this.warnings = const [],
    this.error,
  });

  final bool isValid;
  final DateTime? date;
  final List<String> warnings;
  final String? error;
}

/// Strict calendar and EXIF timestamp validation utilities.
/// Prevents Dart DateTime's silent overflow (e.g. 2023-02-30 -> 2023-03-02).
abstract final class DateValidator {
  static final RegExp _exifRx = RegExp(
    r'^\s*(\d{4})[:\-](\d{2})[:\-](\d{2})[T\s](\d{2}):(\d{2}):(\d{2})',
  );

  /// Strictly constructs a [DateTime] only if every calendar component matches
  /// after construction (catches invalid days, leap-year mistakes, bad hours).
  static DateTime? tryBuildStrict({
    required int year,
    required int month,
    required int day,
    int hour = 0,
    int minute = 0,
    int second = 0,
    bool isUtc = false,
  }) {
    if (year < 1900 || year > 2200) return null;
    if (month < 1 || month > 12) return null;
    if (day < 1 || day > 31) return null;
    if (hour < 0 || hour > 23) return null;
    if (minute < 0 || minute > 59) return null;
    if (second < 0 || second > 59) return null;

    final candidate = isUtc
        ? DateTime.utc(year, month, day, hour, minute, second)
        : DateTime(year, month, day, hour, minute, second);

    // Round-trip guard catches Feb 30, Apr 31, non-leap Feb 29, etc.
    if (candidate.year != year ||
        candidate.month != month ||
        candidate.day != day ||
        candidate.hour != hour ||
        candidate.minute != minute ||
        candidate.second != second) {
      return null;
    }
    return candidate;
  }

  /// Parses an EXIF date string like `2024:08:15 14:30:22`.
  /// Rejects blank, `0000:00:00 00:00:00`, or malformed strings cleanly.
  static DateTime? parseExifDate(String? raw, {bool asUtc = false}) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('0000')) return null;
    final match = _exifRx.firstMatch(trimmed);
    if (match == null) return null;

    final y = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    final d = int.tryParse(match.group(3)!);
    final hh = int.tryParse(match.group(4)!);
    final mm = int.tryParse(match.group(5)!);
    final ss = int.tryParse(match.group(6)!);
    if (y == null ||
        m == null ||
        d == null ||
        hh == null ||
        mm == null ||
        ss == null) {
      return null;
    }
    return tryBuildStrict(
      year: y,
      month: m,
      day: d,
      hour: hh,
      minute: mm,
      second: ss,
      isUtc: asUtc,
    );
  }

  /// Formats a [DateTime] into canonical EXIF `YYYY:MM:DD HH:MM:SS`.
  static String formatExif(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year.toString().padLeft(4, '0')}:${two(dt.month)}:${two(dt.day)} '
        '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  /// Checks year bounds, epoch resets, and future timestamps.
  static DateValidationResult inspectRange(
    DateTime dt, {
    required int minValidYear,
    required int maxValidYear,
  }) {
    final warnings = <String>[];
    final now = DateTime.now();

    if (dt.year == 1970 && dt.month == 1 && dt.day <= 2) {
      warnings.add('Looks like a Unix epoch reset (1970-01-01).');
    } else if (dt.year == 1904 && dt.month == 1 && dt.day <= 2) {
      warnings.add('Looks like a QuickTime zero timestamp (1904-01-01).');
    } else if (dt.year < minValidYear) {
      warnings.add(
        'Year ${dt.year} is earlier than your minimum ($minValidYear).',
      );
    }

    if (dt.year > maxValidYear) {
      warnings.add('Year ${dt.year} is past your maximum ($maxValidYear).');
    } else if (dt.isAfter(now.add(const Duration(days: 2)))) {
      warnings.add('Date is in the future.');
    }

    return DateValidationResult(isValid: true, date: dt, warnings: warnings);
  }

  /// Formats a signed duration concisely (e.g. `+2d 4h`, `-3y 1mo`, `Match`).
  static String formatDelta(Duration delta) {
    final abs = delta.abs();
    if (abs.inSeconds <= 2) return 'Match';
    final sign = delta.isNegative ? '-' : '+';

    if (abs.inDays >= 365) {
      final years = abs.inDays ~/ 365;
      final months = (abs.inDays % 365) ~/ 30;
      return months > 0 ? '$sign${years}y ${months}mo' : '$sign${years}y';
    }
    if (abs.inDays >= 30) {
      final months = abs.inDays ~/ 30;
      final days = abs.inDays % 30;
      return days > 0 ? '$sign${months}mo ${days}d' : '$sign${months}mo';
    }
    if (abs.inDays >= 1) {
      final hours = abs.inHours % 24;
      return hours > 0
          ? '$sign${abs.inDays}d ${hours}h'
          : '$sign${abs.inDays}d';
    }
    if (abs.inHours >= 1) {
      final mins = abs.inMinutes % 60;
      return mins > 0
          ? '$sign${abs.inHours}h ${mins}m'
          : '$sign${abs.inHours}h';
    }
    if (abs.inMinutes >= 1) {
      return '$sign${abs.inMinutes}m';
    }
    return '$sign${abs.inSeconds}s';
  }
}
