import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../onboarding/domain/user_profile.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/xp_rules.dart';
import '../../settings/data/settings_repository.dart';
import '../../study/data/study_repository.dart';
import '../domain/weekly_goals.dart';

/// Goals are small settings (key and value), so no new table is needed and
/// backups include them automatically.
class WeeklyGoalsController extends AsyncNotifier<WeeklyGoals> {
  static const _focus = 'goal.focusMinutes';
  static const _workouts = 'goal.workouts';
  static const _days = 'goal.activeDays';

  @override
  Future<WeeklyGoals> build() async {
    final repo = ref.read(settingsRepositoryProvider);
    final profile = await ref.watch(profileControllerProvider.future);
    int? number(String? v) => v == null ? null : int.tryParse(v);
    const d = WeeklyGoals.defaults;
    // Without a fitness goal, nobody is pushed to train.
    final defaultWorkouts =
        profile == null || profile.goals.contains(Goal.fitness)
        ? d.workouts
        : 0;
    return WeeklyGoals(
      focusMinutes: number(await repo.read(_focus)) ?? d.focusMinutes,
      workouts: number(await repo.read(_workouts)) ?? defaultWorkouts,
      activeDays: number(await repo.read(_days)) ?? d.activeDays,
    );
  }

  Future<void> save(WeeklyGoals goals) async {
    state = AsyncData(goals);
    final repo = ref.read(settingsRepositoryProvider);
    await repo.write(_focus, '${goals.focusMinutes}');
    await repo.write(_workouts, '${goals.workouts}');
    await repo.write(_days, '${goals.activeDays}');
  }
}

final weeklyGoalsProvider =
    AsyncNotifierProvider<WeeklyGoalsController, WeeklyGoals>(
      WeeklyGoalsController.new,
    );

/// The start of the 7-day window (6 days ago at midnight). It only changes
/// once a day, so the queries below are not restarted every minute.
final _weekStartProvider = Provider<DateTime>((ref) {
  final now = ref.watch(nowProvider);
  return DateTime(now.year, now.month, now.day - 6);
});

final _weekSessionsProvider = StreamProvider((ref) {
  final start = ref.watch(_weekStartProvider);
  return ref
      .watch(studyRepositoryProvider)
      .watchSessionsBetween(start, start.add(const Duration(days: 8)));
});

final weeklyProgressProvider = Provider<WeeklyProgress?>((ref) {
  final goals = ref.watch(weeklyGoalsProvider).value;
  if (goals == null) return null;
  final start = ref.watch(_weekStartProvider);
  final events = [
    for (final e in ref.watch(xpEventsProvider).value ?? const [])
      if (!e.createdAt.isBefore(start)) e,
  ];
  final sessions = ref.watch(_weekSessionsProvider).value ?? const [];
  return WeeklyProgress(
    goals: goals,
    focusMinutes: sessions.fold(0, (sum, s) => sum + s.focusedMinutes),
    // Only workouts that earned XP count, so tapping through does not.
    workouts: events.where((e) => e.source == XpSource.workout).length,
    activeDays: events.map((e) => XpRules.dayKey(e.createdAt)).toSet().length,
  );
});
