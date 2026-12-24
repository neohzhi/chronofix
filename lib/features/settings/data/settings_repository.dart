import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chronofix/core/providers.dart';
import 'package:chronofix/features/settings/domain/app_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

class SettingsRepository {
  const SettingsRepository(this._prefs);

  /// Unchanged from earlier releases so saved settings carry over.
  static const String _key = 'chronofix_settings_v1';

  final SharedPreferences _prefs;

  AppSettings load() {
    try {
      final decoded = jsonDecode(_prefs.getString(_key) ?? '');
      if (decoded is Map<String, dynamic>) return AppSettings.fromJson(decoded);
    } catch (_) {
      // Missing or corrupt data falls back to defaults.
    }
    return const AppSettings();
  }

  Future<void> save(AppSettings settings) =>
      _prefs.setString(_key, jsonEncode(settings.toJson()));
}
