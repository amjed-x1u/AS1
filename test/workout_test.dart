import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/core/l10n/generated/app_localizations.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/core/time/clock.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/workout/application/workout_controller.dart';
import 'package:student_system/features/workout/data/workout_repository.dart';
import 'package:student_system/features/workout/domain/workout.dart';

import 'helpers.dart';

void main() {
  final plans = WorkoutContent.parse(
    File('assets/content/workouts.json').readAsStringSync(),
  );
  WorkoutTemplate plan(String id) => plans.firstWhere((p) => p.id == id);

  UserProfile profile({
    FitnessLevel level = FitnessLevel.beginner,
    Set<Equipment> equipment = const {Equipment.none},
    bool restricted = false,
  }) => UserProfile(
    ageRange: AgeRange.age18to24,
    fitnessLevel: level,
    equipment: equipment,
    exerciseRestricted: restricted,
    createdAt: DateTime(2026, 12, 19),
  );

  group('content', () {
    test('every plan and exercise is complete in English and Arabic', () {
      expect(plans, hasLength(10));
      for (final p in plans) {
        expect(p.title.values.keys, containsAll(['en', 'ar']), reason: p.id);
        expect(p.summary.values.keys, containsAll(['en', 'ar']), reason: p.id);
        for (final i in p.items) {
          expect(i.exercise.name.values.keys, containsAll(['en', 'ar']));
          expect(i.exercise.steps.values.keys, containsAll(['en', 'ar']));
          expect((i.reps ?? 0) > 0 || (i.seconds ?? 0) > 0, isTrue);
          // A plan never needs equipment it does not list.
          expect(
            {...p.equipment, Equipment.none}.containsAll(i.exercise.equipment),
            isTrue,
          );
        }
      }
    });

    test('gentle plans only use gentle exercises', () {
      for (final p in plans.where((p) => p.gentle)) {
        for (final i in p.items) {
          expect(i.exercise.gentle, isTrue, reason: '${p.id}/${i.exercise.id}');
        }
      }
    });
  });

  group('WorkoutPlanner', () {
    test(
      'bodyweight beginners get bodyweight plans, beginner full body first',
      () {
        final available = WorkoutPlanner.available(plans, profile());
        expect(available.every((p) => p.equipment.length == 1), isTrue);
        expect(available.map((p) => p.id), isNot(contains('dumbbell_upper')));
        expect(WorkoutPlanner.suggested(plans, profile())!.id, 'beginner_full');
      },
    );

    test('restricted users still get the short gentle plans', () {
      final available = WorkoutPlanner.available(
        plans,
        profile(restricted: true),
      );
      expect(available.every((p) => p.gentle), isTrue);
      expect(
        available.map((p) => p.id),
        containsAll(['gentle_start', 'study_break', 'gentle_stretch']),
      );
      final studyBreak = plans.firstWhere((p) => p.id == 'study_break');
      expect(studyBreak.minutes, lessThanOrEqualTo(5));
    });

    test('plan filters pick short, strength, cardio and gentle plans', () {
      List<String> ids(PlanFilter f) => [
        for (final p in plans)
          if (f.matches(p)) p.id,
      ];
      expect(ids(PlanFilter.all), hasLength(plans.length));
      expect(
        ids(PlanFilter.short),
        containsAll(['study_break', 'gentle_stretch']),
      );
      expect(ids(PlanFilter.short), isNot(contains('beginner_full')));
      expect(ids(PlanFilter.cardio), contains('beginner_cardio'));
      expect(ids(PlanFilter.cardio), isNot(contains('beginner_full')));
      expect(ids(PlanFilter.strength), contains('beginner_full'));
      expect(ids(PlanFilter.strength), isNot(contains('gentle_start')));
      expect(
        ids(PlanFilter.gentle),
        containsAll(['gentle_start', 'study_break']),
      );
    });

    test('last done counts only real workouts and calendar days', () {
      WorkoutSession w(String id, DateTime at, int sets) => WorkoutSession(
        id: 0,
        templateId: id,
        startedAt: at,
        endedAt: at.add(const Duration(minutes: 20)),
        setsDone: sets,
        setsPlanned: 8,
      );
      final last = lastDoneByPlan([
        w('beginner_full', DateTime(2026, 12, 10, 18), 8),
        w('beginner_full', DateTime(2026, 12, 16, 7), 6),
        w('beginner_cardio', DateTime(2026, 12, 18, 9), 2), // too few sets
      ]);
      expect(last['beginner_full'], DateTime(2026, 12, 16, 7));
      expect(last.containsKey('beginner_cardio'), isFalse);

      final now = DateTime(2026, 12, 19, 0, 30);
      expect(calendarDaysAgo(DateTime(2026, 12, 19, 0, 1), now), 0);
      expect(calendarDaysAgo(DateTime(2026, 12, 18, 23, 59), now), 1);
      expect(calendarDaysAgo(DateTime(2026, 12, 16, 7), now), 3);
    });

    test('last done reads naturally in English and Arabic', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(en.planLastDone(0), 'Done today');
      expect(en.planLastDone(1), 'Done yesterday');
      expect(en.planLastDone(5), 'Last done 5 days ago');
      expect(ar.planLastDone(1), 'أنجزتها أمس');
      expect(ar.planLastDone(2), 'آخر مرة قبل يومين');
      expect(ar.planLastDone(3), 'آخر مرة قبل 3 أيام');
      expect(ar.planLastDone(11), 'آخر مرة قبل 11 يومًا');
    });

    test('equipment unlocks plans, and a gym has everything', () {
      final withDumbbells = WorkoutPlanner.available(
        plans,
        profile(equipment: {Equipment.dumbbells}),
      );
      expect(withDumbbells.map((p) => p.id), contains('dumbbell_upper'));
      final gym = WorkoutPlanner.available(
        plans,
        profile(equipment: {Equipment.gym}),
      );
      expect(gym, hasLength(plans.length));
    });

    test('the suggestion follows the fitness level', () {
      expect(
        WorkoutPlanner.suggested(
          plans,
          profile(level: FitnessLevel.intermediate),
        )!.id,
        'intermediate_strength',
      );
    });

    test('users who need caution only get gentle plans', () {
      final available = WorkoutPlanner.available(
        plans,
        profile(restricted: true, equipment: {Equipment.gym}),
      );
      expect(available, isNotEmpty);
      expect(available.every((p) => p.gentle), isTrue);
      expect(
        WorkoutPlanner.suggested(
          plans,
          profile(restricted: true, level: FitnessLevel.advanced),
        )!.gentle,
        isTrue,
      );
    });
  });

  group('WorkoutController', () {
    late AppDatabase db;
    late FakeClock clock;
    late ProviderContainer container;

    setUp(() {
      db = memoryDatabase();
      clock = FakeClock(DateTime(2026, 12, 19, 17));
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock.call),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<WorkoutResult> run(WorkoutTemplate p, {int? sets}) async {
      final provider = workoutControllerProvider(p.id);
      container.listen(provider, (_, _) {});
      final c = container.read(provider.notifier);
      c.start();
      final todo = sets ?? p.totalSets;
      for (var i = 0; i < todo; i++) {
        clock.advance(const Duration(seconds: 45));
        c.completeSet(p);
        c.skipRest();
      }
      clock.advance(Duration(minutes: p.minutes ~/ 2));
      c.stop(); // no-op when already finished
      expect(container.read(provider).phase, WorkoutPhase.summary);
      await c.save(p, effort: 6, notes: '  felt good  ');
      final result = container.read(provider).result!;
      container.invalidate(provider);
      return result;
    }

    test('sets and exercises advance in order, with rest between', () {
      final p = plan('beginner_full');
      final provider = workoutControllerProvider(p.id);
      container.listen(provider, (_, _) {});
      final c = container.read(provider.notifier);
      c.start();
      c.completeSet(p);
      var s = container.read(provider);
      expect(s.phase, WorkoutPhase.rest);
      expect(s.restLeft, const Duration(seconds: 60));
      expect((s.itemIndex, s.setIndex, s.setsDone), (0, 1, 1));
      c.skipRest();
      c.completeSet(p);
      c.skipRest();
      s = container.read(provider);
      expect((s.itemIndex, s.setIndex, s.setsDone), (1, 0, 2));
      c.skipExercise(p);
      s = container.read(provider);
      expect((s.itemIndex, s.setIndex, s.setsDone), (2, 0, 2));
    });

    test('a full beginner workout saves and gives 30 Strength XP', () async {
      final result = await run(plan('beginner_full'));
      expect(result.outcome, AwardOutcome.awarded);
      expect(result.xp, 30);
      expect(result.setsDone, 8);
      final events = await DriftXpRepository(db).all();
      expect(events.single.attribute, Attribute.strength);
      final saved = await DriftWorkoutRepository(db)
          .watchBetween(DateTime(2026), DateTime(2027))
          .first;
      expect(saved.single.effort, 6);
      expect(saved.single.notes, 'felt good');
    });

    test('cardio plans train Endurance', () async {
      await run(plan('beginner_cardio'));
      final events = await DriftXpRepository(db).all();
      expect(events.single.attribute, Attribute.endurance);
    });

    test('tapping through too fast is saved without XP', () async {
      final p = plan('beginner_full');
      final provider = workoutControllerProvider(p.id);
      container.listen(provider, (_, _) {});
      final c = container.read(provider.notifier);
      c.start();
      for (var i = 0; i < p.totalSets; i++) {
        clock.advance(const Duration(seconds: 2));
        c.completeSet(p);
        c.skipRest();
      }
      await c.save(p);
      final result = container.read(provider).result!;
      expect(result.setsDone, 8);
      expect(result.outcome, AwardOutcome.notEligible);
      expect(result.xp, 0);
    });

    test('less than half the sets is saved without XP', () async {
      final result = await run(plan('beginner_full'), sets: 3);
      expect(result.outcome, AwardOutcome.notEligible);
      expect(result.xp, 0);
      expect(result.setsDone, 3);
    });

    test(
      'only one workout a day earns XP, the next day counts again',
      () async {
        expect((await run(plan('beginner_full'))).xp, 30);
        final second = await run(plan('beginner_cardio'));
        expect(second.outcome, AwardOutcome.dailyLimitReached);
        clock.advance(const Duration(days: 1));
        expect((await run(plan('beginner_cardio'))).xp, 30);
      },
    );
  });

  testWidgets('plans show when they were last done', (tester) async {
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 17));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftWorkoutRepository(db).save(
        templateId: 'beginner_full',
        startedAt: DateTime(2026, 12, 16, 18),
        endedAt: DateTime(2026, 12, 16, 18, 20),
        setsDone: 8,
        setsPlanned: 8,
      ),
    );
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Train'),
      ),
    );
    await settle(tester);
    expect(find.text('Last done 3 days ago'), findsOneWidget);
    expect(find.textContaining('Done today'), findsNothing);
  });

  testWidgets('past workouts list plans, sets, effort and notes', (
    tester,
  ) async {
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 17));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final repo = DriftWorkoutRepository(db);
      await repo.save(
        templateId: 'beginner_cardio',
        startedAt: DateTime(2026, 12, 15, 18),
        endedAt: DateTime(2026, 12, 15, 18, 15),
        setsDone: 8,
        setsPlanned: 8,
        effort: 6,
        notes: 'Felt easier than last week',
      );
      await repo.save(
        templateId: 'study_break',
        startedAt: DateTime(2026, 12, 18, 11),
        endedAt: DateTime(2026, 12, 18, 11, 5),
        setsDone: 2,
        setsPlanned: 5,
      );
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Train'),
      ),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('Past workouts'));
    await settle(tester);
    expect(find.text('Felt easier than last week'), findsOneWidget);
    expect(find.text('8 of 8 sets · Effort: 6 of 10'), findsOneWidget);
    expect(find.text('2 of 5 sets'), findsOneWidget);
    // Newest first.
    expect(
      tester.getTopLeft(find.text('Study break moves')).dy,
      lessThan(tester.getTopLeft(find.text('Beginner cardio')).dy),
    );
  });

  testWidgets('filters narrow the list of plans on Train', (tester) async {
    // The asset cache keeps a load from this test's fake clock zone, which
    // the next test could not finish waiting for.
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 17));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Train'),
      ),
    );
    await settle(tester);

    // Filters narrow the list of other plans.
    await tapText(tester, 'Cardio');
    await tester.scrollUntilVisible(
      find.text('Beginner cardio'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Gentle stretching'), findsNothing);
    await tapText(tester, '15 min or less');
    await tester.scrollUntilVisible(
      find.text('Study break moves'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  });

  testWidgets('Train suggests a plan and the whole workout runs on screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 17));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Train'),
      ),
    );
    await settle(tester);
    expect(find.text('Suggested for you'), findsOneWidget);
    expect(find.text('No workouts yet this week'), findsOneWidget);

    await tapText(tester, 'Beginner full body');
    await tapText(tester, 'Start workout');
    expect(find.text('Bodyweight squat'), findsOneWidget);
    expect(find.text('Set 1 of 2'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await tapText(tester, 'Set done');
      if (i < 7) await tapText(tester, 'Skip rest');
    }
    expect(find.text('How did it go?'), findsOneWidget);
    expect(find.text('8 of 8 sets done'), findsOneWidget);
    clock.advance(const Duration(minutes: 20));
    await tapText(tester, 'Save workout');
    expect(find.text('Workout saved'), findsOneWidget);
    expect(find.text('+30 XP'), findsOneWidget);
    await tapText(tester, 'Back to Train');
    await tester.scrollUntilVisible(find.text('1 workout this week'), -300);
    expect(find.text('1 workout this week'), findsOneWidget);
    expect(
      find.text('Today\'s workout is done. Rest helps your muscles adapt.'),
      findsOneWidget,
    );
  });
}
