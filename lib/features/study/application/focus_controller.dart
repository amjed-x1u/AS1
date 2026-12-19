import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/study_repository.dart';
import 'active_focus.dart';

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
/// subject, and it is thrown away when the focus screen closes. The open
/// session itself is kept in [activeFocusProvider], so it can be continued.
class FocusController extends Notifier<FocusState> {
  FocusController(this.subjectId);

  final int subjectId;
  Timer? _ticker;

  /// The check-out notes and rating typed so far, kept with the session.
  String _notes = '';
  int? _rating;

  /// The check-out notes saved before the app was closed.
  String get draftNotes => _notes;

  /// The check-out rating chosen before the app was closed.
  int? get draftRating => _rating;

  DateTime _now() => ref.read(clockProvider)();

  @override
  FocusState build() {
    ref.onDispose(() => _ticker?.cancel());
    // The saved session may still be loading from the database. Listening
    // (not just reading) keeps that going and tells us when it is known.
    ref.listen(activeFocusProvider, (_, next) {
      final saved = next.value;
      if (state.phase == FocusPhase.setup && saved?.subjectId == subjectId) {
        state = _restored(saved);
      }
    });
    return _restored(ref.read(activeFocusProvider).value);
  }

  /// The state for a saved session of this subject, or a fresh setup.
  FocusState _restored(ActiveFocus? saved) {
    final now = _now();
    if (saved == null || saved.subjectId != subjectId) {
      return FocusState(now: now);
    }
    _notes = saved.notes;
    _rating = saved.rating;
    final open = FocusState(
      phase: saved.atCheckout
          ? FocusPhase.checkout
          : saved.runningSince == null
          ? FocusPhase.paused
          : FocusPhase.running,
      plannedMinutes: saved.plannedMinutes,
      startedAt: saved.startedAt,
      focusedBefore: saved.focusedBefore,
      runningSince: saved.runningSince,
      now: now,
    );
    if (open.phase != FocusPhase.running) return open;
    // The countdown ended while the app was closed.
    if (open.remaining == Duration.zero) return _atCheckout(open);
    _startTicking();
    return open;
  }

  /// Saves the open session, so a closed or reloaded app can continue it.
  void _remember() => ref
      .read(activeFocusProvider.notifier)
      .save(
        ActiveFocus(
          subjectId: subjectId,
          plannedMinutes: state.plannedMinutes,
          startedAt: state.startedAt!,
          focusedBefore: state.focusedBefore,
          runningSince: state.runningSince,
          atCheckout: state.phase == FocusPhase.checkout,
          notes: _notes,
          rating: _rating,
        ),
      );

  /// Keeps what the user has typed at the check-out, in case the app is
  /// closed before they save.
  void saveDraft({required String notes, int? rating}) {
    if (!ref.mounted || state.phase != FocusPhase.checkout) return;
    if (notes == _notes && rating == _rating) return;
    _notes = notes;
    _rating = rating;
    _remember();
  }

  void _forget() => ref.read(activeFocusProvider.notifier).clear(subjectId);

  /// [open] stopped at its time so far, never past the planned length.
  static FocusState _atCheckout(FocusState open) => open.copyWith(
    phase: FocusPhase.checkout,
    focusedBefore: open.focused > open.planned ? open.planned : open.focused,
    runningSince: () => null,
  );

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
    _remember();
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
    _remember();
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
    _remember();
  }

  /// Stops the countdown and moves to the check-out.
  void finish() {
    if (state.phase != FocusPhase.running && state.phase != FocusPhase.paused) {
      return;
    }
    _ticker?.cancel();
    state = _atCheckout(state.copyWith(now: _now()));
    _remember();
  }

  /// Throws the session away without saving.
  void cancel() {
    _ticker?.cancel();
    state = FocusState(plannedMinutes: state.plannedMinutes, now: _now());
    _forget();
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
    // Forget it right away, so the same session cannot be saved twice.
    _forget();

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
