import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chronofix/core/providers.dart';

final consentRepositoryProvider = Provider<ConsentRepository>(
  (ref) => ConsentRepository(ref.watch(sharedPreferencesProvider)),
);

/// Which legal version the user agreed to, and when.
class ConsentRepository {
  const ConsentRepository(this._prefs);

  static const key = 'chronofix_legal_consent_v1';

  final SharedPreferences _prefs;

  /// `null` if nothing was accepted yet. Unreadable data counts as that too,
  /// so the user is asked again.
  int? acceptedVersion() {
    try {
      final decoded = jsonDecode(_prefs.getString(key) ?? '');
      if (decoded case {'version': final int version}) return version;
    } catch (_) {}
    return null;
  }

  /// Returns false if it could not be saved.
  Future<bool> save(int version, DateTime acceptedAt) => _prefs.setString(
    key,
    jsonEncode({
      'version': version,
      'acceptedAt': acceptedAt.toUtc().toIso8601String(),
    }),
  );
}
