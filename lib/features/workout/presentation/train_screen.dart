import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/tab_page.dart';
import '../../knowledge/presentation/knowledge_widgets.dart'
    show contentLanguage;
import '../../onboarding/application/profile_controller.dart';
import '../../onboarding/presentation/profile_labels.dart';
import '../application/workout_providers.dart';
import '../domain/workout.dart';

/// The Train tab: this week's workouts, a suggested plan for the user's
/// level and equipment, and every other plan that fits them.
class TrainScreen extends ConsumerStatefulWidget {
  const TrainScreen({super.key});

  @override
  ConsumerState<TrainScreen> createState() => _TrainScreenState();
}

class _TrainScreenState extends ConsumerState<TrainScreen> {
  PlanFilter _filter = PlanFilter.all;

  String _filterLabel(AppLocalizations l10n, PlanFilter f) => switch (f) {
    PlanFilter.all => l10n.planFilterAll,
    PlanFilter.short => l10n.planFilterShort,
    PlanFilter.strength => l10n.planFilterStrength,
    PlanFilter.cardio => l10n.planFilterCardio,
    PlanFilter.gentle => l10n.planFilterGentle,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final restricted =
        ref.watch(profileControllerProvider).value?.exerciseRestricted ?? false;
    final suggested = ref.watch(suggestedWorkoutProvider);
    final plans = ref.watch(availableWorkoutsProvider);
    // The suggested plan is already shown above the list.
    final shown = [
      for (final p in plans)
        if (p.id != suggested?.id && _filter.matches(p)) p,
    ];
    final week = ref.watch(weekWorkoutsProvider).value ?? const [];
    final now = ref.watch(nowProvider);
    final doneToday = week.any(
      (w) =>
          w.counts &&
          w.startedAt.year == now.year &&
          w.startedAt.month == now.month &&
          w.startedAt.day == now.day,
    );

    return TabPage(
      title: l10n.tabTrain,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(
                    doneToday ? Icons.task_alt : Icons.fitness_center,
                    color: context.colors.fitness,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.trainWeek(week.where((w) => w.counts).length),
                          style: text.titleMedium,
                        ),
                        Text(
                          doneToday ? l10n.trainTodayDone : l10n.trainXpNote,
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.pastWorkouts,
                    icon: const Icon(Icons.history),
                    onPressed: () => context.push(AppRoutes.workoutHistory),
                  ),
                ],
              ),
            ),
          ),
          if (restricted) ...[
            const SizedBox(height: AppSpacing.md),
            NoticeCard(
              text: l10n.trainRestricted,
              color: context.colors.discipline,
              icon: Icons.health_and_safety_outlined,
            ),
          ],
          if (suggested != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.trainSuggested, style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            _PlanTile(plan: suggested, highlighted: true),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.trainAllPlans, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (plans.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final f in PlanFilter.values)
                  ChoiceChip(
                    label: Text(_filterLabel(l10n, f)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (plans.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(l10n.trainNoPlans, textAlign: TextAlign.center),
            )
          else if (shown.isEmpty && _filter != PlanFilter.all)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(l10n.trainNoMatch, textAlign: TextAlign.center),
            ),
          for (final plan in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _PlanTile(plan: plan),
            ),
        ],
      ),
    );
  }
}

class _PlanTile extends ConsumerWidget {
  const _PlanTile({required this.plan, this.highlighted = false});

  final WorkoutTemplate plan;
  final bool highlighted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final lastDone = ref.watch(planLastDoneProvider).value?[plan.id];
    final now = ref.watch(nowProvider);
    final color = plan.cardio ? context.colors.study : context.colors.fitness;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              side: BorderSide(color: context.colors.fitness),
            )
          : null,
      child: InkWell(
        onTap: () => context.push(AppRoutes.workout(plan.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  plan.cardio ? Icons.directions_run : Icons.fitness_center,
                  color: color,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title.of(lang), style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(plan.summary.of(lang), style: text.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      [
                        plan.level.label(l10n),
                        l10n.workoutMinutes(plan.minutes),
                        l10n.workoutSets(plan.totalSets),
                        if (plan.gentle) l10n.gentleLabel,
                      ].join(' · '),
                      style: text.labelMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    if (lastDone != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.history,
                            size: 14,
                            color: context.colors.fitness,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            l10n.planLastDone(calendarDaysAgo(lastDone, now)),
                            style: text.labelMedium?.copyWith(
                              color: context.colors.fitness,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
