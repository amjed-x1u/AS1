import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/core/time/clock.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/settings/data/settings_repository.dart';
import 'package:student_system/features/study/application/active_focus.dart';
import 'package:student_system/features/study/application/focus_controller.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  group('FocusController', () {
    late AppDatabase db;
    late FakeClock clock;
    late ProviderContainer container;
    late int subjectId;

    setUp(() async {
      db = memoryDatabase();
      clock = FakeClock(DateTime(2026, 12, 19, 9));
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock.call),
        ],
      );
      subjectId = (await DriftStudyRepository(db).addSubject('Biology', 0)).id;
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    FocusController controller() =>
        container.read(focusControllerProvider(subjectId).notifier);
    FocusState state() => container.read(focusControllerProvider(subjectId));

    /// Runs a whole session of [minutes] and saves it.
    Future<FocusResult> runSession(int minutes, {String notes = ''}) async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      clock.advance(Duration(minutes: minutes));
      controller().finish();
      await controller().saveCheckout(recallNotes: notes);
      final result = state().result!;
      controller().cancel(); // back to setup for the next session
      return result;
    }

    test('pauses do not count as focus time', () {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      clock.advance(const Duration(minutes: 10));
      controller().pause();
      clock.advance(const Duration(minutes: 30));
      expect(state().focusedMinutes, 10);
      controller().resume();
      clock.advance(const Duration(minutes: 5));
      controller().finish();
      expect(state().phase, FocusPhase.checkout);
      expect(state().focusedMinutes, 15);
    });

    test('focus time never goes past the planned length', () {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().setLength(25);
      controller().start();
      clock.advance(const Duration(minutes: 40));
      controller().finish();
      expect(state().focusedMinutes, 25);
    });

    /// Closes the app and opens it again on the same database.
    Future<void> restart() async {
      await pumpEventQueue(); // let the last change be saved
      container.dispose();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock.call),
        ],
      );
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      await container.read(activeFocusProvider.future);
      await pumpEventQueue();
    }

    test('a running session continues after the app was closed', () async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().setLength(50);
      controller().start();
      clock.advance(const Duration(minutes: 12));
      await restart();
      expect(state().phase, FocusPhase.running);
      expect(state().plannedMinutes, 50);
      expect(state().focusedMinutes, 12);
    });

    test('a paused session stays paused after the app was closed', () async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      clock.advance(const Duration(minutes: 10));
      controller().pause();
      clock.advance(const Duration(minutes: 30));
      await restart();
      expect(state().phase, FocusPhase.paused);
      expect(state().focusedMinutes, 10);
    });

    test('a session that ended while closed can be saved only once', () async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      clock.advance(const Duration(minutes: 40));
      await restart();
      expect(state().phase, FocusPhase.checkout);
      expect(state().focusedMinutes, 25);
      await controller().saveCheckout();
      expect(state().result!.focusXp, 25);

      await restart();
      expect(state().phase, FocusPhase.setup);
      expect(await db.select(db.studySessions).get(), hasLength(1));
    });

    test('check-out notes and rating survive a closed app', () async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      clock.advance(const Duration(minutes: 25));
      controller().finish();
      controller().saveDraft(notes: 'Cells and their parts', rating: 4);
      await restart();
      expect(state().phase, FocusPhase.checkout);
      expect(controller().draftNotes, 'Cells and their parts');
      expect(controller().draftRating, 4);

      // Once saved, the draft goes with the session.
      await controller().saveCheckout(
        recallNotes: controller().draftNotes,
        selfRating: controller().draftRating,
      );
      await restart();
      expect(state().phase, FocusPhase.setup);
      expect(controller().draftNotes, isEmpty);
    });

    test('a draft is kept only at the check-out', () {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      controller().saveDraft(notes: 'too early', rating: 2);
      expect(controller().draftNotes, isEmpty);
      expect(
        ActiveFocus.decode(
          '{"subjectId":1,"plannedMinutes":25,"startedAt":0,'
          '"focusedBefore":0,"runningSince":null,"atCheckout":true,'
          '"notes":"hi","rating":9}',
        )!.rating,
        isNull,
      );
    });

    test('cancelled and very old sessions are forgotten', () async {
      container.listen(focusControllerProvider(subjectId), (_, _) {});
      controller().start();
      controller().cancel();
      await restart();
      expect(state().phase, FocusPhase.setup);

      controller().start();
      clock.advance(const Duration(hours: 13));
      await restart();
      expect(state().phase, FocusPhase.setup);
    });

    test('a damaged saved session is ignored', () {
      expect(ActiveFocus.decode(null), isNull);
      expect(ActiveFocus.decode('not json'), isNull);
      expect(ActiveFocus.decode('[]'), isNull);
      expect(ActiveFocus.decode('{"subjectId": "1"}'), isNull);
    });

    test('saving gives focus XP and self-test XP for a real recall', () async {
      final result = await runSession(
        25,
        notes: 'Cells, mitosis, the role of DNA',
      );
      expect(result.focusOutcome, AwardOutcome.awarded);
      expect(result.focusXp, 25);
      expect(result.selfTestXp, 10);
      expect(result.totalXp, 35);

      final events = await DriftXpRepository(db).all();
      expect(events.map((e) => e.attribute), [
        Attribute.focus,
        Attribute.intelligence,
      ]);
    });

    test('a 5-minute session is saved but earns nothing', () async {
      final result = await runSession(5, notes: 'I remember a lot of things');
      expect(result.focusOutcome, AwardOutcome.notEligible);
      expect(result.selfTestOutcome, isNull);
      expect(result.totalXp, 0);
      final sessions = await db.select(db.studySessions).get();
      expect(sessions.single.focusedMinutes, 5);
    });

    test('a blank recall earns focus XP only', () async {
      final result = await runSession(25, notes: '  ');
      expect(result.focusXp, 25);
      expect(result.selfTestOutcome, isNull);
      final sessions = await db.select(db.studySessions).get();
      expect(sessions.single.recallNotes, isNull);
    });

    test('the fifth session in a day hits the daily limit', () async {
      for (var i = 0; i < 4; i++) {
        expect(
          (await runSession(25)).focusOutcome,
          AwardOutcome.awarded,
          reason: 'session ${i + 1}',
        );
      }
      expect(
        (await runSession(25)).focusOutcome,
        AwardOutcome.dailyLimitReached,
      );
    });
  });

  testWidgets('add a subject, focus for 25 minutes, recall, earn XP', (
    tester,
  ) async {
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    expect(find.textContaining('Add your first subject'), findsOneWidget);

    // Add a subject.
    await tapText(tester, 'Add subject');
    await tester.enterText(find.byType(TextField), 'Physics');
    await settle(tester);
    await tapText(tester, 'Save');
    expect(find.text('Physics'), findsOneWidget);

    // Start a 25-minute session and let the clock run out.
    await tapText(tester, 'Physics');
    await tapText(tester, 'Start');
    expect(find.text('25:00'), findsOneWidget);
    clock.advance(const Duration(minutes: 10));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('15:00'), findsOneWidget);
    clock.advance(const Duration(minutes: 15));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);

    // Check-out: write what you remember.
    expect(find.text('What do you remember?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Newton laws and forces');
    await tapText(tester, '4');
    await tapText(tester, 'Save session');
    expect(find.text('+35 XP'), findsOneWidget);
    expect(find.text('Focus: +25 XP'), findsOneWidget);
    expect(find.text('Self-test: +10 XP'), findsOneWidget);

    await tapText(tester, 'Back to Study');
    expect(find.text('25 min focused today'), findsOneWidget);
    // The subject now shows its minutes for the last 7 days.
    expect(find.text('25 min in the last 7 days'), findsOneWidget);
    expect(find.text('Tap to start a focus session'), findsNothing);
    expect(find.text('1 session'), findsOneWidget);

    final sessions = await tester.runAsync(
      () => db.select(db.studySessions).get(),
    );
    expect(sessions!.single.selfRating, 4);
    expect(sessions.single.recallNotes, 'Newton laws and forces');
  });

  testWidgets('a break after a session counts down, then starts the next', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftStudyRepository(db).addSubject('Maths', 0),
    );
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Maths');
    await tapText(tester, 'Start');
    clock.advance(const Duration(minutes: 25));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    await tapText(tester, 'Save session');

    await tapText(tester, 'Take a 5-minute break');
    expect(find.text('05:00'), findsOneWidget);
    expect(find.textContaining('Stand up, stretch'), findsOneWidget);
    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('03:00'), findsOneWidget);
    clock.advance(const Duration(minutes: 4));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:00'), findsOneWidget);
    expect(find.textContaining('Break over.'), findsOneWidget);
    expect(find.text('Do the 5-minute study break moves'), findsNothing);

    // One tap back to choosing the next session's length.
    await tapText(tester, 'Start next session');
    expect(find.text('Start'), findsOneWidget);
    final sessions = await tester.runAsync(
      () => db.select(db.studySessions).get(),
    );
    expect(sessions, hasLength(1));
  });

  testWidgets('a break offers the study break moves plan', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftStudyRepository(db).addSubject('Maths', 0),
    );
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Maths');
    await tapText(tester, 'Start');
    clock.advance(const Duration(minutes: 25));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    await tapText(tester, 'Save session');
    await tapText(tester, 'Take a 5-minute break');

    await tapText(tester, 'Do the 5-minute study break moves');
    expect(find.text('Study break moves'), findsWidgets);
    expect(find.text('Shoulder rolls'), findsOneWidget);

    // Back from the plan, the break is still running.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Break'), findsOneWidget);
  });

  testWidgets('after a restart, Today and Study lead back to the session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final maths = await DriftStudyRepository(db).addSubject('Maths', 0);
      await DriftStudyRepository(db).addSubject('Art', 1);
      await DriftSettingsRepository(db).write(
        'activeFocus',
        ActiveFocus(
          subjectId: maths.id,
          plannedMinutes: 25,
          startedAt: clock.now,
          focusedBefore: Duration.zero,
          runningSince: clock.now,
          atCheckout: false,
        ).encode(),
      );
    });
    clock.advance(const Duration(minutes: 5));
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);
    expect(find.text('Your Maths session is still open'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);
    await tapText(tester, 'Art');
    expect(
      find.text('Finish or cancel your Maths session first.'),
      findsOneWidget,
    );

    await tapText(tester, 'Keep going');
    expect(find.text('20:00'), findsOneWidget);

    await tapText(tester, 'Cancel session');
    await tester.tap(find.text('Cancel session').last);
    await settle(tester);
    expect(find.text('Your subjects'), findsOneWidget);
    expect(find.text('Your Maths session is still open'), findsNothing);
  });

  testWidgets('the check-out shows notes typed before a restart', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final maths = await DriftStudyRepository(db).addSubject('Maths', 0);
      await DriftSettingsRepository(db).write(
        'activeFocus',
        ActiveFocus(
          subjectId: maths.id,
          plannedMinutes: 25,
          startedAt: clock.now,
          focusedBefore: const Duration(minutes: 25),
          runningSince: null,
          atCheckout: true,
          notes: 'Adding fractions',
          rating: 3,
        ).encode(),
      );
    });
    clock.advance(const Duration(minutes: 30));
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    await tapText(tester, 'Keep going');
    expect(find.text('Adding fractions'), findsOneWidget);
    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '3'),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('a subject shows its past sessions and notes', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 18));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final repo = DriftStudyRepository(db);
      final maths = await repo.addSubject('Maths', 0);
      await repo.addSubject('Art', 1);
      await repo.saveSession(
        subjectId: maths.id,
        plannedMinutes: 25,
        focusedMinutes: 25,
        startedAt: DateTime(2026, 12, 18, 9),
        endedAt: DateTime(2026, 12, 18, 9, 25),
        recallNotes: 'Fractions: common denominators',
        selfRating: 4,
      );
      await repo.saveSession(
        subjectId: maths.id,
        plannedMinutes: 50,
        focusedMinutes: 40,
        startedAt: DateTime(2026, 12, 19, 10),
        endedAt: DateTime(2026, 12, 19, 10, 45),
      );
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);

    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Maths'),
        matching: find.byTooltip('Past sessions'),
      ),
    );
    await settle(tester);
    expect(find.text('2 sessions · 65 min in total'), findsOneWidget);
    expect(find.text('Fractions: common denominators'), findsOneWidget);
    expect(find.text('Understanding: 4 of 5'), findsOneWidget);
    expect(find.text('No notes written'), findsOneWidget);
    // Newest first.
    expect(
      tester.getTopLeft(find.text('40 min focused')).dy,
      lessThan(tester.getTopLeft(find.text('25 min focused')).dy),
    );

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Art'),
        matching: find.byTooltip('Past sessions'),
      ),
    );
    await settle(tester);
    expect(find.textContaining('No sessions yet.'), findsOneWidget);
  });

  testWidgets('Back to Study goes to Study after a session from Today', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final maths = await DriftStudyRepository(db).addSubject('Maths', 0);
      await DriftSettingsRepository(db).write(
        'activeFocus',
        ActiveFocus(
          subjectId: maths.id,
          plannedMinutes: 25,
          startedAt: clock.now,
          focusedBefore: const Duration(minutes: 25),
          runningSince: null,
          atCheckout: true,
        ).encode(),
      );
    });
    await pumpApp(tester, db: db, withProfile: true, clock: clock.call);

    // Continue from the Today tab.
    await tapText(tester, 'Keep going');
    await tapText(tester, 'Save session');
    await tapText(tester, 'Back to Study');
    expect(find.text('Your subjects'), findsOneWidget);
  });

  testWidgets('cancelling a session asks first and saves nothing', (
    tester,
  ) async {
    final clock = FakeClock(DateTime(2026, 12, 19, 9));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);
    await tester.runAsync(() => DriftStudyRepository(db).addSubject('Math', 1));
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Study'),
      ),
    );
    await settle(tester);

    await tapText(tester, 'Math');
    await tapText(tester, 'Start');
    await tapText(tester, 'Cancel session');
    expect(find.text('Cancel this session?'), findsOneWidget);
    await tapText(tester, 'Keep going');
    expect(find.text('Pause'), findsOneWidget);

    await tapText(tester, 'Cancel session');
    await tester.tap(find.text('Cancel session').last);
    await settle(tester);
    expect(find.text('No sessions yet'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.select(db.studySessions).get()),
      isEmpty,
    );
  });
}
