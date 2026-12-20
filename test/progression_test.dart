import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

import 'helpers.dart';

void main() {
  group('XpRules', () {
    test('focus sessions: 1 XP a minute, at least 10 minutes, at most 50', () {
      expect(XpRules.focusSession(sessionId: 'a', minutes: 9), isNull);
      expect(XpRules.focusSession(sessionId: 'a', minutes: 10)!.amount, 10);
      expect(XpRules.focusSession(sessionId: 'a', minutes: 25)!.amount, 25);
      expect(XpRules.focusSession(sessionId: 'a', minutes: 90)!.amount, 50);
      expect(
        XpRules.focusSession(sessionId: 'a', minutes: 25)!.attribute,
        Attribute.focus,
      );
    });

    test('workouts pay more at higher levels', () {
      int xp(FitnessLevel l) =>
          XpRules.workout(workoutId: 'w', level: l).amount;
      expect(xp(FitnessLevel.beginner), 30);
      expect(xp(FitnessLevel.intermediate), 45);
      expect(xp(FitnessLevel.advanced), 60);
      expect(
        XpRules.workout(
          workoutId: 'w',
          level: FitnessLevel.beginner,
          cardio: true,
        ).attribute,
        Attribute.endurance,
      );
    });

    test('a reflection must be at least 10 characters', () {
      expect(XpRules.reflection(forId: 'c', text: '  ok   '), isNull);
      expect(XpRules.reflection(forId: 'c', text: 'I felt calm')!.amount, 10);
    });

    test('each review step and each quest day is a separate activity', () {
      expect(
        XpRules.cardReview(cardId: 'muscles', step: 1).sourceId,
        isNot(XpRules.cardReview(cardId: 'muscles', step: 2).sourceId),
      );
      final q = XpRules.dailyQuest(
        questId: 'read',
        day: DateTime(2026, 12, 19, 23, 59),
        attribute: Attribute.intelligence,
      );
      expect(q.sourceId, 'read@2026-12-19');
    });
  });

  group('LevelProgress', () {
    test('level thresholds follow 100 x level squared', () {
      expect(LevelProgress.fromTotal(0).level, 1);
      expect(LevelProgress.fromTotal(399).level, 1);
      expect(LevelProgress.fromTotal(400).level, 2);
      expect(LevelProgress.fromTotal(899).level, 2);
      expect(LevelProgress.fromTotal(2500).level, 5);
    });

    test('progress inside a level', () {
      final p = LevelProgress.fromTotal(650);
      expect(p.level, 2);
      expect(p.xpIntoLevel, 250);
      expect(p.xpNeeded, 500);
      expect(p.fraction, 0.5);
    });
  });

  group('ProgressionSummary', () {
    XpEvent event(int xp, Attribute a, DateTime at, [String id = 'x']) =>
        XpEvent(
          source: XpSource.cardAction,
          sourceId: id,
          amount: xp,
          attribute: a,
          createdAt: at,
        );

    test('adds XP per attribute and counts active days for Consistency', () {
      final s = ProgressionSummary.fromEvents([
        event(40, Attribute.strength, DateTime(2026, 12, 18, 9)),
        event(10, Attribute.discipline, DateTime(2026, 12, 18, 20)),
        event(25, Attribute.focus, DateTime(2026, 12, 20, 8)),
      ]);
      expect(s.level.totalXp, 75);
      expect(s.attributes[Attribute.strength], 40);
      expect(s.attributes[Attribute.focus], 25);
      expect(s.activeDays, 2);
      expect(s.attributes[Attribute.consistency], 20);
    });

    test('an empty ledger is level 1 with zero everywhere', () {
      final s = ProgressionSummary.empty;
      expect(s.level.level, 1);
      expect(s.attributes.values.every((v) => v == 0), isTrue);
    });
  });

  group('ProgressionService', () {
    late AppDatabase db;
    late DateTime now;
    late ProgressionService service;

    setUp(() {
      db = memoryDatabase();
      now = DateTime(2026, 12, 19, 10);
      service = ProgressionService(DriftXpRepository(db), clock: () => now);
    });
    tearDown(() => db.close());

    test('awards XP once per activity', () async {
      final claim = XpRules.cardAction(
        cardId: 'muscles',
        attribute: Attribute.strength,
      );
      expect(await service.award(claim), AwardOutcome.awarded);
      expect(await service.award(claim), AwardOutcome.alreadyRewarded);
      expect(await DriftXpRepository(db).all(), hasLength(1));
    });

    test('activities that do not count are refused', () async {
      expect(
        await service.award(XpRules.focusSession(sessionId: 's', minutes: 5)),
        AwardOutcome.notEligible,
      );
    });

    test('daily limits stop XP farming, and reset the next day', () async {
      for (var i = 0; i < 4; i++) {
        expect(
          await service.award(
            XpRules.focusSession(sessionId: 's$i', minutes: 25),
          ),
          AwardOutcome.awarded,
        );
      }
      expect(
        await service.award(XpRules.focusSession(sessionId: 's4', minutes: 25)),
        AwardOutcome.dailyLimitReached,
      );

      now = DateTime(2026, 12, 20, 9);
      expect(
        await service.award(XpRules.focusSession(sessionId: 's4', minutes: 25)),
        AwardOutcome.awarded,
      );
    });

    test('only one workout counts per day', () async {
      XpClaim w(String id) =>
          XpRules.workout(workoutId: id, level: FitnessLevel.beginner);
      expect(await service.award(w('a')), AwardOutcome.awarded);
      expect(await service.award(w('b')), AwardOutcome.dailyLimitReached);
    });

    test('the database itself refuses a duplicate reward', () async {
      await service.award(
        XpRules.cardAction(cardId: 'sleep', attribute: Attribute.discipline),
      );
      expect(
        () => db
            .into(db.xpEvents)
            .insert(
              XpEventsCompanion.insert(
                source: XpSource.cardAction,
                sourceId: 'sleep',
                amount: 40,
                attribute: Attribute.discipline,
                createdAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('a version 1 database is upgraded without losing the profile', () async {
    // Build a database the way milestone 2 left it, then open it with the
    // current code, which must add the XP table and keep the profile.
    final raw = NativeDatabase.memory(
      setup: (sql) {
        sql.execute(
          'CREATE TABLE profiles (id INTEGER NOT NULL PRIMARY KEY '
          'AUTOINCREMENT, display_name TEXT NULL, age_range TEXT NOT NULL, '
          'goals TEXT NOT NULL, fitness_level TEXT NOT NULL, equipment TEXT '
          'NOT NULL, exercise_restricted INTEGER NOT NULL DEFAULT 0 CHECK '
          '(exercise_restricted IN (0, 1)), created_at INTEGER NOT NULL)',
        );
        sql.execute(
          'CREATE TABLE app_settings (key TEXT NOT NULL, value TEXT '
          'NOT NULL, PRIMARY KEY (key))',
        );
        sql.execute(
          "INSERT INTO profiles (display_name, age_range, goals, "
          "fitness_level, equipment, created_at) VALUES ('Lina', "
          "'age16to17', 'study', 'beginner', 'none', 1766102400)",
        );
        sql.execute('PRAGMA user_version = 1');
      },
    );
    final db = AppDatabase(
      DatabaseConnection(raw, closeStreamsSynchronously: true),
    );
    addTearDown(db.close);

    final profiles = await db.select(db.profiles).get();
    expect(profiles.single.displayName, 'Lina');
    expect(await DriftXpRepository(db).all(), isEmpty);
    // The newest table (exams, version 9) is created too.
    expect(await db.select(db.exams).get(), isEmpty);
  });
}
