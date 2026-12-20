import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/theme/app_colors.dart';
import 'package:student_system/core/theme/app_palette.dart';
import 'package:student_system/core/theme/app_theme.dart';

import 'helpers.dart';

/// WCAG contrast ratio between two colors (1 = none, 21 = black on white).
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('the dark theme uses the Student System background', () {
    final theme = AppTheme.dark();
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.extension<AppPalette>(), AppPalette.dark);
  });

  test('the light theme is light and carries the light palette', () {
    final theme = AppTheme.light();
    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppPalette.light.background);
    expect(theme.extension<AppPalette>(), AppPalette.light);
  });

  for (final (name, c) in [
    ('dark', AppPalette.dark),
    ('light', AppPalette.light),
  ]) {
    test('$name: text meets WCAG AA contrast (4.5:1) on every background', () {
      for (final bg in [c.background, c.surface, c.surfaceRaised]) {
        expect(contrast(c.textPrimary, bg), greaterThanOrEqualTo(4.5));
        expect(contrast(c.textSecondary, bg), greaterThanOrEqualTo(4.5));
      }
    });

    test('$name: accent colors are readable (3:1) on the backgrounds', () {
      // Accents color icons, progress bars and short bold labels, so they
      // need at least the WCAG 3:1 ratio for graphics and large text.
      for (final bg in [c.background, c.surface]) {
        for (final accent in [
          c.study,
          c.fitness,
          c.mind,
          c.discipline,
          c.error,
          ...c.subjectPalette,
        ]) {
          expect(contrast(accent, bg), greaterThanOrEqualTo(3));
        }
      }
    });
  }

  for (final theme in [AppTheme.dark(), AppTheme.light()]) {
    test('${theme.brightness.name}: containers use the app colors and are '
        'readable', () {
      // "Add subject" and selected filter chips use these containers.
      // Material's defaults are purple and teal.
      final s = theme.colorScheme;
      for (final (on, bg) in [
        (s.onPrimaryContainer, s.primaryContainer),
        (s.onSecondaryContainer, s.secondaryContainer),
        (s.onTertiaryContainer, s.tertiaryContainer),
      ]) {
        expect(contrast(on, bg), greaterThanOrEqualTo(4.5));
      }
      for (final purple in const [
        Color(0xFF6200EE),
        Color(0xFFBB86FC),
        Color(0xFF3700B3),
      ]) {
        expect(s.primaryContainer, isNot(purple));
      }
      expect(s.secondaryContainer, isNot(const Color(0xFF03DAC6)));
    });
  }

  test('light accents also reach 4.5:1 on white, for text', () {
    final c = AppPalette.light;
    for (final accent in [c.study, c.fitness, c.mind, c.discipline, c.error]) {
      expect(contrast(accent, c.surface), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('choosing Light in settings switches the app and is remembered', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(NavigationBar).first)).brightness;
    expect(brightness(), Brightness.dark);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'Light');
    expect(
      Theme.of(tester.element(find.byType(AppBar))).brightness,
      Brightness.light,
    );

    // "Restart" on the same data: still light.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db: db);
    expect(brightness(), Brightness.light);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'Dark');
    expect(
      Theme.of(tester.element(find.byType(AppBar))).brightness,
      Brightness.dark,
    );
  });
}
