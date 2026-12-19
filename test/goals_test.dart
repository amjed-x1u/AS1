import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/goals/domain/weekly_goals.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  test('goals met and bar fractions', () {
    const goals = WeeklyGoals(focusMinutes: 60, workouts: 0, activeDays: 3);
    const p = WeeklyProgress(
      goals: goals,
      focusMinutes: 90,
      workouts: 2,
      activeDays: 1,
    );
    // No workout goal: only two goals count, and workouts never "meet" it.
    expect(p.goalsSet, 2);
    expect(p.goalsMet, 1);
    expect(WeeklyProgress.fraction(90, 60), 1.0);
    expect(WeeklyProgress.fraction(1, 3), closeTo(0.333, 0.001));
    expect(WeeklyProgress.fraction(5, 0), 0);
  });

  testWidgets('Progress shows the last 7 days against editable goals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 18));
    // Saved before the app starts, so no app query is waiting on the
    // database at the same time.
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final study = DriftStudyRepository(db);
      final subject = await study.addSubject('Math', 0);
      final xp = ProgressionService(DriftXpRepository(db), clock: clock.call);
      // Today: 30 minutes. 10 days ago: too old to count.
      for (final (daysAgo, minutes) in [(0, 30), (10, 45)]) {
        final start = clock().subtract(Duration(days: daysAgo, hours: 1));
        final s = await study.saveSession(
          subjectId: subject.id,
          plannedMinutes: minutes,
          focusedMinutes: minutes,
          startedAt: start,
          endedAt: start.add(Duration(minutes: minutes)),
        );
        if (daysAgo == 0) {
          await xp.award(
            XpRules.focusSession(sessionId: '${s.id}', minutes: minutes),
          );
        }
      }
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Weekly goals'), 200);
    expect(find.text('30 / 150'), findsOneWidget); // focus minutes
    expect(find.text('0 / 3'), findsOneWidget); // workouts
    expect(find.text('1 / 5'), findsOneWidget); // active days
    expect(find.text('Last 7 days · 0 of 3 met'), findsOneWidget);

    await tapText(tester, 'Edit goals');
    await tapText(tester, '60');
    await tapText(tester, 'No goal');
    await tapText(tester, 'Save');
    expect(find.text('30 / 150'), findsNothing);
    expect(find.text('0 / 3'), findsNothing); // no workout goal now
    // 30 of 60 minutes and 1 of 5 days: neither is met yet.
    expect(find.text('30 / 60'), findsOneWidget);
    expect(find.text('Last 7 days · 0 of 2 met'), findsOneWidget);
  });
}
