import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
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
class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final restricted =
        ref.watch(profileControllerProvider).value?.exerciseRestricted ?? false;
    final suggested = ref.watch(suggestedWorkoutProvider);
    final plans = ref.watch(availableWorkoutsProvider);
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
                    color: AppColors.fitness,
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
                ],
              ),
            ),
          ),
          if (restricted) ...[
            const SizedBox(height: AppSpacing.md),
            NoticeCard(
              text: l10n.trainRestricted,
              color: AppColors.discipline,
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
          if (plans.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(l10n.trainNoPlans, textAlign: TextAlign.center),
            ),
          for (final plan in plans)
            if (plan.id != suggested?.id)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PlanTile(plan: plan),
              ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan, this.highlighted = false});

  final WorkoutTemplate plan;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final color = plan.cardio ? AppColors.study : AppColors.fitness;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              side: const BorderSide(color: AppColors.fitness),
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
                        color: AppColors.textSecondary,
                      ),
                    ),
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
