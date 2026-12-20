import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../knowledge/presentation/knowledge_widgets.dart'
    show contentLanguage;
import '../../progression/domain/progression.dart';
import '../application/workout_controller.dart';
import '../application/workout_providers.dart';
import '../domain/workout.dart';

/// One workout, from the plan overview to the XP.
///
/// Like the focus screen, it only draws what [WorkoutController] says.
class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key, required this.templateId});

  final String templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final planAsync = ref.watch(workoutTemplateProvider(templateId));
    final plan = planAsync.value;
    final state = ref.watch(workoutControllerProvider(templateId));
    final controller = ref.read(workoutControllerProvider(templateId).notifier);
    final lang = contentLanguage(context);
    final inProgress =
        state.phase == WorkoutPhase.exercise ||
        state.phase == WorkoutPhase.rest ||
        state.phase == WorkoutPhase.summary;

    final Widget body;
    if (plan == null) {
      body = Center(
        child: planAsync.isLoading
            ? const CircularProgressIndicator()
            : Text(l10n.cardNotFound),
      );
    } else {
      body = switch (state.phase) {
        WorkoutPhase.overview => _Overview(plan: plan, controller: controller),
        WorkoutPhase.exercise => _Exercise(
          plan: plan,
          state: state,
          controller: controller,
        ),
        WorkoutPhase.rest => _Rest(
          plan: plan,
          state: state,
          controller: controller,
        ),
        WorkoutPhase.summary => _Summary(
          plan: plan,
          state: state,
          controller: controller,
        ),
        WorkoutPhase.done => _Done(result: state.result!),
      };
    }

    return PopScope(
      canPop: !inProgress,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmLeave(context) && context.mounted) context.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(plan?.title.of(lang) ?? ''),
          automaticallyImplyLeading: state.phase != WorkoutPhase.done,
        ),
        body: SafeArea(child: body),
      ),
    );
  }
}

Future<bool> _confirmLeave(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.leaveWorkoutTitle),
      content: Text(l10n.leaveWorkoutBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.keepGoing),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          child: Text(l10n.leave),
        ),
      ],
    ),
  );
  return answer ?? false;
}

String _target(AppLocalizations l10n, WorkoutItem item) => item.reps != null
    ? l10n.repsTarget(item.reps!)
    : l10n.secondsTarget(item.seconds ?? 0);

/// A scrolling page with the main buttons fixed at the bottom.
class _Page extends StatelessWidget {
  const _Page({required this.children, required this.buttons});

  final List<Widget> children;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: children,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: buttons),
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.plan, required this.controller});

  final WorkoutTemplate plan;
  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    return _Page(
      buttons: [
        PrimaryButton(label: l10n.startWorkout, onPressed: controller.start),
      ],
      children: [
        Text(plan.summary.of(lang), style: text.bodyLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${l10n.workoutMinutes(plan.minutes)} · ${l10n.workoutSets(plan.totalSets)}',
          style: text.labelMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        NoticeCard(
          text: l10n.workoutSafety,
          color: context.colors.discipline,
          icon: Icons.health_and_safety_outlined,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final item in plan.items)
          Card(
            child: ExpansionTile(
              shape: const Border(),
              title: Text(item.exercise.name.of(lang)),
              subtitle: Text('${item.sets} × ${_target(l10n, item)}'),
              childrenPadding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(item.exercise.steps.of(lang))],
            ),
          ),
      ],
    );
  }
}

class _Exercise extends StatelessWidget {
  const _Exercise({
    required this.plan,
    required this.state,
    required this.controller,
  });

