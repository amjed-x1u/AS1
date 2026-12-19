/// Numbers for the Progress tab, calculated from what is already stored.
library;

import '../../progression/domain/progression.dart';

/// XP earned on one day.
class DayXp {
  const DayXp(this.day, this.xp);

  /// Midnight (local time) at the start of the day.
  final DateTime day;
  final int xp;
}

abstract final class History {
  /// XP per day for the last [days] days, oldest first, ending today.
  /// Days without rewards are 0, so the chart has no gaps.
  static List<DayXp> dailyXp(
    Iterable<XpEvent> events,
    DateTime now, {
    required int days,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final first = DateTime(today.year, today.month, today.day - days + 1);
    final totals = List.filled(days, 0);
    for (final e in events) {
      final t = e.createdAt.toLocal();
      final day = DateTime(t.year, t.month, t.day);
      // Counted in calendar days, so daylight-saving changes do not matter.
      final index = _daysBetween(first, day);
      if (index >= 0 && index < days) totals[index] += e.amount;
    }
    return [
      for (var i = 0; i < days; i++)
        DayXp(DateTime(first.year, first.month, first.day + i), totals[i]),
    ];
  }

  static int _daysBetween(DateTime a, DateTime b) => DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

/// All-time totals shown under the chart.
class Totals {
  const Totals({
    this.focusMinutes = 0,
    this.focusSessions = 0,
    this.workouts = 0,
    this.cardsLearned = 0,
    this.cardsMastered = 0,
  });

  final int focusMinutes;
  final int focusSessions;

  /// Workouts that counted (at least half the sets).
  final int workouts;
  final int cardsLearned;
  final int cardsMastered;
}
