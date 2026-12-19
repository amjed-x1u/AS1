import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';

import 'helpers.dart';

void main() {
  testWidgets('a new user starts at the welcome pages', (tester) async {
    final db = await pumpApp(tester);
    addTearDown(db.close);

    expect(find.text('Learn. Understand. Apply. Evolve.'), findsOneWidget);
    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('full onboarding saves the profile and opens Today', (
    tester,
  ) async {
    final db = await pumpApp(tester);
    addTearDown(db.close);

    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');
    expect(appBarTitle('About you'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Omar');
    await tapText(tester, '18 to 24');
    await tapText(tester, 'Get fitter');
    await tapText(tester, 'Intermediate');
    await tapText(tester, 'Dumbbells');
    await tapText(tester, 'Continue');
    expect(appBarTitle('Before you exercise'), findsOneWidget);

    await tester.tap(find.text('No').first);
    await settle(tester);
    await tester.tap(find.text('No').last);
    await settle(tester);
    await tapText(tester, 'Finish');

    expect(appBarTitle('Today'), findsOneWidget);
    expect(find.text('Hello, Omar'), findsOneWidget);

    final saved = await tester.runAsync(
      () => DriftProfileRepository(db).load(),
    );
    expect(saved!.displayName, 'Omar');
    expect(saved.ageRange, AgeRange.age18to24);
    expect(saved.goals, {Goal.fitness});
    expect(saved.fitnessLevel, FitnessLevel.intermediate);
    expect(saved.equipment, {Equipment.dumbbells});
    expect(saved.exerciseRestricted, isFalse);
  });

  testWidgets('under 16 shows a notice and cannot continue', (tester) async {
    final db = await pumpApp(tester);
    addTearDown(db.close);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');

    await tapText(tester, 'Under 16');

    expect(find.textContaining('aged 16 and over'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a "yes" on the safety check shows the gentle-activity note', (
    tester,
  ) async {
    final db = await pumpApp(tester);
    addTearDown(db.close);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');
    await tapText(tester, '25 to 34');
    await tapText(tester, 'Continue');

    // Finish stays disabled until both questions are answered.
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.tap(find.text('Yes').first);
    await settle(tester);
    await tester.tap(find.text('No').last);
    await settle(tester);

    expect(find.textContaining('gentle activity only'), findsOneWidget);
    await tapText(tester, 'Finish');

    final saved = await tester.runAsync(
      () => DriftProfileRepository(db).load(),
    );
    expect(saved!.exerciseRestricted, isTrue);
    expect(saved.displayName, isNull);
  });

  testWidgets('choosing Arabic on the welcome page translates onboarding', (
    tester,
  ) async {
    final db = await pumpApp(tester);
    addTearDown(db.close);

    await tapText(tester, 'العربية');

    expect(find.text('اختر لغتك'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
  });
}
