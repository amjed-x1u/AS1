import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/achievements/domain/achievement.dart';
import 'package:student_system/features/knowledge/domain/card_progress.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

import 'helpers.dart';

XpEvent ev(XpSource source, DateTime t, {int amount = 10}) => XpEvent(
  source: source,
  sourceId: '${source.name}$t',
  amount: amount,
  attribute: Attribute.focus,
  createdAt: t,
);

void main() {
  AchievementProgress of(List<AchievementProgress> all, Achievement a) =>
      all.firstWhere((p) => p.achievement == a);

  test('nothing is unlocked for a new user', () {
    final all = Achievements.evaluate(events: const [], cards: const {});
    expect(all, hasLength(Achievement.values.length));
    expect(all.any((a) => a.unlocked), isFalse);
  });

  test('counts come from the ledger and card progress', () {
    final day = DateTime(2026, 12, 19, 9);
    final events = [
      ev(XpSource.cardAction, day),
      ev(XpSource.focusSession, day),
      ev(XpSource.focusSession, day.add(const Duration(hours: 1))),
      ev(XpSource.workout, day),
    ];
    final all = Achievements.evaluate(
      events: events,
      cards: {
        'muscles': CardProgress(
          cardId: 'muscles',
          completedAt: day,
          reviewStep: 5,
        ),
      },
    );
    expect(of(all, Achievement.firstCard).unlocked, isTrue);
    expect(of(all, Achievement.fiveCards).current, 1);
    expect(of(all, Achievement.firstMastery).unlocked, isTrue);
    expect(of(all, Achievement.firstFocus).unlocked, isTrue);
    expect(of(all, Achievement.tenFocus).current, 2);
    expect(of(all, Achievement.firstWorkout).unlocked, isTrue);
  });

  test('all quests must be claimed on the same day', () {
    final d1 = DateTime(2026, 12, 18, 9);
    final d2 = DateTime(2026, 12, 19, 9);
    List<XpEvent> quests(DateTime d, int n) => [
      for (var i = 0; i < n; i++)
        ev(XpSource.dailyQuest, d.add(Duration(minutes: i))),
    ];
    var all = Achievements.evaluate(
      events: [...quests(d1, 2), ...quests(d2, 2)],
      cards: const {},
    );
    expect(of(all, Achievement.allQuestsInADay).unlocked, isFalse);
    all = Achievements.evaluate(events: quests(d2, 3), cards: const {});
    expect(of(all, Achievement.allQuestsInADay).unlocked, isTrue);
  });

  test('active days do not need to be in a row', () {
    final events = [
      for (var i = 0; i < 7; i++)
        ev(XpSource.focusSession, DateTime(2026, 12, 1 + i * 2, 9)),
    ];
    final all = Achievements.evaluate(events: events, cards: const {});
    expect(of(all, Achievement.sevenActiveDays).unlocked, isTrue);
  });

  testWidgets('unlocking shows a message and Progress lists it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    await tester.runAsync(
      () => ProgressionService(DriftXpRepository(db)).award(
        XpRules.cardAction(cardId: 'muscles', attribute: Attribute.strength),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('Achievement unlocked: First step'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.text('1 of 12 unlocked'), 300);
    await tester.scrollUntilVisible(find.text('First step'), 200);
    expect(find.text('Complete 5 Knowledge Cards.'), findsOneWidget);
  });
}
