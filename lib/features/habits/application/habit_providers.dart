import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';

final habitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchHabits(),
);

/// The 7 day keys ending today, oldest first.
final _weekKeysProvider = Provider<List<String>>((ref) {
  final now = ref.watch(nowProvider);
  return [
    for (var i = 6; i >= 0; i--)
      XpRules.dayKey(DateTime(now.year, now.month, now.day - i)),
  ];
});

final _doneDaysProvider = StreamProvider<Map<int, Set<String>>>((ref) {
  final from = ref.watch(_weekKeysProvider).first;
  return ref.watch(habitRepositoryProvider).watchDoneDays(fromDay: from);
});

/// Every habit with "done today" and "days this week".
final habitStatusesProvider = Provider<List<HabitStatus>>((ref) {
  final week = ref.watch(_weekKeysProvider);
  return HabitStatus.build(
    habits: ref.watch(habitsProvider).value ?? const [],
    doneDays: ref.watch(_doneDaysProvider).value ?? const {},
    todayKey: week.last,
    weekKeys: week.toSet(),
  );
});

/// Ticks and unticks habits for today, and gives the XP.
class HabitTicker {
  HabitTicker(this._repo, this._progression, this._clock);

  final HabitRepository _repo;
  final ProgressionService _progression;
  final DateTime Function() _clock;

  /// Returns the XP outcome when ticking, `null` when unticking.
  Future<AwardOutcome?> setDone(int habitId, {required bool done}) async {
    final now = _clock();
    await _repo.setDone(habitId, XpRules.dayKey(now), done: done);
    if (!done) return null;
    return _progression.award(XpRules.habit(habitId: habitId, day: now));
  }
}

final habitTickerProvider = Provider<HabitTicker>(
  (ref) => HabitTicker(
    ref.watch(habitRepositoryProvider),
    ref.watch(progressionServiceProvider),
    ref.watch(clockProvider),
  ),
);
