import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/core/time/clock.dart';
import 'package:student_system/features/knowledge/application/card_flow_controller.dart';
import 'package:student_system/features/knowledge/application/knowledge_providers.dart';
import 'package:student_system/features/knowledge/application/review_controller.dart';
import 'package:student_system/features/knowledge/data/knowledge_repository.dart';
import 'package:student_system/features/knowledge/domain/card_progress.dart';
import 'package:student_system/features/knowledge/domain/knowledge_card.dart';
import 'package:student_system/features/knowledge/presentation/knowledge_widgets.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';

import 'helpers.dart';

List<KnowledgeCard> loadCardsFromDisk() {
  final json = jsonDecode(
    File('assets/content/knowledge_cards.json').readAsStringSync(),
  );
  return [for (final c in json['cards'] as List) KnowledgeCard.fromJson(c)];
}

void main() {
  final cards = loadCardsFromDisk();
  KnowledgeCard card(String id) => cards.firstWhere((c) => c.id == id);

  group('content', () {
    test('every card is complete in English and Arabic', () {
      expect(cards, hasLength(21));
      expect(cards.map((c) => c.id).toSet(), hasLength(21));
      for (final c in cards) {
        for (final text in [c.title, c.summary, c.body, c.reflection]) {
          expect(text.values.keys, containsAll(['en', 'ar']), reason: c.id);
        }
        expect(c.questions, hasLength(3), reason: c.id);
        for (final q in c.questions) {
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          for (final o in q.options) {
            expect(o.values.keys, containsAll(['en', 'ar']));
          }
        }
        expect(c.sources, isNotEmpty, reason: c.id);
        expect(['learning', 'body', 'health', 'mind'], contains(c.topic));
        // Every icon name has a real icon, not the fallback.
        expect(c.iconData, isNot(Icons.lightbulb_outline), reason: c.id);
        // Consistency comes from active days only, so cards never train it.
        expect(c.attribute, isNot(Attribute.consistency), reason: c.id);
      }
    });

    test('workout actions carry a safety note and a gentler version', () {
      for (final c in cards.where((c) => c.action.kind == ActionKind.workout)) {
        expect(c.action.safety, isNotNull, reason: c.id);
        expect(c.action.gentle, isNotNull, reason: c.id);
      }
    });

    test('missing Arabic text falls back to English', () {
      const t = LocalizedText({'en': 'Hello'});
      expect(t.of('ar'), 'Hello');
    });
  });

  group('search', () {
    List<String> search(String q) => [
      for (final c in cards)
        if (c.matches(q)) c.id,
    ];

    test('finds cards by English or Arabic words', () {
      expect(search(''), hasLength(cards.length));
      expect(search('MUSCLES'), contains('muscles'));
      expect(search('sleep memory'), contains('sleep'));
      expect(search('النوم'), containsAll(['sleep', 'sleep_schedule']));
      expect(search('zzqxw'), isEmpty);
    });

    test('ignores Arabic short vowels and letter variants', () {
      expect(normalizeForSearch('أقوى'), normalizeForSearch('اقوي'));
      expect(normalizeForSearch('التشتّت'), 'التشتت');
      expect(normalizeForSearch('  a   B '), 'a b');
      expect(search('اقوي'), contains('muscles'));
    });
  });

  group('ReviewSchedule', () {
    final now = DateTime(2026, 12, 19, 21, 30);

    test('first review is the start of tomorrow', () {
      expect(ReviewSchedule.firstReview(now), DateTime(2026, 12, 20));
    });

    test('passing moves to longer gaps until mastered', () {
      var step = 0;
      final gaps = <int>[];
      DateTime? next;
      for (var i = 0; i < 5; i++) {
        (step, next) = ReviewSchedule.afterReview(
          step: step,
          passed: true,
          now: now,
        );
        if (next != null) {
          gaps.add(next.difference(DateTime(2026, 12, 19)).inDays);
        }
      }
      expect(gaps, [3, 7, 14, 30]);
      expect(step, 5);
      expect(next, isNull); // mastered
    });

    test('failing goes back one step, never below zero', () {
      expect(ReviewSchedule.afterReview(step: 2, passed: false, now: now), (
        1,
        DateTime(2026, 12, 22),
      ));
      expect(ReviewSchedule.afterReview(step: 0, passed: false, now: now), (
        0,
        DateTime(2026, 12, 20),
      ));
    });
  });

  group('card flow and reviews', () {
    late AppDatabase db;
    late FakeClock clock;
    late ProviderContainer container;

    setUp(() {
      db = memoryDatabase();
      clock = FakeClock(DateTime(2026, 12, 19, 9));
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

    Future<int> totalXp() async => (await DriftXpRepository(
      db,
    ).all()).fold<int>(0, (s, e) => s + e.amount);

    Future<CardProgress?> progressOf(String id) async =>
        (await DriftCardProgressRepository(db).watchAll().first)[id];

    Future<void> completeCard(KnowledgeCard c, String reflection) async {
      final provider = cardFlowControllerProvider(c.id);
      container.listen(provider, (_, _) {});
      final flow = container.read(provider.notifier);
      flow.startCheck();
      for (var i = 0; i < c.questions.length; i++) {
        flow.answer(i, 0);
      }
      flow.startAction(c);
      await flow.completeAction(c);
      await flow.finish(c, reflection);
    }

    test('steps go in order and the check must be answered first', () async {
      final c = card('retrieval');
      final provider = cardFlowControllerProvider(c.id);
      container.listen(provider, (_, _) {});
      final flow = container.read(provider.notifier);

      flow.startAction(c); // too early: still reading
      expect(container.read(provider).step, CardStep.read);
      flow.startCheck();
      flow.answer(0, 1);
      flow.answer(0, 2); // the first answer stays
      expect(container.read(provider).answers, {0: 1});
      flow.startAction(c); // not all answered
      expect(container.read(provider).step, CardStep.check);
      flow.answer(1, 0);
      flow.answer(2, 0);
      flow.startAction(c);
      expect(container.read(provider).step, CardStep.act);
      expect(await totalXp(), 0); // reading and checking earn nothing
    });

    test('action gives 40 XP, reflection 10, and schedules a review', () async {
      await completeCard(card('muscles'), 'I did ten squats slowly today.');
      final state = container.read(cardFlowControllerProvider('muscles'));
      expect(state.step, CardStep.done);
      expect(state.actionXp, 40);
      expect(state.reflectionXp, 10);
      expect(await totalXp(), 50);

      final p = (await progressOf('muscles'))!;
      expect(p.reviewStep, 0);
      expect(p.nextReviewAt, DateTime(2026, 12, 20));
      expect(p.reflection, 'I did ten squats slowly today.');
    });

    test('a too-short reflection earns no reflection XP', () async {
      await completeCard(card('sleep'), 'ok');
      expect(await totalXp(), 40);
      expect((await progressOf('sleep'))!.reflection, 'ok');
    });

    test('the same card never pays twice', () async {
      await completeCard(card('muscles'), 'Squats, slow and controlled.');
      container.invalidate(cardFlowControllerProvider('muscles'));
      await completeCard(card('muscles'), 'Squats again, a second time.');
      expect(await totalXp(), 50);
    });

    test(
      'reviews: due tomorrow, pass gives 5 XP, fail comes back sooner',
      () async {
        final c = card('spacing');
        await completeCard(c, 'I planned three short sessions.');
        container.listen(cardProgressProvider, (_, _) {});
        container.listen(knowledgeCardsProvider, (_, _) {});
        await container.read(knowledgeCardsProvider.future);
        await container.read(cardProgressProvider.future);
        expect(container.read(dueReviewsProvider), isEmpty);

        clock.advance(const Duration(days: 1));
        container.invalidate(nowProvider);
        expect(container.read(dueReviewsProvider).map((c) => c.id), [
          'spacing',
        ]);

        // Pass: all correct.
        final review = reviewControllerProvider(c.id);
        container.listen(review, (_, _) {});
        var p = (await progressOf(c.id))!;
        for (var i = 0; i < c.questions.length; i++) {
          container.read(review.notifier).answer(i, c.questions[i].answer);
        }
        await container.read(review.notifier).submit(c, p);
        var result = container.read(review).result!;
        expect(result.passed, isTrue);
        expect(result.xp, 5);
        expect(result.newStep, 1);
        expect(result.nextReviewAt, DateTime(2026, 12, 23));

        // Fail at the next review.
        clock.now = DateTime(2026, 12, 23, 18);
        container.invalidate(review);
        p = (await progressOf(c.id))!;
        container
            .read(review.notifier)
            .answer(0, c.questions[0].answer == 0 ? 1 : 0);
        container.read(review.notifier).answer(1, c.questions[1].answer);
        container.read(review.notifier).answer(2, c.questions[2].answer);
        await container.read(review.notifier).submit(c, p);
        result = container.read(review).result!;
        expect(result.passed, isFalse);
        expect(result.xp, 0);
        expect(result.newStep, 0);
        expect(result.nextReviewAt, DateTime(2026, 12, 24));
        expect(await totalXp(), 40 + 10 + 5);
      },
    );
  });

  group('screens', () {
    testWidgets(
      'a card goes from reading to done, then shows on Today as a review',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.5;
        addTearDown(tester.view.reset);
        final clock = FakeClock(DateTime(2026, 12, 19, 9));
        final db = await pumpApp(tester, withProfile: true, clock: clock.call);
        addTearDown(db.close);

        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Learn'),
          ),
        );
        await settle(tester);
        expect(find.text('New'), findsWidgets);

        // The topic filter narrows the library.
        await tapText(tester, 'Mind');
        expect(find.text('If-then plans'), findsOneWidget);
        expect(find.text('How muscles get stronger'), findsNothing);
        await tapText(tester, 'All');

        // Search narrows it too, and says so when nothing matches.
        await tester.enterText(find.byType(TextField), 'breathing');
        await settle(tester);
        expect(find.text('Slow breathing'), findsOneWidget);
        expect(find.text('How muscles get stronger'), findsNothing);
        await tester.enterText(find.byType(TextField), 'zzqxw');
        await settle(tester);
        expect(find.text('No cards match your search.'), findsOneWidget);
        await tester.tap(find.byTooltip('Clear search'));
        await settle(tester);

        await tapText(tester, 'How muscles get stronger');
        expect(find.text('Well established'), findsOneWidget);
        await tapText(tester, 'I read it, check my understanding');
        final c = card('muscles');
        for (var i = 0; i < c.questions.length; i++) {
          await tapText(
            tester,
            c.questions[i].options[c.questions[i].answer].of('en'),
          );
          expect(find.text('Correct.'), findsWidgets);
        }
        expect(find.text('Not quite.'), findsNothing);
        await tapText(tester, 'Continue to the action');
        expect(find.text('Put it into action'), findsOneWidget);
        await tapText(tester, 'I did it');
        expect(find.text('Action: +40 XP'), findsOneWidget);
        await tester.enterText(
          find.byType(TextField),
          'Ten slow squats felt good.',
        );
        await tapText(tester, 'Finish card');
        expect(find.text('Card complete'), findsOneWidget);
        expect(find.text('+50 XP'), findsOneWidget);
        await tapText(tester, 'Back to Learn');
        expect(find.text('Done'), findsOneWidget);

        // Tomorrow, the card's first review shows on Today.
        clock.advance(const Duration(days: 1));
        await tester.pump(const Duration(minutes: 1)); // the minute tick
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Today'),
          ),
        );
        await settle(tester);
        expect(find.text('1 card to review'), findsOneWidget);
        await tapText(tester, 'Review');
        expect(
          find.text('Answer from memory. You will see the results at the end.'),
          findsOneWidget,
        );
        for (var i = 0; i < c.questions.length; i++) {
          await tapText(
            tester,
            c.questions[i].options[c.questions[i].answer].of('en'),
          );
        }
        expect(find.text('Correct.'), findsNothing); // no marks before the end
        await tapText(tester, 'Check answers');
        await tester.scrollUntilVisible(
          find.textContaining('All correct.'),
          -200,
        );
        expect(find.textContaining('Review: +5 XP'), findsOneWidget);
      },
    );
  });
}
