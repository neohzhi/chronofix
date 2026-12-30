import 'dart:convert';

import 'package:chronofix/features/media/domain/fix_strategy.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

/// Everything besides the files that a scan's results depend on. Equal keys
/// mean reading the folder again would propose the same dates.
String scanKeyFor(
  AppSettings settings,
  List<FilenamePattern> patterns,
  FixStrategy strategy,
) => jsonEncode([
  settings.timezoneMode.name,
  settings.minValidYear,
  // Not maxValidYear, which also moves on New Year's Day.
  settings.maxFutureYears,
  settings.matchToleranceSeconds,
  settings.ignorePatterns,
  if (strategy.readsNames) ...[
    settings.fallbackHour,
    settings.fallbackMinute,
    for (final p in patterns)
      if (p.enabled) [p.id, p.regexSource, p.hasTime, p.isUtc],
  ],
]);
