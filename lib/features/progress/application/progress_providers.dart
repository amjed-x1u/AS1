import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../knowledge/application/knowledge_providers.dart';
import '../../knowledge/domain/card_progress.dart';
import '../../progression/application/progression_service.dart';
import '../../study/data/study_repository.dart';
import '../../workout/data/workout_repository.dart';
import '../domain/history.dart';
import '../domain/week_report.dart';

/// Far enough back and ahead to mean "all of them".
final _ever = (DateTime(2000), DateTime(3000));

/// XP per day for the last 7 or 30 days.
final xpHistoryProvider = Provider.family<List<DayXp>, int>((ref, days) {
  final events = ref.watch(xpEventsProvider).value ?? const [];
  return History.dailyXp(events, ref.watch(nowProvider), days: days);
});

final _allSessionsProvider = StreamProvider(
  (ref) => ref
      .watch(studyRepositoryProvider)
      .watchSessionsBetween(_ever.$1, _ever.$2),
);

final _allWorkoutsProvider = StreamProvider(
  (ref) =>
      ref.watch(workoutRepositoryProvider).watchBetween(_ever.$1, _ever.$2),
);

final totalsProvider = Provider<Totals>((ref) {
  final sessions = ref.watch(_allSessionsProvider).value ?? const [];
  final workouts = ref.watch(_allWorkoutsProvider).value ?? const [];
  final cards = ref.watch(cardProgressProvider).value ?? const {};
  return Totals(
    focusMinutes: sessions.fold(0, (sum, s) => sum + s.focusedMinutes),
    focusSessions: sessions.length,
    workouts: workouts.where((w) => w.counts).length,
    cardsLearned: cards.length,
    cardsMastered: cards.values
        .where((c) => c.status == CardStatus.mastered)
        .length,
  );
});

/// The most recent rewards, newest first.
final recentActivityProvider = Provider((ref) {
  final events = [...?ref.watch(xpEventsProvider).value];
  events.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return events.take(10).toList();
});

/// This week (the last 7 days) compared with the 7 days before.
final weekReportProvider = Provider<WeekReport>(
  (ref) => WeekReport.build(
    events: ref.watch(xpEventsProvider).value ?? const [],
    sessions: ref.watch(_allSessionsProvider).value ?? const [],
    workouts: ref.watch(_allWorkoutsProvider).value ?? const [],
    now: ref.watch(nowProvider),
  ),
);
