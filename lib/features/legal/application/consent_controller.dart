import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:chronofix/core/constants/legal_copy.dart';
import 'package:chronofix/features/legal/data/consent_repository.dart';

/// The accepted legal version, or `null` before the first acceptance.
final consentProvider = NotifierProvider<ConsentController, int?>(
  ConsentController.new,
);

class ConsentController extends Notifier<int?> {
  @override
  int? build() => ref.watch(consentRepositoryProvider).acceptedVersion();

  /// Returns false, and keeps the user at the gate, if saving failed.
  Future<bool> accept() async {
    try {
      final saved = await ref
          .read(consentRepositoryProvider)
          .save(LegalCopy.legalVersion, DateTime.now());
      if (!saved) return false;
    } catch (_) {
      return false;
    }
    state = LegalCopy.legalVersion;
    return true;
  }
}
