import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/features/flashcards/data/flashcard_repository.dart';
import 'package:student_system/features/flashcards/domain/flashcard.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  group('Leitner', () {
    final now = DateTime(2026, 12, 19, 21, 30);

    test('each known review waits longer: 1, 2, 4, 8, then 16 days', () {
      var box = 0;
      final gaps = <int>[];
      for (var i = 0; i < 6; i++) {
        final (next, due) = Leitner.review(box: box, knewIt: true, now: now);
        gaps.add(due.difference(DateTime(2026, 12, 19)).inDays);
        box = next;
      }
      expect(gaps, [1, 2, 4, 8, 16, 16]);
      expect(box, Leitner.maxBox);
    });

    test('a card you did not know starts again tomorrow', () {
      final (box, due) = Leitner.review(box: 4, knewIt: false, now: now);
      expect(box, 0);
      expect(due, DateTime(2026, 12, 20));
    });
  });

  group('FlashcardRepository', () {
    late AppDatabase db;
    late FlashcardRepository repo;
    late int subjectId;
    final now = DateTime(2026, 12, 19, 9);

    setUp(() async {
      db = memoryDatabase();
      repo = FlashcardRepository(db);
      subjectId = (await DriftStudyRepository(db).addSubject('Biology', 0)).id;
    });
    tearDown(() => db.close());

    test('new cards are due at once and reviews move them on', () async {
      await repo.add(
        subjectId: subjectId,
        question: '  What do mitochondria do? ',
        answer: 'Release energy from food',
        now: now,
      );
      var card = (await repo.watchAll().first).single;
      expect(card.question, 'What do mitochondria do?');
      expect(card.isDue(now), isTrue);

      await repo.review(card, knewIt: true, now: now);
      card = (await repo.watchAll().first).single;
      expect(card.box, 1);
      expect(card.isDue(now), isFalse);
      expect(card.isDue(DateTime(2026, 12, 20)), isTrue);
      expect(card.dueAt, DateTime(2026, 12, 20));

      await repo.updateText(card.id, 'Mitochondria?', 'Energy');
      card = (await repo.watchAll().first).single;
      expect(card.question, 'Mitochondria?');
      expect(card.box, 1, reason: 'editing keeps the schedule');
    });

    test('deleting a subject deletes its flashcards', () async {
      await repo.add(
        subjectId: subjectId,
        question: 'Q',
        answer: 'A',
        now: now,
      );
      await DriftStudyRepository(db).deleteSubject(subjectId);
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  testWidgets('write a flashcard, then review it from the Study tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 18));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftStudyRepository(db).addSubject('Biology', 0),
    );
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    expect(find.textContaining('to review'), findsNothing);

    await tester.tap(find.byTooltip('Flashcards'));
    await settle(tester);
    expect(find.textContaining('No flashcards yet'), findsOneWidget);
    // The app's "now" ticks once a minute; a card added between ticks must
    // still be due at once.
    clock.advance(const Duration(seconds: 30));
    await tapText(tester, 'Add flashcard');
    await tester.enterText(
      find.widgetWithText(TextField, 'Question (front)'),
      'What do mitochondria do?',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Answer (back)'),
      'Release energy from food',
    );
    await tester.pump();
    await tapText(tester, 'Save');
    expect(find.text('What do mitochondria do?'), findsOneWidget);
    expect(find.text('1 flashcard to review'), findsOneWidget);

    // The Study tab offers the review too.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('1 flashcard to review'), findsOneWidget);
    await tapText(tester, 'Review now');
    expect(find.text('What do mitochondria do?'), findsOneWidget);
    expect(find.text('Release energy from food'), findsNothing);
    await tapText(tester, 'Show answer');
    expect(find.text('Release energy from food'), findsOneWidget);
    await tapText(tester, 'I knew it');
    expect(find.text('Review done. You knew 1 of 1.'), findsOneWidget);
    await tapText(tester, 'Done');
    expect(find.textContaining('to review'), findsNothing);
  });
}
