import 'package:path/path.dart' as p;
import 'package:chronofix/core/date/date_validator.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

class FilenameParseMatch {
  const FilenameParseMatch({
    required this.date,
    required this.patternLabel,
    required this.patternId,
    required this.hasTime,
    this.warnings = const [],
  });

  final DateTime date;
  final String patternLabel;
  final String patternId;
  final bool hasTime;
  final List<String> warnings;
}

class FilenameParserService {
  const FilenameParserService();

  /// Validates that a user-supplied regex compiles cleanly.
  String? validateRegex(String source) {
    if (source.trim().isEmpty) return 'Pattern cannot be empty.';
    try {
      RegExp(source);
      return null;
    } on FormatException catch (e) {
      return 'Invalid regex: ${e.message}';
    }
  }

  /// Attempts to extract a validated [DateTime] from [fileName] using the
  /// ordered list of enabled [patterns].
  FilenameParseMatch? parse(
    String fileName, {
    required List<FilenamePattern> patterns,
    int fallbackHour = 12,
    int fallbackMinute = 0,
  }) {
    final baseName = p.basenameWithoutExtension(fileName);
    if (baseName.isEmpty) return null;

    for (final pattern in patterns) {
      if (!pattern.enabled || pattern.regexSource.trim().isEmpty) continue;

      final RegExp regex;
      try {
        regex = RegExp(pattern.regexSource);
      } on FormatException {
        continue;
      }

      // Every match is tried, so an invalid number run early in the name cannot
      // hide a valid date. The full name covers rules that use the extension.
      for (final match in [
        ...regex.allMatches(baseName),
        ...regex.allMatches(fileName),
      ]) {
        final parsed = _extractFromMatch(
          match,
          pattern,
          fallbackHour: fallbackHour,
          fallbackMinute: fallbackMinute,
        );
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  FilenameParseMatch? _extractFromMatch(
    RegExpMatch match,
    FilenamePattern pattern, {
    required int fallbackHour,
    required int fallbackMinute,
  }) {
    final names = match.groupNames.toSet();
    final warnings = <String>[];

    // Unix epoch patterns
    if (pattern.isUnixMillis || pattern.isUnixSeconds) {
      final raw = names.contains('epoch')
          ? match.namedGroup('epoch')
          : (match.groupCount >= 1 ? match.group(1) : null);
      if (raw == null) return null;
      final value = int.tryParse(raw);
      if (value == null) return null;

      final ms = pattern.isUnixMillis ? value : value * 1000;
      // Guard reasonable Unix range: 1990-01-01 .. 2100-01-01
      const minMs = 631152000000;
      const maxMs = 4102444800000;
      if (ms < minMs || ms > maxMs) return null;

      final utc = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      return FilenameParseMatch(
        date: utc.toLocal(),
        patternLabel: pattern.label,
        patternId: pattern.id,
        hasTime: true,
        warnings: const ['Parsed from Unix epoch timestamp.'],
      );
    }

    int? readInt(String name, int fallbackIndex) {
      final raw = names.contains(name)
          ? match.namedGroup(name)
          : (match.groupCount >= fallbackIndex
                ? match.group(fallbackIndex)
                : null);
      return raw == null ? null : int.tryParse(raw);
    }

    final y = readInt('y', 1);
    final m = readInt('m', 2);
    final d = readInt('d', 3);
    if (y == null || m == null || d == null) return null;

    var hasTime = pattern.hasTime;
    int hh;
    int mm;
    int ss;

    if (pattern.hasTime) {
      final parsedH = readInt('H', 4);
      final parsedM = readInt('M', 5);
      final parsedS = readInt('S', 6);
      if (parsedH == null || parsedM == null) {
        hasTime = false;
        hh = fallbackHour.clamp(0, 23);
        mm = fallbackMinute.clamp(0, 59);
        ss = 0;
      } else {
        hh = parsedH;
        mm = parsedM;
        ss = parsedS ?? 0;
      }
    } else {
      hh = fallbackHour.clamp(0, 23);
      mm = fallbackMinute.clamp(0, 59);
      ss = 0;
      warnings.add(
        'Date-only filename; fallback time '
        '${hh.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')} applied.',
      );
    }

    final built = DateValidator.tryBuildStrict(
      year: y,
      month: m,
      day: d,
      hour: hh,
      minute: mm,
      second: ss,
      isUtc: pattern.isUtc,
    );
    if (built == null) return null;

    // A UTC source is the same instant in local time; showing local keeps the
    // before and after columns comparable.
    final resolved = built.toLocal();

    return FilenameParseMatch(
      date: resolved,
      patternLabel: pattern.label,
      patternId: pattern.id,
      hasTime: hasTime,
      warnings: warnings,
    );
  }
}
