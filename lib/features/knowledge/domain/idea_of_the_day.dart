import 'knowledge_card.dart';

/// Picks one Knowledge Card for [day], for the "Idea of the day" on Today.
///
/// Cards the user has not completed come first, so the idea is usually
/// something new; once every card is done, all of them take turns. The
/// choice depends only on the calendar date, so it stays the same all day
/// and changes at midnight. Returns `null` when there are no cards.
KnowledgeCard? ideaOfTheDay(
  List<KnowledgeCard> cards,
  Set<String> completed,
  DateTime day,
) {
  if (cards.isEmpty) return null;
  final fresh = [
    for (final c in cards)
      if (!completed.contains(c.id)) c,
  ];
  final pool = fresh.isEmpty ? cards : fresh;
  final dayNumber =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return pool[dayNumber % pool.length];
}
