import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../domain/history.dart';

/// A simple bar chart of XP per day, drawn with plain boxes.
///
/// No chart package is needed for bars, which keeps the app small. Screen
/// readers get one sentence that sums the chart up.
class XpBarChart extends StatelessWidget {
  const XpBarChart({super.key, required this.days});

  final List<DayXp> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = MaterialLocalizations.of(context);
    final most = days.fold(0, (m, d) => d.xp > m ? d.xp : m);
    final total = days.fold(0, (sum, d) => sum + d.xp);
    final showEvery = days.length <= 7 ? 1 : 7;

    return Semantics(
      label: l10n.chartSemantics(days.length, total),
      excludeSemantics: true,
      child: SizedBox(
        height: 160,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: days.length <= 7 ? 6 : 1.5,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (days.length <= 7 && days[i].xp > 0)
                        Text('${days[i].xp}', style: text.labelSmall),
                      const SizedBox(height: 2),
                      Container(
                        height: most == 0 ? 2 : 2 + 110 * days[i].xp / most,
                        decoration: BoxDecoration(
                          color: i == days.length - 1
                              ? context.colors.study
                              : context.colors.study.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SizedBox(
                        height: 16,
                        child: (days.length - 1 - i) % showEvery == 0
                            ? FittedBox(
                                child: Text(
                                  days.length <= 7
                                      ? locale.narrowWeekdays[days[i]
                                                .day
                                                .weekday %
                                            7]
                                      : '${days[i].day.day}',
                                  style: text.labelSmall?.copyWith(
                                    color: context.colors.textSecondary,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One number with its label, in a grid of totals.
class TotalTile extends StatelessWidget {
  const TotalTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: text.titleLarge),
                  Text(
                    label,
                    style: text.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension XpSourceLabel on XpSource {
  String label(AppLocalizations l10n) => switch (this) {
    XpSource.focusSession => l10n.activityFocus,
    XpSource.selfTest => l10n.activitySelfTest,
    XpSource.workout => l10n.activityWorkout,
    XpSource.cardAction => l10n.activityCardAction,
    XpSource.reflection => l10n.activityReflection,
    XpSource.cardReview => l10n.activityCardReview,
    XpSource.dailyQuest => l10n.activityQuest,
    XpSource.checkIn => l10n.activityCheckIn,
    XpSource.habit => l10n.activityHabit,
  };
}

class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.event});

  final XpEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = MaterialLocalizations.of(context);
    final time = event.createdAt.toLocal();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        event.attribute.icon,
        color: event.attribute.colorIn(context),
      ),
      title: Text(event.source.label(l10n)),
      subtitle: Text(
        '${locale.formatMediumDate(time)} · '
        '${locale.formatTimeOfDay(TimeOfDay.fromDateTime(time))}',
      ),
      trailing: Text(
        l10n.xpGained(event.amount),
        style: text.titleSmall?.copyWith(color: context.colors.study),
      ),
    );
  }
}
