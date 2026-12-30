import 'package:material_ui/material_ui.dart';

import 'package:chronofix/core/theme/app_colors.dart';
import 'package:chronofix/core/theme/app_tokens.dart';

/// Light and dark themes built from one component recipe.
abstract final class AppTheme {
  static ThemeData dark() => _build(
    canvas: const Color(0xFF0F172A),
    inputFill: const Color(0xFF272F42),
    status: StatusColors.dark,
    scheme: const ColorScheme.dark(
      primary: Color(0xFF22C55E),
      onPrimary: Color(0xFF052E16),
      secondary: Color(0xFF38BDF8),
      onSecondary: Color(0xFF082F49),
      secondaryContainer: Color(0xFF14532D),
      onSecondaryContainer: Color(0xFFDCFCE7),
      surface: Color(0xFF1B2336),
      onSurface: Color(0xFFF8FAFC),
      surfaceContainerHighest: Color(0xFF272F42),
      onSurfaceVariant: Color(0xFF94A3B8),
      outline: Color(0xFF64748B),
      outlineVariant: Color(0xFF334155),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
    ),
  );

  static ThemeData light() => _build(
    canvas: const Color(0xFFF1F5F9),
    inputFill: const Color(0xFFFFFFFF),
    status: StatusColors.light,
    scheme: const ColorScheme.light(
      primary: Color(0xFF15803D),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF0369A1),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFDCFCE7),
      onSecondaryContainer: Color(0xFF14532D),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0F172A),
      surfaceContainerHighest: Color(0xFFE2E8F0),
      onSurfaceVariant: Color(0xFF475569),
      outline: Color(0xFF64748B),
      outlineVariant: Color(0xFFCBD5E1),
      error: Color(0xFFB91C1C),
      onError: Color(0xFFFFFFFF),
    ),
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required Color canvas,
    required Color inputFill,
    required StatusColors status,
  }) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      extensions: [status],
      scaffoldBackgroundColor: canvas,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: inputFill,
        border: inputBorder(scheme.outline),
        enabledBorder: inputBorder(scheme.outline),
        focusedBorder: inputBorder(scheme.primary, 1.5),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 1.5),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: scheme.secondaryContainer,
        shape: buttonShape,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          shape: buttonShape,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        height: 68,
        labelPadding: const EdgeInsets.fromLTRB(3, 4, 3, 0),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
