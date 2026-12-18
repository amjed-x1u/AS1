import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/theme/app_colors.dart';
import 'package:student_system/core/theme/app_theme.dart';

/// WCAG contrast ratio between two colors (1 = none, 21 = black on white).
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('the theme is dark and uses the Student System background', () {
    final theme = AppTheme.dark();
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });

  test('text colors meet WCAG AA contrast (4.5:1) on every background', () {
    for (final bg in [
      AppColors.background,
      AppColors.surface,
      AppColors.surfaceRaised,
    ]) {
      expect(contrast(AppColors.textPrimary, bg), greaterThanOrEqualTo(4.5));
      expect(contrast(AppColors.textSecondary, bg), greaterThanOrEqualTo(4.5));
    }
  });
}
