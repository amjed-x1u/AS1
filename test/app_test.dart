import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

import 'helpers.dart';

/// Tests for the main app shell, for a user who already finished onboarding.
void main() {
  testWidgets('opens on the Today tab and greets the user', (tester) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    expect(appBarTitle('Today'), findsOneWidget);
    expect(find.text('Hello, Sara'), findsOneWidget);
    expect(find.text('Learn. Understand. Apply. Evolve.'), findsOneWidget);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('0 / 400 XP to level 2'), findsOneWidget);
  });

  testWidgets('Progress shows level and attributes, updated live', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await settle(tester);
    expect(appBarTitle('Progress'), findsOneWidget);
    expect(find.text('No active days yet'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Strength'), 300);
    expect(find.text('Strength'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await settle(tester);

    // Give XP the way a feature will, and the screen updates by itself.
    await tester.runAsync(
      () => ProgressionService(DriftXpRepository(db)).award(
        XpRules.cardAction(cardId: 'muscles', attribute: Attribute.strength),
      ),
    );
    await settle(tester);
    expect(find.text('40 XP in total'), findsOneWidget);
    expect(find.text('1 active day'), findsOneWidget);
  });

  testWidgets('each tab opens its own screen', (tester) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    const tabs = {
      'Learn': 'Short ideas from science, each linked to something you can do today.',
      'Train': 'Suggested for you',
      'Today': 'Daily check-in',
    };
    for (final MapEntry(key: tab, value: note) in tabs.entries) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await settle(tester);
      expect(appBarTitle(tab), findsOneWidget, reason: '$tab title');
      expect(find.text(note), findsOneWidget, reason: '$tab note');
    }
  });

  testWidgets('switching to Arabic translates the app and flips it to RTL', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.ltr,
    );

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'العربية');
    expect(appBarTitle('الإعدادات'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(appBarTitle('اليوم'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(NavigationBar))),
      TextDirection.rtl,
    );
  });

  testWidgets('the chosen language is remembered after a restart', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'العربية');

    // "Restart": throw the app away and start it again on the same data.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, db: db);

    expect(appBarTitle('اليوم'), findsOneWidget);
  });

  testWidgets('"Same as device" returns to the phone language', (tester) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'العربية');
    // Settings is longer than the test screen; scroll back to the top.
    await tester.scrollUntilVisible(find.text('لغة الجهاز'), -200);
    await tapText(tester, 'لغة الجهاز');

    expect(appBarTitle('Settings'), findsOneWidget);
  });

  testWidgets('settings shows the profile and the privacy note', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);

    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('18 to 24 · Beginner'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Nothing is sent'),
      200,
    );
    expect(
      find.text(
        'Your data is stored only on this device. Nothing is sent to a server.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('reset all data asks first, then returns to onboarding', (
    tester,
  ) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);

    // Cancel keeps everything.
    await tester.scrollUntilVisible(find.text('Reset all data'), 200);
    await tapText(tester, 'Reset all data');
    await tapText(tester, 'Cancel');
    expect(appBarTitle('Settings'), findsOneWidget);

    await tapText(tester, 'Reset all data');
    await tapText(tester, 'Delete');
    expect(find.text('Choose your language'), findsOneWidget);
    expect(await tester.runAsync(() => db.select(db.profiles).get()), isEmpty);
  });
}
