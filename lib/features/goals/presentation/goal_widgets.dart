import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../../onboarding/presentation/onboarding_layout.dart';
import '../application/goal_providers.dart';
import '../domain/weekly_goals.dart';

/// On Progress: the weekly goals with a bar each.
class WeeklyGoalsCard extends ConsumerWidget {
  const WeeklyGoalsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final progress = ref.watch(weeklyProgressProvider);
    if (progress == null) return const SizedBox.shrink();
    final goals = progress.goals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.goalsTitle, style: text.titleMedium)),
            TextButton(
              onPressed: () => showGoalsEditor(context, goals),
              child: Text(l10n.goalsEdit),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.goalsWindow} · '
                  '${l10n.goalsMet(progress.goalsMet, progress.goalsSet)}',
                  style: text.labelLarge?.copyWith(
                    color: context.colors.discipline,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _GoalRow(
                  icon: Icons.timer_outlined,
                  label: l10n.goalFocus,
                  done: progress.focusMinutes,
                  goal: goals.focusMinutes,
                  color: context.colors.mind,
                ),
                if (goals.workouts > 0)
                  _GoalRow(
                    icon: Icons.fitness_center,
                    label: l10n.goalWorkouts,
                    done: progress.workouts,
                    goal: goals.workouts,
                    color: context.colors.fitness,
                  ),
                _GoalRow(
                  icon: Icons.calendar_today_outlined,
                  label: l10n.goalActiveDays,
                  done: progress.activeDays,
                  goal: goals.activeDays,
                  color: context.colors.study,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.icon,
    required this.label,
    required this.done,
    required this.goal,
    required this.color,
  });

  final IconData icon;
  final String label;
  final int done;
  final int goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final met = done >= goal;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: text.bodyMedium)),
              if (met) ...[
                Icon(Icons.check_circle, size: 18, color: color),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(l10n.goalValue(done, goal), style: text.labelLarge),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: WeeklyProgress.fraction(done, goal),
              minHeight: 8,
              color: color,
              backgroundColor: context.colors.surfaceRaised,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showGoalsEditor(BuildContext context, WeeklyGoals goals) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => _GoalsEditor(goals: goals),
    );

class _GoalsEditor extends ConsumerStatefulWidget {
  const _GoalsEditor({required this.goals});

  final WeeklyGoals goals;

  @override
  ConsumerState<_GoalsEditor> createState() => _GoalsEditorState();
}

class _GoalsEditorState extends ConsumerState<_GoalsEditor> {
  late WeeklyGoals _goals = widget.goals;

  Widget _choices(
    String label,
    List<int> options,
    int selected,
    WeeklyGoals Function(int value) update,
  ) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final v in options)
              ChoiceChip(
                label: Text(v == 0 ? l10n.goalNone : '$v'),
                selected: v == selected,
                onSelected: (_) => setState(() => _goals = update(v)),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.goalsTitle, style: text.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.goalsNote,
              style: text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            _choices(
              l10n.goalFocus,
              WeeklyGoals.focusOptions,
              _goals.focusMinutes,
              (v) => _goals.copyWith(focusMinutes: v),
            ),
            _choices(
              l10n.goalWorkouts,
              WeeklyGoals.workoutOptions,
              _goals.workouts,
              (v) => _goals.copyWith(workouts: v),
            ),
            _choices(
              l10n.goalActiveDays,
              WeeklyGoals.activeDayOptions,
              _goals.activeDays,
              (v) => _goals.copyWith(activeDays: v),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.save,
              onPressed: () async {
                await ref.read(weeklyGoalsProvider.notifier).save(_goals);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