  final WorkoutTemplate plan;
  final WorkoutState state;
  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final item = plan.items[state.itemIndex];
    return _Page(
      buttons: [
        PrimaryButton(
          label: l10n.setDone,
          onPressed: () => controller.completeSet(plan),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => controller.skipExercise(plan),
                child: Text(l10n.skipExercise),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: controller.stop,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                child: Text(l10n.stopWorkout),
              ),
            ),
          ],
        ),
      ],
      children: [
        LinearProgressIndicator(
          value: state.setsDone / plan.totalSets,
          minHeight: 6,
          color: context.colors.fitness,
          backgroundColor: context.colors.surfaceRaised,
          borderRadius: BorderRadius.circular(3),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.exerciseOf(state.itemIndex + 1, plan.items.length),
          style: text.labelLarge?.copyWith(color: context.colors.textSecondary),
        ),
        Text(item.exercise.name.of(lang), style: text.headlineMedium),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Text(
            _target(l10n, item),
            style: text.displaySmall?.copyWith(color: context.colors.fitness),
          ),
        ),
        Center(
          child: Text(
            l10n.setOf(state.setIndex + 1, item.sets),
            style: text.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          item.exercise.steps.of(lang),
          style: text.bodyLarge?.copyWith(height: 1.5),
        ),
        if (item.exercise.safety != null) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(
            text: item.exercise.safety!.of(lang),
            color: context.colors.discipline,
            icon: Icons.health_and_safety_outlined,
          ),
        ],
      ],
    );
  }
}

class _Rest extends StatelessWidget {
  const _Rest({
    required this.plan,
    required this.state,
    required this.controller,
  });

  final WorkoutTemplate plan;
  final WorkoutState state;
  final WorkoutController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final next = plan.items[state.itemIndex];
    final seconds = state.restLeft.inSeconds;
    final mm = (seconds ~/ 60).toString();
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return _Page(
      buttons: [
        PrimaryButton(label: l10n.restSkip, onPressed: controller.skipRest),
        const SizedBox(height: AppSpacing.xs),
        TextButton(
          onPressed: controller.stop,
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          child: Text(l10n.stopWorkout),
        ),
      ],
      children: [
        const SizedBox(height: AppSpacing.xl),
        Center(child: Text(l10n.restTitle, style: text.headlineSmall)),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Text(
            '$mm:$ss',
            style: text.displayLarge?.copyWith(color: context.colors.study),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Text(
            l10n.nextUp(next.exercise.name.of(lang)),
            style: text.titleMedium,
          ),
        ),
        Center(
          child: Text(
            '${l10n.setOf(state.setIndex + 1, next.sets)} · ${_target(l10n, next)}',
            style: text.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatefulWidget {
  const _Summary({
    required this.plan,
    required this.state,
    required this.controller,
  });

  final WorkoutTemplate plan;
  final WorkoutState state;
  final WorkoutController controller;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  final _notes = TextEditingController();
  double _effort = 5;
  bool _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return _Page(
      buttons: [
        PrimaryButton(
          label: l10n.saveWorkout,
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  await widget.controller.save(
                    widget.plan,
                    effort: _effort.round(),
                    notes: _notes.text,
                  );
                },
        ),
      ],
      children: [
        Text(l10n.summaryTitle, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.setsDoneLine(widget.state.setsDone, widget.plan.totalSets),
          style: text.titleMedium?.copyWith(color: context.colors.fitness),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.effortLabel(_effort.round()), style: text.titleMedium),
        Slider(
          value: _effort,
          min: 1,
          max: 10,
          divisions: 9,
          label: '${_effort.round()}',
          onChanged: (v) => setState(() => _effort = v),
        ),
        Text(l10n.effortHint, style: text.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          maxLength: 500,
          decoration: InputDecoration(
            labelText: l10n.notesHint,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.result});

  final WorkoutResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final note = switch (result.outcome) {
      AwardOutcome.awarded => null,
      AwardOutcome.dailyLimitReached ||
      AwardOutcome.alreadyRewarded => l10n.xpWorkoutLimit,
      AwardOutcome.notEligible => l10n.xpWorkoutTooShort,
    };
    return _Page(
      buttons: [
        PrimaryButton(label: l10n.backToTrain, onPressed: () => context.pop()),
      ],
      children: [
        const SizedBox(height: AppSpacing.xl),
        Icon(Icons.task_alt, size: 64, color: context.colors.fitness),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.workoutSaved,
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.xpGained(result.xp),
          textAlign: TextAlign.center,
          style: text.displaySmall?.copyWith(color: context.colors.study),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.setsDoneLine(result.setsDone, result.setsPlanned),
          textAlign: TextAlign.center,
        ),
        if (result.xp > 0)
          Text(l10n.xpWorkoutLine(result.xp), textAlign: TextAlign.center),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(text: note, color: context.colors.discipline),
        ],
      ],
    );
  }
}
