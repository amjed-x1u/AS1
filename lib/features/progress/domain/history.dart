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

  /// The last [weeks] weeks as rows of 7 days, for a calendar grid.
  ///
  /// Rows start on [firstDayOfWeek] (0 = Sunday ... 6 = Saturday, as in
  /// `MaterialLocalizations.firstDayOfWeekIndex`). Days after today are
  /// `null`, so the grid can leave them empty.
  static List<List<DayXp?>> calendar(
    Iterable<XpEvent> events,
    DateTime now, {
    int weeks = 5,
    int firstDayOfWeek = 0,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    // DateTime.weekday is 1 (Monday) to 7 (Sunday); make Sunday 0.
    final todayIndex = today.weekday % 7;
    final offset = (todayIndex - firstDayOfWeek + 7) % 7;
    final start = DateTime(
      today.year,
      today.month,
      today.day - offset - 7 * (weeks - 1),
    );
    final days = _daysBetween(start, today) + 1;
    final xp = dailyXp(events, now, days: days);
    return [
      for (var w = 0; w < weeks; w++)
        [
          for (var d = 0; d < 7; d++)
            w * 7 + d < xp.length ? xp[w * 7 + d] : null,
        ],
    ];
  }

  /// How dark a day looks: 0 (nothing) to 3 (a lot).
  static int level(int xp) => switch (xp) {
    0 => 0,
    < 25 => 1,
    < 60 => 2,
    _ => 3,
  };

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
