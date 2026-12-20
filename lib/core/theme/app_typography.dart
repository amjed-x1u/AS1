import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Text styles for the whole app.
///
/// Sizes follow the Material 3 type scale. Latin text uses the platform font
/// (Roboto). Arabic letters come from the bundled Noto Sans Arabic font, so
/// they show at once on every platform, including the web, where a font that
/// is downloaded on demand can briefly show empty boxes.
abstract final class AppTypography {
  /// Fonts tried, in order, for characters the main font does not have.
  static const fontFallback = ['NotoSansArabic'];

  static TextTheme textTheme(TextTheme base, AppPalette colors) {
    return base
        .copyWith(
          headlineMedium: base.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          bodyLarge: base.bodyLarge?.copyWith(height: 1.5),
          bodyMedium: base.bodyMedium?.copyWith(
            height: 1.5,
            color: colors.textSecondary,
          ),
        )
        .apply(
          bodyColor: colors.textPrimary,
          displayColor: colors.textPrimary,
          fontFamilyFallback: fontFallback,
        );
  }
}
