import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/checkin/application/check_in_providers.dart';
import 'package:student_system/features/checkin/data/check_in_repository.dart';
import 'package:student_system/features/checkin/domain/check_in.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

import 'helpers.dart';

CheckIn ci(String day, int mood) => CheckIn(
  day: day,
  mood: mood,
  energy: 3,
  sleep: 4,
  updatedAt: DateTime(2026, 12, 19),
);

void main() {
  group('CheckInSummary', () {
    test('empty list gives zeros and no note', () {
      final s = CheckInSummary.of(const []);
      expect(s.count, 0);
      expect(s.showSupportNote, isFalse);
    });

    test('averages and low days', () {
      final s = CheckInSummary.of([ci('a', 1), ci('b', 2), ci('c', 5)]);
      expect(s.averageMood, closeTo(8 / 3, 0.001));
      expect(s.averageSleep, 4);
      expect(s.lowMoodDays, 2);
      expect(s.showSupportNote, isFalse);
      final low = CheckInSummary.of([ci('a', 1), ci('b', 2), ci('c', 2)]);
      expect(low.showSupportNote, isTrue);
    });
  });

  group('CheckInSaver', () {
    test(
      'pays once a day, updates the same row, pays again next day',
      () async {
        final db = memoryDatabase();
        addTearDown(db.close);
        final clock = FakeClock(DateTime(2026, 12, 19, 8));
        final repo = DriftCheckInRepository(db);
        final xp = DriftXpRepository(db);
        final saver = CheckInSaver(
          repo,
          ProgressionService(xp, clock: clock.call),
          clock.call,
        );

        expect(
          await saver.save(mood: 3, energy: 2, sleep: 4, note: '  '),
          AwardOutcome.awarded,
        );
        clock.advance(const Duration(hours: 10));
        expect(
          await saver.save(mood: 4, energy: 4, sleep: 4, note: 'better now'),
          AwardOutcome.alreadyRewarded,
        );
        var rows = await repo.watchRecent().first;
        expect(rows, hasLength(1));
        expect(rows.single.mood, 4);
        expect(rows.single.note, 'better now');

        clock.advance(const Duration(days: 1));
        expect(
          await saver.save(mood: 2, energy: 2, sleep: 2),
          AwardOutcome.awarded,
        );
        rows = await repo.watchRecent().first;
        expect(rows.map((r) => r.day), ['2026-12-20', '2026-12-19']);
        final events = await xp.watchAll().first;
        expect(events.where((e) => e.source == XpSource.checkIn), hasLength(2));
        expect(events.first.amount, XpRules.checkInXp);
        expect(events.first.attribute, Attribute.discipline);
      },
    );

    test('refuses scores outside 1 to 5', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final saver = CheckInSaver(
        DriftCheckInRepository(db),
        ProgressionService(DriftXpRepository(db)),
        DateTime.now,
      );
      expect(
        () => saver.save(mood: 0, energy: 3, sleep: 3),
        throwsArgumentError,
      );
    });
  });

  testWidgets('check in from Today, then see it on Progress', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    expect(find.text('Daily check-in'), findsOneWidget);
    await tapText(tester, 'Check in');
    expect(appBarTitle('Daily check-in'), findsOneWidget);

    // Saving needs all three answers.
    final save = find.widgetWithText(FilledButton, 'Save check-in');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    Future<void> pick(String section, String option) async {
      final chip = find.descendant(
        of: find
            .ancestor(of: find.text(section), matching: find.byType(Column))
            .first,
        matching: find.widgetWithText(ChoiceChip, option),
      );
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pump();
    }

    await pick('Mood', 'Good');
    await pick('Energy', 'Okay');
    await pick('Sleep last night', 'Very good');
    await tester.enterText(find.byType(TextField), 'Calm morning');
    await tester.pump();
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    await tapText(tester, 'Save check-in');

    expect(find.text('Saved. +5 XP'), findsOneWidget);
    expect(find.textContaining('You checked in today.'), findsOneWidget);
    expect(find.textContaining('Mood: Good'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Progress'),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.text('1 of 7 days'), 300);
    expect(find.text('Check-ins this week'), findsOneWidget);
    expect(
      find.text('Average out of 5: mood 4.0, energy 3.0, sleep 5.0'),
      findsOneWidget,
    );
  });
}
