import 'package:material_ui/material_ui.dart';

/// Status colors per brightness. Each keeps readable contrast on its surface.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.info,
    required this.warning,
    required this.danger,
    required this.special,
    required this.neutral,
  });

  static const dark = StatusColors(
    success: Color(0xFF22C55E),
    info: Color(0xFF38BDF8),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFF87171),
    special: Color(0xFFA78BFA),
    neutral: Color(0xFF94A3B8),
  );

  static const light = StatusColors(
    success: Color(0xFF166534),
    info: Color(0xFF075985),
    warning: Color(0xFF92400E),
    danger: Color(0xFFB91C1C),
    special: Color(0xFF6D28D9),
    neutral: Color(0xFF475569),
  );

  final Color success;
  final Color info;
  final Color warning;
  final Color danger;
  final Color special;
  final Color neutral;

  @override
  StatusColors copyWith() => this;

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      special: Color.lerp(special, other.special, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
    );
  }
}

extension StatusColorsContext on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}
