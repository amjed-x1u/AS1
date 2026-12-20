import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/features/knowledge/application/saved_cards_controller.dart';
import 'package:student_system/features/onboarding/application/profile_controller.dart';
import 'package:student_system/features/settings/application/theme_controller.dart';
import 'package:student_system/features/settings/data/settings_repository.dart';

import 'helpers.dart';

void main() {
  test('saving and removing cards is kept in the settings', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    ProviderContainer start() {
      final c = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final c = start();
    await c.read(savedCardsProvider.future);
    final saved = c.read(savedCardsProvider.notifier);
    await saved.toggle('retrieval');
    await saved.toggle('muscles');
    await saved.toggle('retrieval'); // tapping again removes it
    expect(c.read(savedCardsProvider).value, {'muscles'});

    // A fresh start reads the same list back.
    final again = start();
    expect(await again.read(savedCardsProvider.future), {'muscles'});
    expect(
      await DriftSettingsRepository(db).read(SavedCardsController.key),
      'muscles',
    );
  });

  test('reset forgets saved cards and the theme choice', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    await c.read(savedCardsProvider.future);
    await c.read(themeControllerProvider.future);
    await c.read(savedCardsProvider.notifier).toggle('muscles');
    await c.read(themeControllerProvider.notifier).setMode(ThemeMode.light);

    await c.read(profileControllerProvider.notifier).resetAllData();

    expect(await c.read(savedCardsProvider.future), isEmpty);
    expect(await c.read(themeControllerProvider.future), ThemeMode.dark);
  });

  testWidgets('a saved card shows under the Saved filter on Learn', (
    tester,
  ) async {
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.text('Learn').last);
    await settle(tester);

    await tester.tap(find.text('Saved (0)'));
    await settle(tester);
    expect(find.textContaining('No saved cards yet'), findsOneWidget);
    await tester.tap(find.text('Saved (0)'));
    await settle(tester);

    await tapText(tester, 'Why testing yourself beats rereading');
    await tester.tap(find.byTooltip('Save this card'));
    await settle(tester);
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    await tester.scrollUntilVisible(find.text('Saved (1)'), -200);
    await tester.tap(find.text('Saved (1)'));
    await settle(tester);
    expect(find.text('Why testing yourself beats rereading'), findsOneWidget);
    expect(find.text('How muscles get stronger'), findsNothing);
  });
}
