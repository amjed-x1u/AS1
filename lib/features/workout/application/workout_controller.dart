import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/workout_repository.dart';
import '../domain/workout.dart';

/// The steps of one workout, in order.
enum WorkoutPhase { overview, exercise, rest, summary, done }

class WorkoutResult {
  const WorkoutResult({
    required this.setsDone,
    required this.setsPlanned,
    required this.minutes,
    required this.outcome,
    required this.xp,
  });

  final int setsDone;
  final int setsPlanned;
  final int minutes;
  final AwardOutcome outcome;
  final int xp;
}

class WorkoutState {
  const WorkoutState({
    this.phase = WorkoutPhase.overview,
    this.itemIndex = 0,
    this.setIndex = 0,
    this.setsDone = 0,
    this.startedAt,
    this.restUntil,
    required this.now,
    this.result,
  });

  final WorkoutPhase phase;

  /// Which exercise of the plan, and which set of it, comes next.
  final int itemIndex;
  final int setIndex;
  final int setsDone;
  final DateTime? startedAt;
  final DateTime? restUntil;
  final DateTime now;
  final WorkoutResult? result;

  Duration get restLeft {
    if (restUntil == null) return Duration.zero;
    final left = restUntil!.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  WorkoutState copyWith({
    WorkoutPhase? phase,
    int? itemIndex,
    int? setIndex,
    int? setsDone,
    DateTime? startedAt,
    DateTime? Function()? restUntil,
    DateTime? now,
    WorkoutResult? result,
  }) => WorkoutState(
    phase: phase ?? this.phase,
    itemIndex: itemIndex ?? this.itemIndex,
    setIndex: setIndex ?? this.setIndex,
    setsDone: setsDone ?? this.setsDone,
    startedAt: startedAt ?? this.startedAt,
    restUntil: restUntil != null ? restUntil() : this.restUntil,
    now: now ?? this.now,
    result: result ?? this.result,
  );
}

/// Runs one workout: sets to tick, rest timer between sets, a summary with
/// effort and notes, then saving and XP.
///
/// One controller per plan id, thrown away when the workout screen closes.
class WorkoutController extends Notifier<WorkoutState> {
  WorkoutController(this.templateId);

  final String templateId;
  Timer? _ticker;

  DateTime _now() => ref.read(clockProvider)();

  @override
  WorkoutState build() {
    ref.onDispose(() => _ticker?.cancel());
    return WorkoutState(now: _now());
  }

  void start() {
    if (state.phase != WorkoutPhase.overview) return;
    final now = _now();
    state = state.copyWith(
      phase: WorkoutPhase.exercise,
      startedAt: now,
      now: now,
    );
  }

  /// The user finished the current set. Rests, or ends after the last set.
  void completeSet(WorkoutTemplate plan) {
    if (state.phase != WorkoutPhase.exercise) return;
    final item = plan.items[state.itemIndex];
    final done = state.setsDone + 1;
    final lastSet = state.setIndex + 1 >= item.sets;
    final lastItem = state.itemIndex + 1 >= plan.items.length;
    if (lastSet && lastItem) {
      state = state.copyWith(
        setsDone: done,
        phase: WorkoutPhase.summary,
        now: _now(),
      );
      return;
    }
    final now = _now();
    state = state.copyWith(
      setsDone: done,
      itemIndex: lastSet ? state.itemIndex + 1 : state.itemIndex,
      setIndex: lastSet ? 0 : state.setIndex + 1,
      phase: WorkoutPhase.rest,
      restUntil: () => now.add(Duration(seconds: item.restSeconds)),
      now: now,
    );
    _startTicking();
  }

  void skipRest() {
    if (state.phase != WorkoutPhase.rest) return;
    _ticker?.cancel();
    state = state.copyWith(
      phase: WorkoutPhase.exercise,
      restUntil: () => null,
      now: _now(),
    );
  }

  /// Moves to the next exercise without doing the rest of this one's sets.
  void skipExercise(WorkoutTemplate plan) {
    if (state.phase != WorkoutPhase.exercise &&
        state.phase != WorkoutPhase.rest) {
      return;
    }
    _ticker?.cancel();
    if (state.itemIndex + 1 >= plan.items.length) {
      stop();
      return;
    }
    state = state.copyWith(
      phase: WorkoutPhase.exercise,
      itemIndex: state.itemIndex + 1,
      setIndex: 0,
      restUntil: () => null,
      now: _now(),
    );
  }

  /// Ends early. What was done is still saved in the summary.
  void stop() {
    if (state.phase != WorkoutPhase.exercise &&
        state.phase != WorkoutPhase.rest) {
      return;
    }
    _ticker?.cancel();
    state = state.copyWith(
      phase: WorkoutPhase.summary,
      restUntil: () => null,
      now: _now(),
    );
  }

  /// Saves the workout and gives XP when at least half the sets were done
  /// and it lasted at least half the planned time.
  /// Only one workout a day earns XP; [ProgressionService] checks that.
  Future<void> save(WorkoutTemplate plan, {int? effort, String? notes}) async {
    if (state.phase != WorkoutPhase.summary) return;
    final text = notes?.trim();
    final end = _now();
    final session = await ref
        .read(workoutRepositoryProvider)
        .save(
          templateId: plan.id,
          startedAt: state.startedAt!,
          endedAt: end,
          setsDone: state.setsDone,
          setsPlanned: plan.totalSets,
          effort: effort,
          notes: (text == null || text.isEmpty) ? null : text,
        );

    var outcome = AwardOutcome.notEligible;
    var xp = 0;
    // Tapping through a plan in seconds does not count: the workout must
    // also last at least half of the plan's planned time.
    final longEnough =
        end.difference(session.startedAt) >=
        Duration(minutes: plan.minutes ~/ 2);
    if (session.counts && longEnough) {
      final claim = XpRules.workout(
        workoutId: 'workout-${session.id}',
        level: plan.level,
        cardio: plan.cardio,
      );
      outcome = await ref.read(progressionServiceProvider).award(claim);
      if (outcome == AwardOutcome.awarded) xp = claim.amount;
    }
    state = state.copyWith(
      phase: WorkoutPhase.done,
      now: end,
      result: WorkoutResult(
        setsDone: session.setsDone,
        setsPlanned: session.setsPlanned,
        minutes: end.difference(session.startedAt).inMinutes,
        outcome: outcome,
        xp: xp,
      ),
    );
  }

  void _startTicking() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(now: _now());
      if (state.phase == WorkoutPhase.rest && state.restLeft == Duration.zero) {
        skipRest();
      }
    });
  }
}

final workoutControllerProvider = NotifierProvider.autoDispose
    .family<WorkoutController, WorkoutState, String>(WorkoutController.new);
