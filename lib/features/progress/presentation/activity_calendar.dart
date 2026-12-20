import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../domain/history.dart';

/// The last 5 weeks as a grid of days, darker on days with more XP.
///
/// It shows effort over time without counting a "streak", so a missed day
/// is just one empty square.
class ActivityCalendar extends ConsumerWidget {
  const ActivityCalendar({super.key});

  static Color shade(BuildContext context, int level) => switch (level) {
    0 => context.colors.surfaceRaised,
    1 => context.colors.fitness.withValues(alpha: 0.35),
    2 => context.colors.fitness.withValues(alpha: 0.65),
    _ => context.colors.fitness,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = MaterialLocalizations.of(context);
    final now = ref.watch(nowProvider);
    final events = ref.watch(xpEventsProvider).value ?? const [];
    final first = locale.firstDayOfWeekIndex;
    final grid = History.calendar(events, now, firstDayOfWeek: first);
    final days = [for (final row in grid) ...row.whereType<DayXp>()];
    final active = days.where((d) => d.xp > 0).length;
    final today = DateTime(now.year, now.month, now.day);

    Widget square(DayXp? day) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AspectRatio(
          aspectRatio: 1,
          child: day == null
              ? const SizedBox()
              : Container(
                  decoration: BoxDecoration(
                    color: shade(context, History.level(day.xp)),
                    borderRadius: BorderRadius.circular(4),
                    border: day.day == today
                        ? Border.all(
                            color: context.colors.textPrimary,
                            width: 1.5,
                          )
                        : null,
                  ),
                ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.calendarTitle, style: text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Semantics(
              label: l10n.calendarSemantics(active, days.length),
              excludeSemantics: true,
              // Kept narrow so the squares stay small on wide screens.
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 7; i++)
                            Expanded(
                              child: Text(
                                locale.narrowWeekdays[(first + i) % 7],
                                textAlign: TextAlign.center,
                                style: text.labelSmall?.copyWith(
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      for (final row in grid)
                        Row(children: [for (final d in row) square(d)]),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(l10n.calendarLess, style: text.labelSmall),
                          for (var level = 0; level <= 3; level++)
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                color: shade(context, level),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          Text(l10n.calendarMore, style: text.labelSmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
