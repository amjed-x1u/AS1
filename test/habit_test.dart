import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/habits/application/habit_providers.dart';
import 'package:student_system/features/habits/data/habit_repository.dart';
import 'package:student_system/features/habits/domain/habit.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

import 'helpers.dart';

void main() {
  test('status counts today and the last 7 days only', () {
    final h = Habit(id: 1, name: 'Read', createdAt: DateTime(2026, 12, 1));
    final week = {for (var d = 13; d <= 19; d++) '2026-12-$d'};
    final s = HabitStatus.build(
      habits: [h],
      doneDays: {
        1: {'2026-12-01', '2026-12-15', '2026-12-19'},
      },
      todayKey: '2026-12-19',
      weekKeys: week,
    ).single;
    expect(s.doneToday, isTrue);
    expect(s.daysThisWeek, 2);
  });

  test('XP once per habit per day, 3 habits a day at most', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final clock = FakeClock(DateTime(2026, 12, 19, 8));
    final repo = DriftHabitRepository(db);
    final xp = DriftXpRepository(db);
    final ticker = HabitTicker(
      repo,
      ProgressionService(xp, clock: clock.call),
      clock.call,
    );
    final ids = [
      for (final n in ['A', 'B', 'C', 'D']) await repo.addHabit(n, clock()),
    ];

    expect(await ticker.setDone(ids[0], done: true), AwardOutcome.awarded);
    // Unticking keeps the XP; ticking again pays nothing more.
    expect(await ticker.setDone(ids[0], done: false), isNull);
    expect(
      await ticker.setDone(ids[0], done: true),
      AwardOutcome.alreadyRewarded,
    );
    expect(await ticker.setDone(ids[1], done: true), AwardOutcome.awarded);
    expect(await ticker.setDone(ids[2], done: true), AwardOutcome.awarded);
    expect(
      await ticker.setDone(ids[3], done: true),
      AwardOutcome.dailyLimitReached,
    );
    // The tick is still saved when the XP limit is reached.
    var done = await repo.watchDoneDays(fromDay: '2026-12-19').first;
    expect(done.keys, containsAll(ids));

    clock.advance(const Duration(days: 1));
    expect(await ticker.setDone(ids[0], done: true), AwardOutcome.awarded);
    final events = await xp.watchAll().first;
    expect(events.where((e) => e.source == XpSource.habit), hasLength(4));

    await repo.deleteHabit(ids[0]);
    done = await repo.watchDoneDays(fromDay: '2026-12-01').first;
    expect(done.containsKey(ids[0]), isFalse);
    expect((await repo.watchHabits().first).map((h) => h.name), [
      'B',
      'C',
      'D',
    ]);
    // XP earned from the deleted habit stays.
    expect(
      (await xp.watchAll().first).where((e) => e.source == XpSource.habit),
      hasLength(4),
    );
  });

  testWidgets('add a habit, tick it, rename it and delete it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);

    await tester.scrollUntilVisible(find.text('My habits'), 200);
    expect(find.textContaining('Pick one small thing'), findsOneWidget);
    await tapText(tester, 'Add habit');
    await tester.enterText(find.byType(TextField), 'Read 10 pages');
    await tester.pump();
    await tapText(tester, 'Save');
    expect(find.text('Read 10 pages'), findsOneWidget);
    expect(find.text('0 of 7 days this week'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await settle(tester);
    expect(find.text('Done. +5 XP'), findsOneWidget);
    expect(find.text('1 of 7 days this week'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

    // For screen readers, Edit is its own button, separate from the tick
    // box: activating it opens the editor and leaves the tick alone.
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byTooltip('Edit habit')),
      isSemantics(
        tooltip: 'Edit habit',
        isButton: true,
        hasCheckedState: false,
      ),
    );
    tester.semantics.tap(
      find.semantics.byPredicate((node) => node.tooltip == 'Edit habit'),
    );
    await settle(tester);
    expect(find.text('Edit habit'), findsWidgets);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    semantics.dispose();
    await tester.enterText(find.byType(TextField), 'Read 20 pages');
    await tester.pump();
    await tapText(tester, 'Save');
    expect(find.text('Read 20 pages'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit habit'));
    await settle(tester);
    await tapText(tester, 'Delete habit');
    expect(find.text('Delete "Read 20 pages"?'), findsOneWidget);
    await tapText(tester, 'Delete');
    expect(find.text('Read 20 pages'), findsNothing);
    expect(find.textContaining('Pick one small thing'), findsOneWidget);
  });
}
