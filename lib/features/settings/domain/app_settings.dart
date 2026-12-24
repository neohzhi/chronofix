import 'package:material_ui/material_ui.dart';

enum TimezoneMode { local, utc }

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.timezoneMode = TimezoneMode.local,
    this.minValidYear = 1990,
    this.maxFutureYears = 1,
    this.fallbackHour = 12,
    this.fallbackMinute = 0,
    this.matchToleranceSeconds = 2,
    this.ignorePatterns = const ['.thumbnails', 'cache', 'temp'],
    this.writeExif = true,
    this.createBackupBeforeApply = true,
  });

  final ThemeMode themeMode;
  final TimezoneMode timezoneMode;
  final int minValidYear;
  final int maxFutureYears;
  final int fallbackHour;
  final int fallbackMinute;
  final int matchToleranceSeconds;
  final List<String> ignorePatterns;

  /// Also store the date inside photos, which galleries sort by.
  final bool writeExif;
  final bool createBackupBeforeApply;

  int get maxValidYear => DateTime.now().year + maxFutureYears;

  AppSettings copyWith({
    ThemeMode? themeMode,
    TimezoneMode? timezoneMode,
    int? minValidYear,
    int? maxFutureYears,
    int? fallbackHour,
    int? fallbackMinute,
    int? matchToleranceSeconds,
    List<String>? ignorePatterns,
    bool? writeExif,
    bool? createBackupBeforeApply,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      timezoneMode: timezoneMode ?? this.timezoneMode,
      minValidYear: minValidYear ?? this.minValidYear,
      maxFutureYears: maxFutureYears ?? this.maxFutureYears,
      fallbackHour: fallbackHour ?? this.fallbackHour,
      fallbackMinute: fallbackMinute ?? this.fallbackMinute,
      matchToleranceSeconds:
          matchToleranceSeconds ?? this.matchToleranceSeconds,
      ignorePatterns: ignorePatterns ?? this.ignorePatterns,
      writeExif: writeExif ?? this.writeExif,
      createBackupBeforeApply:
          createBackupBeforeApply ?? this.createBackupBeforeApply,
    );
  }

  Map<String, dynamic> toJson() => {
    'themeMode': themeMode.name,
    'timezoneMode': timezoneMode.name,
    'minValidYear': minValidYear,
    'maxFutureYears': maxFutureYears,
    'fallbackHour': fallbackHour,
    'fallbackMinute': fallbackMinute,
    'matchToleranceSeconds': matchToleranceSeconds,
    'ignorePatterns': ignorePatterns,
    'writeExif': writeExif,
    'createBackupBeforeApply': createBackupBeforeApply,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final themeName = json['themeMode'] as String?;
    final tzName = json['timezoneMode'] as String?;
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeName,
        orElse: () => ThemeMode.system,
      ),
      timezoneMode: TimezoneMode.values.firstWhere(
        (m) => m.name == tzName,
        orElse: () => TimezoneMode.local,
      ),
      minValidYear: (json['minValidYear'] as num?)?.toInt() ?? 1990,
      maxFutureYears: (json['maxFutureYears'] as num?)?.toInt() ?? 1,
      fallbackHour: (json['fallbackHour'] as num?)?.toInt() ?? 12,
      fallbackMinute: (json['fallbackMinute'] as num?)?.toInt() ?? 0,
      matchToleranceSeconds:
          (json['matchToleranceSeconds'] as num?)?.toInt() ?? 2,
      ignorePatterns:
          (json['ignorePatterns'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['.thumbnails', 'cache', 'temp'],
      writeExif: json['writeExif'] as bool? ?? true,
      createBackupBeforeApply: json['createBackupBeforeApply'] as bool? ?? true,
    );
  }
}
