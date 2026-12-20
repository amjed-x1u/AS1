import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The app's own colors for one theme (dark or light).
///
/// Screens read them with `context.colors`, so the same screen looks right
/// in both themes. It is a [ThemeExtension]: Flutter keeps it inside the
/// [ThemeData], next to Material's own colors.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.study,
    required this.fitness,
    required this.mind,
    required this.discipline,
    required this.error,
    required this.subjectPalette,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final Color study;
  final Color fitness;
  final Color mind;
  final Color discipline;
  final Color error;

  /// Colors a user can give their subjects. Saved as an index (0 to 5).
  final List<Color> subjectPalette;

  Color subject(int index) => subjectPalette[index % subjectPalette.length];

  static const dark = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceRaised: AppColors.surfaceRaised,
    outline: AppColors.outline,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    study: AppColors.study,
    fitness: AppColors.fitness,
    mind: AppColors.mind,
    discipline: AppColors.discipline,
    error: AppColors.error,
    subjectPalette: AppColors.subjectPalette,
  );

  /// Darker accents than the dark theme, so text and icons in these colors
  /// keep at least the WCAG AA contrast ratio (4.5:1) on white.
  static const light = AppPalette(
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFECEFF3),
    outline: Color(0xFFD3D9E1),
    textPrimary: Color(0xFF14181F),
    textSecondary: Color(0xFF4E5866),
    study: Color(0xFF1F5FCC),
    fitness: Color(0xFF0B7A4B),
    mind: Color(0xFF6A46D1),
    discipline: Color(0xFF8F5A00),
    error: Color(0xFFC0392B),
    subjectPalette: [
      Color(0xFF1F5FCC), // blue
      Color(0xFF0B7A4B), // green
      Color(0xFF6A46D1), // violet
      Color(0xFF8F5A00), // amber
      Color(0xFFB8452A), // coral
      Color(0xFF00727F), // teal
    ],
  );

  @override
  AppPalette copyWith() => this;

  /// Themes switch at once, without blending, so this returns one of the two.
  @override
  AppPalette lerp(AppPalette? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// `context.colors.study` instead of a fixed dark-theme color.
extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
