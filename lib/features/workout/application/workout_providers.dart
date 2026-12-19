import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../onboarding/application/profile_controller.dart';
import '../data/workout_repository.dart';
import '../domain/workout.dart';

/// Every plan that ships with the app.
final workoutTemplatesProvider = FutureProvider<List<WorkoutTemplate>>(
  (ref) => ref.watch(workoutContentProvider).loadTemplates(),
);

final workoutTemplateProvider = FutureProvider.family<WorkoutTemplate?, String>(
  (ref, id) async {
    final all = await ref.watch(workoutTemplatesProvider.future);
    return all.where((t) => t.id == id).firstOrNull;
  },
);

/// The plans this user can do (equipment and safety), easiest first.
final availableWorkoutsProvider = Provider<List<WorkoutTemplate>>((ref) {
  final all = ref.watch(workoutTemplatesProvider).value ?? const [];
  final profile = ref.watch(profileControllerProvider).value;
  if (profile == null) return const [];
  return WorkoutPlanner.available(all, profile);
});

final suggestedWorkoutProvider = Provider<WorkoutTemplate?>((ref) {
  final all = ref.watch(workoutTemplatesProvider).value ?? const [];
  final profile = ref.watch(profileControllerProvider).value;
  if (profile == null) return null;
  return WorkoutPlanner.suggested(all, profile);
});

/// Workouts since Monday of this week (local time), newest first.
final weekWorkoutsProvider = StreamProvider<List<WorkoutSession>>((ref) {
  final now = ref.watch(nowProvider);
  final today = DateTime(now.year, now.month, now.day);
  final monday = today.subtract(Duration(days: today.weekday - 1));
  return ref
      .watch(workoutRepositoryProvider)
      .watchBetween(monday, DateTime(today.year, today.month, today.day + 1));
});

/// How far back "last done" looks on the Train tab.
const lastDoneWindow = Duration(days: 365);

/// When each plan was last done, within the last year.
final planLastDoneProvider = StreamProvider<Map<String, DateTime>>((ref) {
  final now = ref.watch(nowProvider);
  final today = DateTime(now.year, now.month, now.day);
  return ref
      .watch(workoutRepositoryProvider)
      .watchBetween(
        today.subtract(lastDoneWindow),
        DateTime(today.year, today.month, today.day + 1),
      )
      .map(lastDoneByPlan);
});

/// The latest workouts, newest first, for the "Past workouts" page.
final recentWorkoutsProvider = StreamProvider.autoDispose<List<WorkoutSession>>(
  (ref) => ref.watch(workoutRepositoryProvider).watchRecent(),
);
