import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../knowledge/presentation/knowledge_widgets.dart'
    show contentLanguage;
import '../application/workout_providers.dart';
import '../domain/workout.dart';

/// Past workouts, newest first: the plan, when, how many sets, the effort
/// rating and any notes.
class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final workouts =
        ref.watch(recentWorkoutsProvider).value ?? const <WorkoutSession>[];
    final plans = {
      for (final p
          in ref.watch(workoutTemplatesProvider).value ??
              const <WorkoutTemplate>[])
        p.id: p,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pastWorkouts)),
      body: workouts.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                l10n.pastWorkoutsEmpty,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                for (final w in workouts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _WorkoutCard(workout: w, plan: plans[w.templateId]),
                  ),
              ],
            ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.workout, required this.plan});

  final WorkoutSession workout;

  /// `null` if the plan no longer exists in the app's content.
  final WorkoutTemplate? plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final when =
        '${material.formatMediumDate(workout.startedAt)} · '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(workout.startedAt))}';
    final notes = workout.notes?.trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  workout.counts ? Icons.task_alt : Icons.timelapse,
                  size: 18,
                  color: workout.counts
                      ? context.colors.fitness
                      : context.colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    plan?.title.of(lang) ?? workout.templateId,
                    style: text.titleSmall,
                  ),
                ),
                Text(
                  when,
                  style: text.labelMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                l10n.workoutSetsDone(workout.setsDone, workout.setsPlanned),
                if (workout.effort != null) l10n.effortLabel(workout.effort!),
              ].join(' · '),
              style: text.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(notes, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
