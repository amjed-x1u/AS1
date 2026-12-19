import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/core/time/clock.dart';
import 'package:student_system/features/knowledge/application/knowledge_providers.dart';
import 'package:student_system/features/onboarding/application/profile_controller.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/quests/application/quest_providers.dart';
import 'package:student_system/features/quests/domain/quest.dart';

import 'helpers.dart';

XpEvent event(XpSource source, int amount, {String id = 'x'}) => XpEvent(
  source: source,
  sourceId: id,
  amount: amount,
  attribute: Attribute.focus,
  createdAt: DateTime(2026, 12, 19, 10),
);

void main() {
  group('QuestPlanner', () {
    List<QuestKind> kinds(Set<Goal> goals, {bool hasNewCards = true}) =>
        QuestPlanner.forToday(
          profile: UserProfile(
            ageRange: AgeRange.age18to24,
            goals: goals,
            createdAt: DateTime(2026, 12, 19),
          ),
          hasNewCards: hasNewCards,
        ).map((q) => q.kind).toList();

    test('learn, focus and move for users with a fitness goal', () {
      expect(kinds({Goal.study, Goal.fitness}), [
        QuestKind.learnCard,
        QuestKind.focus25,
        QuestKind.workout,
      ]);
    });

    test('no workout quest without a fitness goal', () {
      expect(kinds({Goal.study}).last, QuestKind.selfTest);
    });

    test('a review quest once every card is done', () {
      expect(
        kinds({Goal.study}, hasNewCards: false).first,
        QuestKind.reviewCard,
      );
    });
  });

  group('Quest.isDoneBy', () {
    test('focus needs one session of at least 25 minutes', () {
      const q = Quest(QuestKind.focus25);
      expect(q.isDoneBy([event(XpSource.focusSession, 20)]), isFalse);
      expect(q.isDoneBy([event(XpSource.focusSession, 25)]), isTrue);
    });

    test('each quest looks for its own activity', () {
      final events = [event(XpSource.workout, 30)];
      expect(const Quest(QuestKind.workout).isDoneBy(events), isTrue);
      expect(const Quest(QuestKind.learnCard).isDoneBy(events), isFalse);
      expect(
        const Quest(QuestKind.learnCard)
            .isDoneBy([event(XpSource.cardAction, 40)]),
        isTrue,
      );
    });
  });

  group('claiming', () {
    late AppDatabase db;
    late FakeClock clock;
    late ProviderContainer container;

    setUp(() async {
      db = memoryDatabase();
      clock = FakeClock(DateTime(2026, 12, 19, 10));
      await DriftProfileRepository(db).save(sampleProfile);
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock.call),
        ],
      );
      container.listen(todayQuestsProvider, (_, _) {});
      await container.read(profileControllerProvider.future);
      await container.read(knowledgeCardsProvider.future);
      await container.read(cardProgressProvider.future);
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> pump() => Future<void>.delayed(Duration.zero);
    QuestStatus focus() => container
        .read(todayQuestsProvider)
        .firstWhere((s) => s.quest.kind == QuestKind.focus25);
    Future<AwardOutcome> claim() =>
        container.read(questClaimerProvider)(const Quest(QuestKind.focus25));

    test('a quest pays its bonus once, and only when done', () async {
      expect(container.read(todayQuestsProvider), hasLength(3));
      expect(await claim(), AwardOutcome.notEligible);

      await container
          .read(progressionServiceProvider)
          .award(XpRules.focusSession(sessionId: 'study-1', minutes: 25));
      await pump();
      expect(focus().done, isTrue);
      expect(focus().claimed, isFalse);

      expect(await claim(), AwardOutcome.awarded);
      await pump();
      expect(focus().claimed, isTrue);
      expect(await claim(), AwardOutcome.alreadyRewarded);

      final events = await DriftXpRepository(db).all();
      expect(events.map((e) => e.amount), [25, 20]);
      expect(events.last.attribute, Attribute.focus);
    });

    test('quests start fresh the next day', () async {
      await container
          .read(progressionServiceProvider)
          .award(XpRules.focusSession(sessionId: 'study-1', minutes: 30));
      await pump();
      expect(await claim(), AwardOutcome.awarded);

      clock.advance(const Duration(days: 1));
      container.invalidate(nowProvider);
      await pump();
      expect(focus().done, isFalse);
      expect(focus().claimed, isFalse);
    });
  });

  testWidgets('Today shows quests and a finished one can be claimed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 10));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);

    await tester.scrollUntilVisible(find.text('Finish a workout'), 200);
    expect(find.text('Complete a Knowledge Card'), findsOneWidget);
    expect(find.text('Focus for 25 minutes'), findsOneWidget);
    expect(find.text('Claim +20 XP'), findsNothing);

    await tester.runAsync(
      () => ProgressionService(
        DriftXpRepository(db),
        clock: clock.call,
      ).award(XpRules.workout(workoutId: 'w1', level: FitnessLevel.beginner)),
    );
    await settle(tester);
    await tapText(tester, 'Claim +20 XP');
    expect(find.text('+20 XP claimed'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('XP today'), -200);
    expect(find.text('50'), findsOneWidget); // 30 workout + 20 bonus
  });
}
