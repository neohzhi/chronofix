import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chronofix/core/providers.dart';
import 'package:chronofix/features/patterns/domain/filename_pattern.dart';

final patternRepositoryProvider = Provider<PatternRepository>(
  (ref) => PatternRepository(ref.watch(sharedPreferencesProvider)),
);

class PatternRepository {
  const PatternRepository(this._prefs);

  static const String _key = 'chronofix_patterns_v1';

  final SharedPreferences _prefs;

  /// Built-in rules always come from the current app version, so fixes and new
  /// rules reach existing users. Only their on/off state is restored.
  List<FilenamePattern> load() {
    final builtIns = FilenamePattern.builtInDefaults();
    try {
      final decoded = jsonDecode(_prefs.getString(_key) ?? '');
      if (decoded is! List<dynamic>) return builtIns;
      final saved = decoded
          .whereType<Map<String, dynamic>>()
          .map(FilenamePattern.fromJson)
          .toList();
      final enabledById = {for (final p in saved) p.id: p.enabled};
      return [
        ...saved.where((p) => p.isCustom),
        for (final p in builtIns) p.copyWith(enabled: enabledById[p.id]),
      ];
    } catch (_) {
      return builtIns;
    }
  }

  Future<void> save(List<FilenamePattern> patterns) => _prefs.setString(
    _key,
    jsonEncode([for (final p in patterns) p.toJson()]),
  );
}
