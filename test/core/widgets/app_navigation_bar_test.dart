import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chronofix/app/theme/app_theme.dart';
import 'package:chronofix/core/widgets/app_navigation_bar.dart';

List<AppNavDestination> _defaultDestinations({int badgeCount = 12}) => [
  const AppNavDestination(
    label: 'Home',
    icon: Icon(Icons.home_outlined),
    selectedIcon: Icon(Icons.home_rounded),
  ),
  AppNavDestination(
    label: 'Files',
    icon: Badge(
      isLabelVisible: badgeCount > 0,
      label: Text('$badgeCount'),
      child: const Icon(Icons.photo_library_outlined),
    ),
    selectedIcon: Badge(
      isLabelVisible: badgeCount > 0,
      label: Text('$badgeCount'),
      child: const Icon(Icons.photo_library_rounded),
    ),
  ),
  const AppNavDestination(
    label: 'History',
    icon: Icon(Icons.history_outlined),
    selectedIcon: Icon(Icons.history_rounded),
  ),
];

Future<void> _pumpBar(
  WidgetTester tester, {
  required List<AppNavDestination> destinations,
  int selectedIndex = 0,
  ValueChanged<int>? onSelected,
  Size size = const Size(320, 640),
  double textScale = 1.0,
  bool boldText = false,
  TextDirection textDirection = TextDirection.ltr,
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets? viewPadding,
  EdgeInsets viewInsets = EdgeInsets.zero,
  ThemeData? theme,
  Widget? body,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
        boldText: boldText,
        padding: padding,
        viewPadding: viewPadding ?? padding,
        viewInsets: viewInsets,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? AppTheme.light(),
        builder: (context, child) =>
            Directionality(textDirection: textDirection, child: child!),
        home: Scaffold(
          body: body ?? const SizedBox.expand(),
          bottomNavigationBar: AppNavigationBar(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectCleanSingleLineAndBounds(
  WidgetTester tester,
  List<AppNavDestination> destinations,
) {
  expect(tester.takeException(), isNull);

  final barFinder = find.byType(NavigationBar);
  expect(barFinder, findsOneWidget);
  final barWidget = tester.widget<NavigationBar>(barFinder);
  expect(
    barWidget.labelBehavior,
    NavigationDestinationLabelBehavior.alwaysShow,
  );
  final barRect = tester.getRect(barFinder);

  final destFinder = find.byType(NavigationDestination);
  expect(destFinder, findsNWidgets(destinations.length));

  for (var i = 0; i < destinations.length; i++) {
    final dest = destinations[i];
    final singleDestFinder = destFinder.at(i);
    final destRect = tester.getRect(singleDestFinder);

    // Minimum 48x48 logical px tap target.
    expect(destRect.width, greaterThanOrEqualTo(48.0));
    expect(destRect.height, greaterThanOrEqualTo(48.0));

    // Full-label tooltip preserved.
    final destWidget = tester.widget<NavigationDestination>(singleDestFinder);
    expect(destWidget.tooltip, dest.tooltip ?? dest.label);

    // Locate tab label specifically (Badge may contain a second Text widget).
    final textFinder = find.descendant(
      of: singleDestFinder,
      matching: find.text(dest.label),
    );
    expect(textFinder, findsOneWidget);

    final renderParagraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: textFinder, matching: find.byType(RichText)),
    );
    expect(renderParagraph.maxLines, 1);
    expect(renderParagraph.overflow, TextOverflow.ellipsis);
    expect(renderParagraph.softWrap, isFalse);

    final labelRect = tester.getRect(textFinder);
    expect(labelRect.top, greaterThanOrEqualTo(barRect.top - 0.5));
    expect(labelRect.bottom, lessThanOrEqualTo(barRect.bottom + 0.5));
    expect(labelRect.left, greaterThanOrEqualTo(destRect.left - 0.5));
    expect(labelRect.right, lessThanOrEqualTo(destRect.right + 0.5));

    final iconFinder = find.descendant(
      of: singleDestFinder,
      matching: find.byType(Icon),
    );
    expect(iconFinder, findsOneWidget);
    final iconRect = tester.getRect(iconFinder);
    expect(iconRect.top, greaterThanOrEqualTo(barRect.top - 0.5));
    expect(iconRect.bottom, lessThanOrEqualTo(barRect.bottom + 0.5));
  }
}

void main() {
  group('Default destinations across narrow widths and text scales', () {
    for (final width in const [320.0, 360.0]) {
      for (final scale in const [1.0, 1.5, 2.0]) {
        testWidgets(
          'renders cleanly with badge at ${width.toInt()}dp and ${scale}x',
          (tester) async {
            final destinations = _defaultDestinations(badgeCount: 12);
            await _pumpBar(
              tester,
              destinations: destinations,
              size: Size(width, 640),
              textScale: scale,
              boldText: scale >= 1.5,
            );

            _expectCleanSingleLineAndBounds(tester, destinations);
          },
        );
      }
    }
  });

  group('computeLabelScaleCap', () {
    // In flutter_test (Ahem font), each glyph is a square of fontSize * scale.
    const style = TextStyle(
      fontFamily: 'Ahem',
      fontSize: 12,
      fontWeight: FontWeight.w700,
    );
    const labels = ['Home', 'History'];

    Future<double> capFor(
      WidgetTester tester, {
      required double maxLabelWidth,
      double userScale = 2.0,
    }) async {
      late double cap;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(userScale)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Builder(
              builder: (context) {
                cap = AppNavigationBar.computeLabelScaleCap(
                  context: context,
                  labels: labels,
                  maxLabelWidth: maxLabelWidth,
                  style: style,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      return cap;
    }

    testWidgets('uses full 1.3x cap when width permits', (tester) async {
      // "History" = 7 * 12 * 1.3 = 109.2 -> fits in 120dp.
      expect(
        await capFor(tester, maxLabelWidth: 120),
        AppNavigationBar.maxLabelScale,
      );
    });

    testWidgets('steps down smoothly between 1.0x and 1.3x', (tester) async {
      // 7 * 12 * 1.0 = 84dp, 7 * 12 * 1.3 = 109.2dp -> fits in 98dp.
      final cap = await capFor(tester, maxLabelWidth: 98);
      expect(cap, greaterThan(AppNavigationBar.minLabelScale));
      expect(cap, lessThan(AppNavigationBar.maxLabelScale));
    });

    testWidgets('clamps at 1.0x floor when even normal size overflows', (
      tester,
    ) async {
      // 7 * 12 = 84dp > 60dp -> stays at 1.0x (never hides labels).
      expect(
        await capFor(tester, maxLabelWidth: 60),
        AppNavigationBar.minLabelScale,
      );
    });
  });

  testWidgets('does not disable text scaling globally outside nav bar', (
    tester,
  ) async {
    late TextScaler bodyScaler;
    final destinations = _defaultDestinations();

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(320, 640),
      textScale: 2.0,
      body: Builder(
        builder: (context) {
          bodyScaler = MediaQuery.textScalerOf(context);
          return const Center(child: Text('Body content'));
        },
      ),
    );

    final labelScaler = MediaQuery.textScalerOf(
      tester.element(find.text('Home')),
    );
    expect(bodyScaler.scale(16), 32.0);
    expect(
      labelScaler.scale(10),
      lessThanOrEqualTo(10 * AppNavigationBar.maxLabelScale + 0.001),
    );
    _expectCleanSingleLineAndBounds(tester, destinations);
  });

  testWidgets(
    'extra-long and multi-script labels at 320dp, 2.0x, bold keep semantics',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        int? selected;
        const longDestinations = [
          AppNavDestination(
            label: 'வளாக வரைபடம் Overview',
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
          ),
          AppNavDestination(
            label: 'Peti Fail Media & Video',
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library_rounded),
          ),
          AppNavDestination(
            label: '历史记录与备份 History',
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
          ),
        ];

        await _pumpBar(
          tester,
          destinations: longDestinations,
          size: const Size(320, 640),
          textScale: 2.0,
          boldText: true,
          onSelected: (i) => selected = i,
        );

        _expectCleanSingleLineAndBounds(tester, longDestinations);

        final destFinder = find.byType(NavigationDestination);
        for (var i = 0; i < longDestinations.length; i++) {
          final node = tester.getSemantics(destFinder.at(i));
          expect(node.label, '${longDestinations[i].label}\nTab ${i + 1} of 3');
        }

        await tester.tap(destFinder.at(2));
        await tester.pump();
        expect(selected, 2);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('badged destination retains both label and count in semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final destinations = _defaultDestinations(badgeCount: 7);
      await _pumpBar(tester, destinations: destinations, textScale: 1.5);

      final destFinder = find.byType(NavigationDestination);
      expect(tester.getSemantics(destFinder.at(0)).label, 'Home\nTab 1 of 3');
      expect(tester.getSemantics(destFinder.at(1)).label, contains('Files'));
      expect(tester.getSemantics(destFinder.at(1)).label, contains('7'));
      expect(
        tester.getSemantics(destFinder.at(2)).label,
        'History\nTab 3 of 3',
      );
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('handles RTL, bold text, and bottom SafeArea gesture inset', (
    tester,
  ) async {
    int? selected;
    final destinations = _defaultDestinations();

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(360, 780),
      textScale: 2.0,
      boldText: true,
      textDirection: TextDirection.rtl,
      padding: const EdgeInsets.only(top: 44, bottom: 34),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      onSelected: (i) => selected = i,
    );

    _expectCleanSingleLineAndBounds(tester, destinations);

    final barRect = tester.getRect(find.byType(AppNavigationBar));
    final destFinder = find.byType(NavigationDestination);
    final firstRect = tester.getRect(destFinder.at(0));
    final lastRect = tester.getRect(destFinder.at(2));

    expect(firstRect.left, greaterThan(lastRect.left));
    expect(barRect.bottom - firstRect.bottom, greaterThanOrEqualTo(34));
    expect(firstRect.top - barRect.top, lessThan(1));

    await tester.tap(destFinder.at(1));
    await tester.pump();
    expect(selected, 1);
  });

  testWidgets('maintains bottom viewPadding when keyboard consumes padding', (
    tester,
  ) async {
    final destinations = _defaultDestinations();

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(360, 780),
      textScale: 1.5,
      padding: const EdgeInsets.only(top: 44, bottom: 0),
      viewPadding: const EdgeInsets.only(top: 44, bottom: 34),
      viewInsets: const EdgeInsets.only(bottom: 280),
    );

    _expectCleanSingleLineAndBounds(tester, destinations);

    final barRect = tester.getRect(find.byType(AppNavigationBar));
    final firstRect = tester.getRect(find.byType(NavigationDestination).first);
    expect(barRect.bottom - firstRect.bottom, greaterThanOrEqualTo(34));
  });

  testWidgets('expands height smoothly when label line height requires room', (
    tester,
  ) async {
    final destinations = _defaultDestinations();
    final baseTheme = AppTheme.light();
    final tallLabelTheme = baseTheme.copyWith(
      navigationBarTheme: baseTheme.navigationBarTheme.copyWith(
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 20, height: 1.8, fontWeight: FontWeight.w700),
        ),
      ),
    );

    await _pumpBar(
      tester,
      destinations: destinations,
      size: const Size(412, 800),
      textScale: 1.5,
      theme: tallLabelTheme,
    );

    _expectCleanSingleLineAndBounds(tester, destinations);
    final barHeight = tester.getRect(find.byType(NavigationBar)).height;
    expect(barHeight, greaterThan(AppNavigationBar.baseHeight));
  });

  for (final entry in {
    'light': AppTheme.light(),
    'dark': AppTheme.dark(),
  }.entries) {
    testWidgets('${entry.key} theme meets Flutter a11y guidelines at 320dp', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        final destinations = _defaultDestinations(badgeCount: 0);
        await _pumpBar(
          tester,
          destinations: destinations,
          size: const Size(320, 640),
          textScale: 1.5,
          theme: entry.value,
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        handle.dispose();
      }
    });
  }
}
