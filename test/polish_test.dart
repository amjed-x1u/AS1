import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  test('deleting a subject removes its sessions but keeps XP', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final study = DriftStudyRepository(db);
    final math = await study.addSubject('Math', 0);
    final art = await study.addSubject('Art', 1);
    final t = DateTime(2026, 12, 19, 9);
    for (final s in [math, art]) {
      await study.saveSession(
        subjectId: s.id,
        plannedMinutes: 25,
        focusedMinutes: 25,
        startedAt: t,
        endedAt: t,
      );
    }
    await ProgressionService(DriftXpRepository(db))
        .award(XpRules.focusSession(sessionId: 'study-1', minutes: 25));

    await study.deleteSubject(math.id);

    expect((await study.watchSubjects().first).map((s) => s.name), ['Art']);
    final sessions = await study
        .watchSessionsBetween(DateTime(2026), DateTime(2027))
        .first;
    expect(sessions.map((s) => s.subjectId), [art.id]);
    expect(await DriftXpRepository(db).all(), hasLength(1));
  });

  testWidgets('a subject can be deleted after confirming', (tester) async {
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.runAsync(() => DriftStudyRepository(db).addSubject('Math', 0));
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Edit subject'));
    await settle(tester);
    await tapText(tester, 'Delete subject');
    expect(find.text('Delete Math?'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(find.text('Math'), findsWidgets);
    await tapText(tester, 'Delete subject');
    await tapText(tester, 'Delete');
    expect(find.text('Math'), findsNothing);
  });

  testWidgets('editing the profile changes the suggested workout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Train'),
      ),
    );
    await settle(tester);
    expect(find.text('Beginner full body'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tapText(tester, 'Sara');
    expect(appBarTitle('Edit profile'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sara K');
    await tapText(tester, 'Intermediate');
    await tapText(tester, 'Exercise with caution');
    await tapText(tester, 'Save');
    expect(find.text('Sara K'), findsOneWidget); // back in Settings

    final saved = await tester.runAsync(
      () => DriftProfileRepository(db).load(),
    );
    expect(saved!.fitnessLevel, FitnessLevel.intermediate);
    expect(saved.exerciseRestricted, isTrue);
    expect(saved.ageRange, sampleProfile.ageRange);

    // Let the "Profile saved" message go away, then go back to Train.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    // With caution on, only gentle plans are suggested.
    expect(find.text('Gentle start'), findsOneWidget);
    expect(find.text('Beginner full body'), findsNothing);
  });
}
