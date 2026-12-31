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
  Future<SharedPreferences> launch(WidgetTester tester, String? stored) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({ConsentRepository.key: ?stored});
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
    return preferences;
  }

  testWidgets('first launch needs agreement before the app opens', (
    tester,
  ) async {
    final preferences = await launch(tester, null);
    expect(find.text('Before you start'), findsOneWidget);
    expect(find.text('Auto fix'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Auto fix'), findsOneWidget);
    expect(
      ConsentRepository(preferences).acceptedVersion(),
      LegalCopy.legalVersion,
    );
  });

  testWidgets('an older accepted version asks again', (tester) async {
    await launch(tester, '{"version":${LegalCopy.legalVersion - 1}}');

    expect(find.text('Our terms have changed'), findsOneWidget);
    expect(find.text('Auto fix'), findsNothing);
  });

  testWidgets('the current version goes straight in', (tester) async {
    await launch(tester, '{"version":${LegalCopy.legalVersion}}');

    expect(find.text('Auto fix'), findsOneWidget);
  });

  testWidgets('unreadable consent data asks again', (tester) async {
    await launch(tester, 'not json');

    expect(find.text('Before you start'), findsOneWidget);
  });

  testWidgets('the documents can be read before agreeing', (tester) async {
    await launch(tester, null);

    await tester.tap(find.text('Read Privacy Policy'));
    await tester.pumpAndSettle();

    expect(find.text(LegalCopy.privacyPolicy.first.heading), findsOneWidget);
  });
}
