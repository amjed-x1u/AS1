import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/check_in_repository.dart';
import '../domain/check_in.dart';

/// The last 30 check-ins, newest first, updated live.
final recentCheckInsProvider = StreamProvider<List<CheckIn>>(
  (ref) => ref.watch(checkInRepositoryProvider).watchRecent(),
);

/// Today's check-in, or `null` when the user has not checked in today.
final todayCheckInProvider = Provider<CheckIn?>((ref) {
  final today = XpRules.dayKey(ref.watch(nowProvider));
  final recent = ref.watch(recentCheckInsProvider).value ?? const [];
  for (final c in recent) {
    if (c.day == today) return c;
  }
  return null;
});

/// The check-ins of the last 7 days (today included), newest first.
final weekCheckInsProvider = Provider<List<CheckIn>>((ref) {
  final now = ref.watch(nowProvider);
  final days = {
    for (var i = 0; i < 7; i++)
      XpRules.dayKey(DateTime(now.year, now.month, now.day - i)),
  };
  final recent = ref.watch(recentCheckInsProvider).value ?? const [];
  return [
    for (final c in recent)
      if (days.contains(c.day)) c,
  ];
});

/// Saves today's check-in and gives its XP (once a day).
class CheckInSaver {
  CheckInSaver(this._repo, this._progression, this._clock);

  final CheckInRepository _repo;
  final ProgressionService _progression;
  final DateTime Function() _clock;

  Future<AwardOutcome> save({
    required int mood,
    required int energy,
    required int sleep,
    String? note,
  }) async {
    for (final v in [mood, energy, sleep]) {
      if (!CheckIn.isValidScore(v)) {
        throw ArgumentError.value(v, 'score', 'must be 1 to 5');
      }
    }
    final now = _clock();
    final trimmed = note?.trim();
    await _repo.save(
      CheckIn(
        day: XpRules.dayKey(now),
        mood: mood,
        energy: energy,
        sleep: sleep,
        note: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
        updatedAt: now,
      ),
    );
    return _progression.award(XpRules.checkIn(day: now));
  }
}

final checkInSaverProvider = Provider<CheckInSaver>(
  (ref) => CheckInSaver(
    ref.watch(checkInRepositoryProvider),
    ref.watch(progressionServiceProvider),
    ref.watch(clockProvider),
  ),
);
