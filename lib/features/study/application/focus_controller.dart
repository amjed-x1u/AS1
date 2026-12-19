import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/study_repository.dart';

/// The steps of one focus session, in order.
enum FocusPhase { setup, running, paused, checkout, done }

/// What the user earned when the session was saved.
class FocusResult {
  const FocusResult({
    required this.focusedMinutes,
    required this.focusOutcome,
    required this.focusXp,
    this.selfTestOutcome,
    this.selfTestXp = 0,
  });

  final int focusedMinutes;
  final AwardOutcome focusOutcome;
  final int focusXp;

  /// `null` when no self-test was written.
  final AwardOutcome? selfTestOutcome;
  final int selfTestXp;

  int get totalXp => focusXp + selfTestXp;
}

/// Everything the focus screen shows. It never changes in place: every
/// change makes a new [FocusState], which tells the screen to redraw.
class FocusState {
  const FocusState({
    this.phase = FocusPhase.setup,
    this.plannedMinutes = 25,
    this.startedAt,
    this.focusedBefore = Duration.zero,
    this.runningSince,
    required this.now,
    this.result,
  });

  final FocusPhase phase;
  final int plannedMinutes;
  final DateTime? startedAt;

  /// Focus time from earlier runs (before the last pause).
  final Duration focusedBefore;

  /// When the current run started; `null` while paused.
  final DateTime? runningSince;

  /// The time of the last tick, so the screen can show the countdown.
  final DateTime now;
  final FocusResult? result;

  /// Time actually spent focusing, not counting pauses. It is calculated
  /// from the clock, so it stays correct even if a tick is missed.
  Duration get focused =>
      focusedBefore +
      (runningSince == null ? Duration.zero : now.difference(runningSince!));

  Duration get planned => Duration(minutes: plannedMinutes);

  Duration get remaining {
    final left = planned - focused;
    return left.isNegative ? Duration.zero : left;
  }

  int get focusedMinutes => focused.inMinutes;

  FocusState copyWith({
    FocusPhase? phase,
    int? plannedMinutes,
    DateTime? startedAt,
    Duration? focusedBefore,
    DateTime? Function()? runningSince,
    DateTime? now,
    FocusResult? result,
  }) => FocusState(
    phase: phase ?? this.phase,
    plannedMinutes: plannedMinutes ?? this.plannedMinutes,
    startedAt: startedAt ?? this.startedAt,
    focusedBefore: focusedBefore ?? this.focusedBefore,
    runningSince: runningSince != null ? runningSince() : this.runningSince,
    now: now ?? this.now,
    result: result ?? this.result,
  );
}

/// Runs one focus session for one subject: setup, countdown, check-out,
/// then saving and XP.
///
/// It is an `autoDispose.family` provider: there is one controller per
/// subject, and it is thrown away when the focus screen closes.
class FocusController extends Notifier<FocusState> {
  FocusController(this.subjectId);

  final int subjectId;
  Timer? _ticker;

  DateTime _now() => ref.read(clockProvider)();

  @override
  FocusState build() {
    ref.onDispose(() => _ticker?.cancel());
    return FocusState(now: _now());
  }

  void setLength(int minutes) {
    if (state.phase != FocusPhase.setup) return;
    state = state.copyWith(plannedMinutes: minutes);
  }

  void start() {
    if (state.phase != FocusPhase.setup) return;
    final now = _now();
    state = state.copyWith(
      phase: FocusPhase.running,
      startedAt: now,
      runningSince: () => now,
      now: now,
    );
    _startTicking();
  }

  void pause() {
    if (state.phase != FocusPhase.running) return;
    _ticker?.cancel();
    final now = _now();
    final focused = state.copyWith(now: now).focused;
    state = state.copyWith(
      phase: FocusPhase.paused,
      focusedBefore: focused,
      runningSince: () => null,
      now: now,
    );
  }

  void resume() {
    if (state.phase != FocusPhase.paused) return;
    final now = _now();
    state = state.copyWith(
      phase: FocusPhase.running,
      runningSince: () => now,
      now: now,
    );
    _startTicking();
  }

  /// Stops the countdown and moves to the check-out.
  void finish() {
    if (state.phase != FocusPhase.running && state.phase != FocusPhase.paused) {
      return;
    }
    _ticker?.cancel();
    final now = _now();
    final focused = state.copyWith(now: now).focused;
    final capped = focused > state.planned ? state.planned : focused;
    state = state.copyWith(
      phase: FocusPhase.checkout,
      focusedBefore: capped,
      runningSince: () => null,
      now: now,
    );
  }

  /// Throws the session away without saving.
  void cancel() {
    _ticker?.cancel();
    state = FocusState(plannedMinutes: state.plannedMinutes, now: _now());
  }

  /// Saves the session and gives XP. [recallNotes] is what the user wrote
  /// from memory; [selfRating] is 1 to 5, or `null`.
  Future<void> saveCheckout({String? recallNotes, int? selfRating}) async {
    if (state.phase != FocusPhase.checkout) return;
    final notes = recallNotes?.trim();
    final session = await ref
        .read(studyRepositoryProvider)
        .saveSession(
          subjectId: subjectId,
          plannedMinutes: state.plannedMinutes,
          focusedMinutes: state.focusedMinutes,
          startedAt: state.startedAt!,
          endedAt: _now(),
          recallNotes: (notes == null || notes.isEmpty) ? null : notes,
          selfRating: selfRating,
        );

    final progression = ref.read(progressionServiceProvider);
    final sessionId = 'study-${session.id}';
    final focusClaim = XpRules.focusSession(
      sessionId: sessionId,
      minutes: session.focusedMinutes,
    );
    final focusOutcome = await progression.award(focusClaim);

    // The self-test pays only for a real attempt on a session that counted,
    // so short sessions cannot be used to farm self-test XP.
    AwardOutcome? testOutcome;
    var testXp = 0;
    if (focusOutcome == AwardOutcome.awarded &&
        notes != null &&
        notes.length >= XpRules.minReflectionLength) {
      final claim = XpRules.selfTest(sessionId: sessionId);
      testOutcome = await progression.award(claim);
      if (testOutcome == AwardOutcome.awarded) testXp = claim.amount;
    }

    state = state.copyWith(
      phase: FocusPhase.done,
      result: FocusResult(
        focusedMinutes: session.focusedMinutes,
        focusOutcome: focusOutcome,
        focusXp: focusOutcome == AwardOutcome.awarded ? focusClaim!.amount : 0,
        selfTestOutcome: testOutcome,
        selfTestXp: testXp,
      ),
    );
  }

  void _startTicking() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(now: _now());
      if (state.remaining == Duration.zero) finish();
    });
  }
}

final focusControllerProvider = NotifierProvider.autoDispose
    .family<FocusController, FocusState, int>(FocusController.new);
