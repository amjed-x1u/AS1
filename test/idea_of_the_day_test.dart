import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/core/l10n/generated/app_localizations.dart';
import 'package:student_system/features/knowledge/domain/idea_of_the_day.dart';

import 'helpers.dart';
import 'knowledge_test.dart' show loadCardsFromDisk;

void main() {
  final cards = loadCardsFromDisk();
  final day = DateTime(2026, 12, 20, 9);

  test('the idea stays the same all day and changes the next day', () {
    final morning = ideaOfTheDay(cards, {}, DateTime(2026, 12, 20, 0, 1));
    final night = ideaOfTheDay(cards, {}, DateTime(2026, 12, 20, 23, 59));
    final tomorrow = ideaOfTheDay(cards, {}, DateTime(2026, 12, 21, 9));
    expect(morning, isNotNull);
    expect(night!.id, morning!.id);
    expect(tomorrow!.id, isNot(morning.id));
  });

  test('cards not done yet come first', () {
    final done = {for (final c in cards.skip(1)) c.id};
    for (var i = 0; i < 5; i++) {
      final d = day.add(Duration(days: i));
      expect(ideaOfTheDay(cards, done, d)!.id, cards.first.id);
    }
  });

  test('once every card is done, all of them take turns', () {
    final all = {for (final c in cards) c.id};
    final seen = {
      for (var i = 0; i < cards.length; i++)
        ideaOfTheDay(cards, all, day.add(Duration(days: i)))!.id,
    };
    expect(seen, hasLength(cards.length));
  });

  test('no cards, no idea', () {
    expect(ideaOfTheDay(const [], const {}, day), isNull);
  });

  testWidgets('Today shows the idea and opens its card', (tester) async {
    addTearDown(rootBundle.clear);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final clock = FakeClock(day);
    final db = await pumpApp(tester, withProfile: true, clock: clock.call);
    addTearDown(db.close);

    final idea = ideaOfTheDay(cards, {}, day)!;
    await tester.scrollUntilVisible(find.text('Idea of the day'), 200);
    expect(find.text(idea.title.of('en')), findsOneWidget);
    expect(find.text('Open this card'), findsOneWidget);

    await tester.tap(find.text('Open this card'));
    await settle(tester);
    expect(find.text(idea.title.of('en')), findsWidgets);
    expect(find.text('Idea of the day'), findsNothing);
    expect(
      lookupAppLocalizations(const Locale('ar')).ideaOfTheDay,
      'فكرة اليوم',
    );
  });
}
