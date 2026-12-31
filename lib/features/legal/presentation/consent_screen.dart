import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_tokens.dart';
import 'package:chronofix/features/legal/application/consent_controller.dart';
import 'package:chronofix/features/legal/presentation/legal_document_screen.dart';

/// Blocks the app until the current legal version is accepted.
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _agreed = false;
  bool _saving = false;

  void _open(LegalDocumentType type) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => LegalDocumentScreen(type: type)),
  );

  Future<void> _accept() async {
    setState(() => _saving = true);
    final saved = await ref.read(consentProvider.notifier).accept();
    // On success the gate has already replaced this screen.
    if (saved || !mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not save. Please try again.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Anything already accepted means this is a later version.
    final updated = ref.watch(consentProvider) != null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    updated ? 'Our terms have changed' : 'Before you start',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextButton(
                  onPressed: () => _open(LegalDocumentType.termsOfService),
                  child: const Text('Read Terms of Service'),
                ),
                TextButton(
                  onPressed: () => _open(LegalDocumentType.privacyPolicy),
                  child: const Text('Read Privacy Policy'),
                ),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  value: _agreed,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _agreed = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'I agree to the Terms of Service and Privacy Policy',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: _agreed && !_saving ? _accept : null,
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
