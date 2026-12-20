import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds the app's [ThemeData] from the design tokens in this folder.
///
/// Dark and light use the same structure with a different [AppPalette].
abstract final class AppTheme {
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData light() => _build(AppPalette.light, Brightness.light);

  static ThemeData _build(AppPalette c, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final onAccent = isDark ? c.background : Colors.white;
    final scheme =
        (isDark ? const ColorScheme.dark() : const ColorScheme.light())
            .copyWith(
              primary: c.study,
              onPrimary: onAccent,
              secondary: c.fitness,
              onSecondary: onAccent,
              tertiary: c.mind,
              surface: c.surface,
              onSurface: c.textPrimary,
              onSurfaceVariant: c.textSecondary,
              outline: c.outline,
              error: c.error,
              // Material's default containers are purple and teal; use
              // deep (dark theme) or pale (light theme) pillar colors.
              primaryContainer: isDark
                  ? const Color(0xFF1E3A66)
                  : const Color(0xFFD9E4F8),
              onPrimaryContainer: isDark
                  ? const Color(0xFFD6E4FF)
                  : const Color(0xFF0F2E66),
              secondaryContainer: isDark
                  ? const Color(0xFF15402C)
                  : const Color(0xFFD3EEDF),
              onSecondaryContainer: isDark
                  ? const Color(0xFFC8F2DC)
                  : const Color(0xFF0A3D26),
              tertiaryContainer: isDark
                  ? const Color(0xFF3A2D66)
                  : const Color(0xFFE6DEFA),
              onTertiaryContainer: isDark
                  ? const Color(0xFFE6DEFF)
                  : const Color(0xFF2E1A6B),
            );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );

    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      textTheme: AppTypography.textTheme(base.textTheme, c),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.study.withValues(alpha: 0.18),
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamilyFallback: AppTypography.fontFallback,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? c.textPrimary
                : c.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.study
                : c.textSecondary,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSpacing.radius),
          ),
          side: BorderSide(color: c.outline),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        minVerticalPadding: AppSpacing.sm,
      ),
      dividerTheme: DividerThemeData(color: c.outline),
    );
  }
}
