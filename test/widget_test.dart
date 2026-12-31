import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chronofix/app/app.dart';
import 'package:chronofix/core/constants/legal_copy.dart';
import 'package:chronofix/core/providers.dart';
import 'package:chronofix/features/backups/data/backup_repository.dart';
import 'package:chronofix/features/legal/data/consent_repository.dart';

import 'fakes.dart';

void main() {
  testWidgets('home tasks, tabs and settings are reachable', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({
      ConsentRepository.key: '{"version":${LegalCopy.legalVersion}}',
    });
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          backupRepositoryProvider.overrideWithValue(FakeBackups()),
        ],
        child: const ChronoFixApp(),
      ),
    );
    await tester.pumpAndSettle();

    for (final task in [
      'Auto fix',
      'Edit dates',
      'WhatsApp & social',
      'Google Takeout',
    ]) {
      expect(find.text(task), findsOneWidget);
    }

    await tester.tap(find.text('Files'));
    await tester.pumpAndSettle();
    expect(find.text('No files yet'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No changes yet'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('File name rules'), findsOneWidget);
  });
}
