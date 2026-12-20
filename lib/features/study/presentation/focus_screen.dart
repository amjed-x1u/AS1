import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../progression/domain/progression.dart';
import '../application/focus_controller.dart';
import '../application/study_providers.dart';
import '../domain/study.dart';

/// One focus session for one subject, from choosing the length to the XP.
///
/// The screen only draws what [FocusController] says. All timing and saving
/// logic lives in the controller, where it can be tested without a screen.
class FocusScreen extends ConsumerWidget {
  const FocusScreen({super.key, required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(focusControllerProvider(subjectId));
    final controller = ref.read(focusControllerProvider(subjectId).notifier);
    final subject = (ref.watch(subjectsProvider).value ?? const <Subject>[])
        .where((s) => s.id == subjectId)
        .firstOrNull;
    final inProgress =
        state.phase == FocusPhase.running ||
        state.phase == FocusPhase.paused ||
        state.phase == FocusPhase.checkout;

    final body = switch (state.phase) {
      FocusPhase.setup => _Setup(state: state, controller: controller),
      FocusPhase.running ||
      FocusPhase.paused => _Countdown(state: state, controller: controller),
      FocusPhase.checkout => _Checkout(state: state, controller: controller),
      FocusPhase.done => _Done(result: state.result!, controller: controller),
    };

    return PopScope(
      // Leaving in the middle of a session asks first.
      canPop: !inProgress,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmCancel(context) && context.mounted) {
          controller.cancel();
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(subject?.name ?? ''),
          // After saving, "Back to Study" is the way out.
          automaticallyImplyLeading: state.phase != FocusPhase.done,
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}

Future<bool> _confirmCancel(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.cancelSessionTitle),
      content: Text(l10n.cancelSessionBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.keepGoing),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          child: Text(l10n.cancelSession),
        ),
      ],
    ),
  );
  return answer ?? false;
}

class _Setup extends StatelessWidget {
  const _Setup({required this.state, required this.controller});

  final FocusState state;
  final FocusController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.focusLengthTitle, style: text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<int>(
            segments: [
              for (final m in focusLengths)
                ButtonSegment(value: m, label: Text(l10n.minutesShort(m))),
            ],
            selected: {state.plannedMinutes},
            onSelectionChanged: (s) => controller.setLength(s.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          NoticeCard(
            text: l10n.focusTip,
            color: context.colors.mind,
            icon: Icons.phonelink_erase_outlined,
          ),
          const Spacer(),
          PrimaryButton(label: l10n.start, onPressed: controller.start),
        ],
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.state, required this.controller});

  final FocusState state;
  final FocusController controller;

  static String _clock(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final paused = state.phase == FocusPhase.paused;
    final progress =
        state.focused.inMilliseconds / state.planned.inMilliseconds;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress.clamp(0, 1),
                  strokeWidth: 10,
                  color: paused
                      ? context.colors.textSecondary
                      : context.colors.study,
                  backgroundColor: context.colors.surfaceRaised,
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _clock(state.remaining),
                        // Digits always read left to right, even in Arabic.
                        textDirection: TextDirection.ltr,
                        style: text.displayMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (paused)
                        Text(l10n.pausedLabel, style: text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: controller.finish,
                    child: Text(l10n.finishEarly),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: paused ? controller.resume : controller.pause,
                    child: Text(paused ? l10n.resume : l10n.pause),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () async {
              if (await _confirmCancel(context) && context.mounted) {
                controller.cancel();
                context.pop();
              }
            },
            child: Text(l10n.cancelSession),
          ),
        ],
      ),
    );
  }
}

class _Checkout extends StatefulWidget {
  const _Checkout({required this.state, required this.controller});

  final FocusState state;
  final FocusController controller;

