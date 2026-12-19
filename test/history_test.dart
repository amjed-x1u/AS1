import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/knowledge/data/knowledge_repository.dart';
import 'package:student_system/features/knowledge/domain/card_progress.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progress/domain/history.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/study/data/study_repository.dart';
import 'package:student_system/features/workout/data/workout_repository.dart';

import 'helpers.dart';

XpEvent at(DateTime t, int amount) => XpEvent(
  source: XpSource.focusSession,
  sourceId: '$t',
  amount: amount,
  attribute: Attribute.focus,
  createdAt: t,
);

Finder semantics(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  group('History.dailyXp', () {
    final now = DateTime(2026, 12, 19, 15);

    test('sums each day, fills empty days, oldest first', () {
      final days = History.dailyXp(
        [
          at(DateTime(2026, 12, 19, 9), 25),
          at(DateTime(2026, 12, 19, 20), 10),
          at(DateTime(2026, 12, 17, 23, 59), 30),
          at(DateTime(2026, 12, 13), 99), // older than 7 days
        ],
        now,
        days: 7,
      );
      expect(days, hasLength(7));
      expect(days.first.day, DateTime(2026, 12, 13 + 0));
      expect(days.map((d) => d.xp), [99, 0, 0, 0, 30, 0, 35]);
      expect(days.last.day, DateTime(2026, 12, 19));
    });

    test('30 days crosses months', () {
      final days = History.dailyXp(
        [at(DateTime(2026, 11, 20, 8), 5)],
        now,
        days: 30,
      );
      expect(days.first.day, DateTime(2026, 11, 20));
      expect(days.first.xp, 5);
      expect(days.fold(0, (s, d) => s + d.xp), 5);
    });
  });

  testWidgets('Progress shows the chart, totals and recent activity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 18));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final xp = ProgressionService(DriftXpRepository(db), clock: clock.call);
      await xp.award(XpRules.focusSession(sessionId: 'study-1', minutes: 25));
      await xp.award(
        XpRules.workout(workoutId: 'w1', level: FitnessLevel.beginner),
      );
      final study = DriftStudyRepository(db);
      final subject = await study.addSubject('Math', 0);
      await study.saveSession(
        subjectId: subject.id,
        plannedMinutes: 25,
        focusedMinutes: 25,
        startedAt: clock.now,
        endedAt: clock.now,
      );
      await DriftWorkoutRepository(db).save(
        templateId: 'beginner_full',
        startedAt: clock.now,
        endedAt: clock.now,
        setsDone: 8,
        setsPlanned: 8,
      );
      await DriftCardProgressRepository(db).complete(
        CardProgress(
          cardId: 'muscles',
          completedAt: clock.now,
          reviewStep: 0,
          nextReviewAt: ReviewSchedule.firstReview(clock.now),
        ),
      );
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await settle(tester);
    // Weekly goals and the calendar come first; scroll down to the chart.
    await tester.scrollUntilVisible(find.text('55 XP in this period'), 200);
    expect(find.text('55 XP in this period'), findsOneWidget);
    expect(
      semantics('XP per day for the last 7 days, 55 XP in total'),
      findsOneWidget,
    );
    await tapText(tester, '30 days');
    expect(
      semantics('XP per day for the last 30 days, 55 XP in total'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text('Cards learned'), 200);
    expect(find.text('25 min'), findsOneWidget);
    expect(find.text('Focus sessions'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Recent activity'), 300);
    await tester.scrollUntilVisible(find.text('+30 XP'), 200);
    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('+25 XP'), findsOneWidget);
  });
}
