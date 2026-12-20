/// "This week compared with last week", from data that is already stored.
library;

import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../../study/domain/study.dart';
import '../../workout/domain/workout.dart';

/// Totals for one 7-day period.
class WeekNumbers {
  const WeekNumbers({
    this.xp = 0,
    this.focusMinutes = 0,
    this.workouts = 0,
    this.cards = 0,
    this.activeDays = 0,
  });

  final int xp;
  final int focusMinutes;

  /// Workouts that counted (at least half the sets).
  final int workouts;

  /// Knowledge Card actions done (a card's "Act" step).
  final int cards;

  /// Days with any XP.
  final int activeDays;
}

class WeekReport {
  const WeekReport({required this.thisWeek, required this.lastWeek});

  /// Today and the 6 days before it.
  final WeekNumbers thisWeek;

  /// The 7 days before those.
  final WeekNumbers lastWeek;

  /// Rolling weeks, like the weekly goals, so the report never resets to
  /// zero on a Monday morning.
  static WeekReport build({
    required Iterable<XpEvent> events,
    required Iterable<StudySession> sessions,
    required Iterable<WorkoutSession> workouts,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    // 0 = this week, 1 = last week, null = older or in the future.
    int? week(DateTime time) {
      final t = time.toLocal();
      final days = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
      if (days < 0 || days >= 14) return null;
      return days ~/ 7;
    }

    final xp = [0, 0], minutes = [0, 0], done = [0, 0], cards = [0, 0];
    final active = [<String>{}, <String>{}];
    for (final e in events) {
      final w = week(e.createdAt);
      if (w == null) continue;
      xp[w] += e.amount;
      active[w].add(XpRules.dayKey(e.createdAt));
      if (e.source == XpSource.cardAction) cards[w]++;
    }
    for (final s in sessions) {
      final w = week(s.startedAt);
      if (w != null) minutes[w] += s.focusedMinutes;
    }
    for (final s in workouts) {
      final w = week(s.startedAt);
      if (w != null && s.counts) done[w]++;
    }
    WeekNumbers numbers(int w) => WeekNumbers(
      xp: xp[w],
      focusMinutes: minutes[w],
      workouts: done[w],
      cards: cards[w],
      activeDays: active[w].length,
    );
    return WeekReport(thisWeek: numbers(0), lastWeek: numbers(1));
  }
}
