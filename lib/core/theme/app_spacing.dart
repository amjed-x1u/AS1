/// Spacing and corner sizes, on a 4-point grid.
///
/// Using these names instead of raw numbers keeps every screen aligned.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  static const double radius = 16;

  /// Smallest comfortable size for anything a finger taps.
  static const double minTouchTarget = 48;
}
