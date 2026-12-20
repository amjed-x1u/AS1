import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/l10n/generated/app_localizations.dart';
import 'package:student_system/features/knowledge/data/knowledge_repository.dart';
import 'package:student_system/features/knowledge/domain/card_progress.dart';
import 'package:student_system/features/knowledge/presentation/reflections_screen.dart';

import 'helpers.dart';
import 'knowledge_test.dart' show loadCardsFromDisk;

CardProgress done(String id, DateTime at, String? reflection) => CardProgress(
  cardId: id,
  completedAt: at,
  reflection: reflection,
  reviewStep: 0,
  nextReviewAt: at.add(const Duration(days: 1)),
);

void main() {
  final cards = loadCardsFromDisk();

  test('lists written reflections newest first and skips empty ones', () {
    final list = reflectionsOf(cards, {
      'muscles': done('muscles', DateTime(2026, 12, 10), 'Squats were hard.'),
      'retrieval': done('retrieval', DateTime(2026, 12, 18), 'Testing works.'),
      'spacing': done('spacing', DateTime(2026, 12, 19), '   '),
      'sleep': done('sleep', DateTime(2026, 12, 19), null),
    });
    expect(list.map((r) => r.card.id), ['retrieval', 'muscles']);
  });

  testWidgets('Learn opens My reflections, which shows what was written', (
    tester,
  ) async {
    addTearDown(rootBundle.clear);
    final db = memoryDatabase();
    addTearDown(db.close);
    await tester.runAsync(
      () => DriftCardProgressRepository(db).complete(
        done('muscles', DateTime(2026, 12, 19, 9), 'Squats were the hardest.'),
      ),
    );
    await pumpApp(tester, db: db, withProfile: true);
    await tester.tap(find.text('Learn').last);
    await settle(tester);
    await tester.tap(find.byTooltip('My reflections'));
    await settle(tester);

    expect(find.text('How muscles get stronger'), findsOneWidget);
    expect(find.text('Squats were the hardest.'), findsOneWidget);
    expect(
      find.text(
        'Which exercise felt hardest, and how hard was the workout from 1 '
        'to 10?',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with nothing written it explains how to add one', (
    tester,
  ) async {
    addTearDown(rootBundle.clear);
    final db = await pumpApp(tester, withProfile: true);
    addTearDown(db.close);
    await tester.tap(find.text('Learn').last);
    await settle(tester);
    await tester.tap(find.byTooltip('My reflections'));
    await settle(tester);
    final en = lookupAppLocalizations(const Locale('en'));
    expect(find.text(en.reflectionsEmpty), findsOneWidget);
    expect(lookupAppLocalizations(const Locale('ar')).myReflections, 'تأملاتي');
  });
}
