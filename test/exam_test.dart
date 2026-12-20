import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/l10n/generated/app_localizations.dart';
import 'package:student_system/features/backup/data/backup_service.dart';
import 'package:student_system/features/exams/data/exam_repository.dart';
import 'package:student_system/features/exams/domain/exam.dart';

import 'helpers.dart';

void main() {
  final now = DateTime(2026, 12, 20, 22, 30);
  Exam exam(int id, DateTime day) => Exam(id: id, name: 'E$id', day: day);

  test('days left are counted by calendar date', () {
    expect(exam(1, DateTime(2026, 12, 20)).daysLeft(now), 0);
    expect(exam(1, DateTime(2026, 12, 21)).daysLeft(now), 1);
    expect(exam(1, DateTime(2027, 1, 3)).daysLeft(now), 14);
    expect(exam(1, DateTime(2026, 12, 19)).daysLeft(now), -1);
  });

  test('upcoming exams: soonest first, past ones hidden', () {
    final list = upcomingExams([
      exam(1, DateTime(2027, 1, 10)),
      exam(2, DateTime(2026, 12, 19)), // yesterday
      exam(3, DateTime(2026, 12, 20)), // today
      exam(4, DateTime(2026, 12, 28)),
    ], now);
    expect(list.map((e) => e.id), [3, 4, 1]);
  });

  test('exams are saved, deleted and part of backups', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final repo = ExamRepository(db);
    await repo.add('  Maths final ', DateTime(2027, 1, 3, 15, 45));
    await repo.add('Physics', DateTime(2027, 2, 1));
    var all = await repo.watchAll().first;
    expect(all.map((e) => (e.name, e.day)), [
      ('Maths final', DateTime(2027, 1, 3)),
      ('Physics', DateTime(2027, 2, 1)),
    ]);

    final backup = await BackupService(db).export();
    await repo.delete(all.first.id);
    all = await repo.watchAll().first;
    expect(all.map((e) => e.name), ['Physics']);

    await BackupService(db).restore(backup);
    all = await repo.watchAll().first;
    expect(all.map((e) => e.name), ['Maths final', 'Physics']);
  });

  test('Arabic day counts use the right plural forms', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(ar.examInDays(2), 'يومان');
    expect(ar.examInDays(5), '5 أيام');
    expect(ar.examInDays(14), '14 يومًا');
  });

  testWidgets('add an exam on the Study tab and see its countdown', (
    tester,
  ) async {
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(DateTime(2026, 12, 20, 10));
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);
    await tester.tap(find.text('Study').last);
    await settle(tester);
    expect(find.textContaining('Add an upcoming exam'), findsOneWidget);

    await tapText(tester, 'Add exam');
    await tester.enterText(find.byType(TextField), 'Maths final');
    await tester.pump();
    await tapText(tester, 'Save');

    // The sheet suggests 14 days ahead.
    expect(find.text('Maths final'), findsOneWidget);
    expect(find.text('14 days'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete exam'));
    await settle(tester);
    await tapText(tester, 'Delete');
    expect(find.text('Maths final'), findsNothing);
  });
}
