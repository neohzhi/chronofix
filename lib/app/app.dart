import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/app/app_shell.dart';
import 'package:chronofix/app/theme/app_theme.dart';
import 'package:chronofix/core/constants/legal_copy.dart';
import 'package:chronofix/features/legal/application/consent_controller.dart';
import 'package:chronofix/features/legal/presentation/consent_screen.dart';
import 'package:chronofix/features/settings/application/settings_controller.dart';

class ChronoFixApp extends ConsumerWidget {
  const ChronoFixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'ChronoFix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(settingsProvider.select((s) => s.themeMode)),
      home: const _ConsentGate(),
    );
  }
}

class _ConsentGate extends ConsumerWidget {
  const _ConsentGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accepted = ref.watch(consentProvider);
    return accepted == null || accepted < LegalCopy.legalVersion
        ? const ConsentScreen()
        : const AppShell();
  }
}
