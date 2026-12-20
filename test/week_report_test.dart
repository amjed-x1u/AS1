import 'package:flutter_test/flutter_test.dart';
import 'package:student_system/core/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progress/domain/week_report.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/study/domain/study.dart';
import 'package:student_system/features/workout/domain/workout.dart';

import 'helpers.dart';

final now = DateTime(2026, 12, 20, 18);

XpEvent xp(
  int daysAgo,
  int amount, {
  XpSource source = XpSource.focusSession,
}) => XpEvent(
  source: source,
  sourceId: '$daysAgo-$amount-${source.name}',
  amount: amount,
  attribute: Attribute.focus,
  createdAt: DateTime(2026, 12, 20 - daysAgo, 9),
);

StudySession session(int daysAgo, int minutes) => StudySession(
  id: daysAgo,
  subjectId: 1,
  plannedMinutes: 25,
  focusedMinutes: minutes,
  startedAt: DateTime(2026, 12, 20 - daysAgo, 9),
  endedAt: DateTime(2026, 12, 20 - daysAgo, 10),
);

WorkoutSession workout(int daysAgo, {int done = 8}) => WorkoutSession(
  id: daysAgo,
  templateId: 'beginner_full',
  startedAt: DateTime(2026, 12, 20 - daysAgo, 17),
  endedAt: DateTime(2026, 12, 20 - daysAgo, 17, 20),
  setsDone: done,
  setsPlanned: 8,
);

void main() {
  test('splits the last 14 days into this week and last week', () {
    final report = WeekReport.build(
      events: [
        xp(0, 30), // today: this week
        xp(6, 10), // 6 days ago: still this week
        xp(6, 40, source: XpSource.cardAction),
        xp(7, 25), // 7 days ago: last week
        xp(13, 5), // last day of last week
        xp(14, 99), // older: not counted
      ],
      sessions: [session(1, 25), session(8, 50), session(20, 50)],
      workouts: [workout(2), workout(3, done: 2), workout(9)],
      now: now,
    );
    final a = report.thisWeek, b = report.lastWeek;
    expect(
      [a.xp, a.focusMinutes, a.workouts, a.cards, a.activeDays],
      [
        80,
        25,
        1, // the second workout did fewer than half the sets
        1,
        2,
      ],
    );
    expect(
      [b.xp, b.focusMinutes, b.workouts, b.cards, b.activeDays],
      [30, 50, 1, 0, 2],
    );
  });

  test('a new user sees zeros, not an error', () {
    final r = WeekReport.build(
      events: const [],
      sessions: const [],
      workouts: const [],
      now: now,
    );
    expect(r.thisWeek.xp, 0);
    expect(r.lastWeek.activeDays, 0);
  });

  testWidgets('Progress shows this week next to last week', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(now);
    final db = memoryDatabase();
    addTearDown(db.close);
    // Last week 30 XP (a workout), this week 40 (a focus session): only the
    // XP row gets an "up" arrow; active days are 1 and 1.
    await tester.runAsync(() async {
      final service = ProgressionService(
        DriftXpRepository(db),
        clock: () => now.subtract(const Duration(days: 8)),
      );
      await service.award(
        XpRules.workout(workoutId: 'old', level: FitnessLevel.beginner),
      );
      await ProgressionService(
        DriftXpRepository(db),
        clock: clock.call,
      ).award(XpRules.focusSession(sessionId: 's1', minutes: 40));
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);
    await tester.tap(find.text('Progress').last);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Active days').first, 200);

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('XP earned'), findsOneWidget);
    expect(find.text('Last week: 30'), findsOneWidget); // beginner workout
    expect(find.text('Last week: 1'), findsOneWidget); // active days
    expect(find.text('40'), findsWidgets);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);

    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(ar.weekLastWeek('3'), 'الأسبوع الماضي: 3');
  });
}
