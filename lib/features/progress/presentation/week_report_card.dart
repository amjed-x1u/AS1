import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/progress_providers.dart';

/// "This week": five numbers next to last week's, with a small arrow where
/// this week is higher. A lower number gets no red or warning, because a
/// lighter week (rest, exams, illness) is normal.
class WeekReportCard extends ConsumerWidget {
  const WeekReportCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final report = ref.watch(weekReportProvider);
    final now = report.thisWeek, before = report.lastWeek;
    final colors = context.colors;

    final rows = <(IconData, Color, String, int, int)>[
      (Icons.bolt, colors.discipline, l10n.weekXp, now.xp, before.xp),
      (
        Icons.timer_outlined,
        colors.study,
        l10n.weekFocus,
        now.focusMinutes,
        before.focusMinutes,
      ),
      (
        Icons.fitness_center,
        colors.fitness,
        l10n.weekWorkouts,
        now.workouts,
        before.workouts,
      ),
      (
        Icons.lightbulb_outline,
        colors.mind,
        l10n.weekCards,
        now.cards,
        before.cards,
      ),
      (
        Icons.event_available,
        colors.discipline,
        l10n.weekActiveDays,
        now.activeDays,
        before.activeDays,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.weekReportTitle, style: text.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.weekReportNote, style: text.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                for (final (icon, color, label, value, last) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: color, size: 22),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: text.bodyLarge),
                              Text(
                                l10n.weekLastWeek('$last'),
                                style: text.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (value > last)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: AppSpacing.xs,
                            ),
                            child: Icon(
                              Icons.arrow_upward,
                              size: 18,
                              color: colors.fitness,
                              semanticLabel: l10n.weekMore,
                            ),
                          ),
                        Text('$value', style: text.titleLarge),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