  @override
  State<_Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<_Checkout> {
  late final _notes = TextEditingController(text: widget.controller.draftNotes);
  late int? _rating = widget.controller.draftRating;
  bool _saving = false;
  Timer? _draftTimer;

  @override
  void dispose() {
    // Typing that has not been saved yet.
    if (_draftTimer?.isActive ?? false) _keepDraft();
    _draftTimer?.cancel();
    _notes.dispose();
    super.dispose();
  }

  /// Saves the notes and rating typed so far.
  void _keepDraft() =>
      widget.controller.saveDraft(notes: _notes.text, rating: _rating);

  /// Saves the notes a moment after typing stops, not on every key.
  void _onNotesChanged(String _) {
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), _keepDraft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(l10n.checkoutTitle, style: text.headlineMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.checkoutFocused(widget.state.focusedMinutes),
                style: text.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.recallPrompt, style: text.bodyLarge),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _notes,
                onChanged: _onNotesChanged,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.recallWhy, style: text.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.ratingPrompt, style: text.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (var r = 1; r <= 5; r++)
                    ChoiceChip(
                      label: Text('$r'),
                      selected: _rating == r,
                      onSelected: (_) {
                        setState(() => _rating = r);
                        _keepDraft();
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Text(l10n.ratingLow, style: text.bodyMedium),
                  const Spacer(),
                  Text(l10n.ratingHigh, style: text.bodyMedium),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: PrimaryButton(
            label: l10n.saveSession,
            onPressed: _saving
                ? null
                : () async {
                    _draftTimer?.cancel();
                    setState(() => _saving = true);
                    await widget.controller.saveCheckout(
                      recallNotes: _notes.text,
                      selfRating: _rating,
                    );
                  },
          ),
        ),
      ],
    );
  }
}

class _Done extends StatefulWidget {
  const _Done({required this.result, required this.controller});

  final FocusResult result;
  final FocusController controller;

  @override
  State<_Done> createState() => _DoneState();
}

class _DoneState extends State<_Done> {
  bool _onBreak = false;

  FocusResult get result => widget.result;

  @override
  Widget build(BuildContext context) {
    if (_onBreak) {
      return _Break(onNextSession: widget.controller.cancel);
    }
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final notes = <String>[
      if (result.focusOutcome == AwardOutcome.notEligible) l10n.xpTooShort,
      if (result.focusOutcome == AwardOutcome.dailyLimitReached)
        l10n.xpDailyLimit,
      if (result.focusOutcome == AwardOutcome.awarded &&
          result.selfTestOutcome == null)
        l10n.xpNoSelfTest,
    ];

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Icon(Icons.check_circle, size: 64, color: context.colors.fitness),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.doneTitle,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.xpGained(result.totalXp),
            textAlign: TextAlign.center,
            style: text.displaySmall?.copyWith(color: context.colors.study),
          ),
          const SizedBox(height: AppSpacing.md),
          if (result.focusXp > 0)
            Text(
              l10n.xpFocusLine(result.focusXp),
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
          if (result.selfTestXp > 0)
            Text(
              l10n.xpSelfTestLine(result.selfTestXp),
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            ),
          for (final note in notes) ...[
            const SizedBox(height: AppSpacing.md),
            NoticeCard(text: note, color: context.colors.discipline),
          ],
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => setState(() => _onBreak = true),
            icon: const Icon(Icons.coffee_outlined),
            label: Text(l10n.breakStart(_Break.length.inMinutes)),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: l10n.backToStudy,
            // Always the Study tab, even when the session was opened from
            // Today.
            onPressed: () => context.go(AppRoutes.study),
          ),
        ],
      ),
    );
  }
}

/// A short break between sessions: a countdown and a tip, then one tap to
/// start the next session. Breaks give no XP.
/// The short no-equipment plan offered during a study break.
const breakPlanId = 'study_break';

class _Break extends ConsumerStatefulWidget {
  const _Break({required this.onNextSession});

  static const length = Duration(minutes: 5);

  final VoidCallback onNextSession;

  @override
  ConsumerState<_Break> createState() => _BreakState();
}

class _BreakState extends ConsumerState<_Break> {
  late final DateTime _start = ref.read(clockProvider)();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {});
      if (_remaining == Duration.zero) _ticker?.cancel();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration get _remaining {
    final left = _Break.length - ref.read(clockProvider)().difference(_start);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final left = _remaining;
    final over = left == Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(left.inMinutes)}:${two(left.inSeconds % 60)}';
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Icon(Icons.coffee_outlined, size: 56, color: context.colors.mind),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.breakTitle,
            textAlign: TextAlign.center,
            style: text.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            clock,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: text.displayMedium?.copyWith(
              color: over ? context.colors.fitness : context.colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          NoticeCard(
            text: over ? l10n.breakOver : l10n.breakTip,
            color: over ? context.colors.fitness : context.colors.mind,
            icon: over ? Icons.play_circle_outline : Icons.self_improvement,
          ),
          if (!over) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.workout(breakPlanId)),
              icon: const Icon(Icons.accessibility_new),
              label: Text(l10n.breakMoves),
            ),
          ],
          const Spacer(),
          PrimaryButton(
            label: l10n.nextSession,
            onPressed: widget.onNextSession,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go(AppRoutes.study),
            child: Text(l10n.backToStudy),
          ),
        ],
      ),
    );
  }
}
