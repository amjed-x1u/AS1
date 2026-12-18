import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Text styles for the whole app.
///
/// Sizes follow the Material 3 type scale. Fonts are the phone's own for now
/// (Roboto on Android, with Noto for Arabic); a custom font can be added later
/// without changing any screen.
abstract final class AppTypography {
  static TextTheme textTheme(TextTheme base) {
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
            color: AppColors.textSecondary,
          ),
        )
        .apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        );
  }
}
