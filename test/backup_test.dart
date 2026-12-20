import 'package:drift/drift.dart';

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/features/backup/data/backup_service.dart';
import 'package:student_system/features/checkin/application/check_in_providers.dart';
import 'package:student_system/features/checkin/data/check_in_repository.dart';
import 'package:student_system/features/flashcards/data/flashcard_repository.dart';
import 'package:student_system/features/habits/data/habit_repository.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/progression/application/progression_service.dart';
import 'package:student_system/features/progression/data/xp_repository.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  // Two databases at once is on purpose here: one per "device".
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('a backup restores every table on another device', () async {
    final a = memoryDatabase();
    final b = memoryDatabase();
    addTearDown(a.close);
    addTearDown(b.close);
    final now = DateTime(2026, 12, 19, 9);

    await DriftProfileRepository(a).save(sampleProfile);
    final subject = await DriftStudyRepository(a).addSubject('Math', 2);
    final xp = DriftXpRepository(a);
    await CheckInSaver(
      DriftCheckInRepository(a),
      ProgressionService(xp, clock: () => now),
      () => now,
    ).save(mood: 4, energy: 3, sleep: 5, note: 'Calm, "quoted" note');
    final habit = await DriftHabitRepository(a).addHabit('Read', now);
    await DriftHabitRepository(a).setDone(habit, '2026-12-19', done: true);

    await FlashcardRepository(a).add(
      subjectId: subject.id,
      question: 'What is 7 x 8?',
      answer: '56',
      now: now,
    );

    // b already has other data: restoring replaces it.
    final old = await DriftStudyRepository(b).addSubject('Old', 0);
    await FlashcardRepository(b)
        .add(subjectId: old.id, question: 'Old Q', answer: 'Old A', now: now);

    final text = await BackupService(a).export(now: now);
    expect(jsonDecode(text)['schemaVersion'], a.schemaVersion);
    await BackupService(b).restore(text);

    final profile = await DriftProfileRepository(b).load();
    expect(profile?.displayName, 'Sara');
    expect(profile?.goals, sampleProfile.goals);
    final subjects = await DriftStudyRepository(b).watchSubjects().first;
    expect(subjects.map((s) => (s.id, s.name)), [(subject.id, 'Math')]);
    final cards = await FlashcardRepository(b).watchAll().first;
    expect(cards.map((c) => (c.subjectId, c.question)), [
      (subject.id, 'What is 7 x 8?'),
    ]);
    final checkIns = await DriftCheckInRepository(b).watchRecent().first;
    expect(checkIns.single.note, 'Calm, "quoted" note');
    expect(checkIns.single.updatedAt, now);
    final events = await DriftXpRepository(b).watchAll().first;
    expect(events, hasLength(1));
    expect(events.single.createdAt, now);
    final done = await DriftHabitRepository(b)
        .watchDoneDays(fromDay: '2026-12-01')
        .first;
    expect(done[habit], {'2026-12-19'});

    // The same activity still cannot pay twice after a restore.
    expect(
      await ProgressionService(
        DriftXpRepository(b),
        clock: () => now,
      ).award(XpRules.checkIn(day: now)),
      AwardOutcome.alreadyRewarded,
    );
  });

  test('bad text changes nothing', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await DriftStudyRepository(db).addSubject('Keep me', 1);
    final service = BackupService(db);

    Future<BackupError?> errorOf(String text) async {
      try {
        await service.restore(text);
        return null;
      } on BackupException catch (e) {
        return e.error;
      }
    }

    expect(await errorOf('hello'), BackupError.notABackup);
    expect(await errorOf('{"format":"other"}'), BackupError.notABackup);
    final good = jsonDecode(await service.export()) as Map<String, dynamic>;
    expect(
      await errorOf(jsonEncode({...good, 'schemaVersion': 999})),
      BackupError.tooNew,
    );
    // A row missing a required value fails, and the transaction undoes
    // the delete.
    final broken = {
      ...good,
      'tables': {
        'subjects': [
          {'id': 5},
        ],
      },
    };
    expect(await errorOf(jsonEncode(broken)), BackupError.notABackup);
    final subjects = await DriftStudyRepository(db).watchSubjects().first;
    expect(subjects.map((s) => s.name), ['Keep me']);
  });

  testWidgets('copy a backup in Settings and restore it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.runAsync(() => DriftStudyRepository(db).addSubject('Math', 0));

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Copy backup'), 200);
    await tapText(tester, 'Copy backup');
    expect(find.textContaining('Backup copied.'), findsOneWidget);
    expect(clipboard, contains('student-system-backup'));
    // Let the message go away so it does not cover the next screen's button.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first)
        .removeCurrentSnackBar();
    await settle(tester);

    // Change the data, then restore the copy.
    await tester.runAsync(
      () => DriftStudyRepository(db).addSubject('Added later', 1),
    );
    await tapText(tester, 'Restore from backup');
    await tester.enterText(find.byType(TextField), 'not a backup');
    await tester.pump();
    await tapText(tester, 'Restore');
    await tapText(tester, 'Replace');
    expect(find.textContaining('not a Student System backup'), findsOneWidget);

    await tester.enterText(find.byType(TextField), clipboard!);
    await tester.pump();
    await tapText(tester, 'Restore');
    expect(find.text('Replace all data?'), findsOneWidget);
    await tapText(tester, 'Replace');
    expect(find.text('Backup restored.'), findsOneWidget);
    expect(appBarTitle('Today'), findsOneWidget);
    final subjects = await tester.runAsync(
      () => DriftStudyRepository(db).watchSubjects().first,
    );
    expect(subjects!.map((s) => s.name), ['Math']);
  });
}
