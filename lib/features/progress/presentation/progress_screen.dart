import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tab_page.dart';
import '../../goals/presentation/goal_widgets.dart';
import '../../checkin/presentation/check_in_widgets.dart';
import '../../achievements/presentation/achievement_widgets.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../application/progress_providers.dart';
import 'activity_calendar.dart';
import 'history_widgets.dart';
import 'week_report_card.dart';

/// The Progress tab: level, this week, XP over time, all-time totals, attributes,
/// recent activity and how XP works.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final summary =
        ref.watch(progressionSummaryProvider).value ?? ProgressionSummary.empty;
    final history = ref.watch(xpHistoryProvider(_days));
    final totals = ref.watch(totalsProvider);
    final recent = ref.watch(recentActivityProvider);
    final periodXp = history.fold(0, (sum, d) => sum + d.xp);

    Widget pair(Widget a, Widget b) => Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: b),
      ],
    );

    return TabPage(
      title: l10n.tabProgress,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          LevelCard(level: summary.level),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.activeDays(summary.activeDays), style: text.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          const WeekReportCard(),
          const SizedBox(height: AppSpacing.lg),
          const WeeklyGoalsCard(),
          const SizedBox(height: AppSpacing.lg),
          const ActivityCalendar(),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: Text(l10n.historyTitle, style: text.titleMedium)),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: 7, label: Text(l10n.range7)),
                  ButtonSegment(value: 30, label: Text(l10n.range30)),
                ],
                selected: {_days},
                onSelectionChanged: (s) => setState(() => _days = s.first),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.historyTotal(periodXp),
                    style: text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  XpBarChart(days: history),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.totalsTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          pair(
            TotalTile(
              value: l10n.workoutMinutes(totals.focusMinutes),
              label: l10n.totalFocus,
              icon: Icons.timer_outlined,
              color: context.colors.study,
            ),
            TotalTile(
              value: '${totals.focusSessions}',
              label: l10n.totalSessions,
              icon: Icons.menu_book_outlined,
              color: context.colors.study,
            ),
          ),
          pair(
            TotalTile(
              value: '${totals.workouts}',
              label: l10n.totalWorkouts,
              icon: Icons.fitness_center,
              color: context.colors.fitness,
            ),
            TotalTile(
              value: '${totals.cardsLearned}',
              label: l10n.totalCardsLearned,
              icon: Icons.lightbulb_outline,
              color: context.colors.mind,
            ),
          ),
          pair(
            TotalTile(
              value: '${totals.cardsMastered}',
              label: l10n.totalCardsMastered,
              icon: Icons.workspace_premium_outlined,
              color: context.colors.mind,
            ),
            TotalTile(
              value: '${summary.activeDays}',
              label: l10n.totalActiveDays,
              icon: Icons.event_available,
              color: context.colors.discipline,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const AchievementGrid(),
          const SizedBox(height: AppSpacing.lg),
          const CheckInWeekCard(),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.attributesTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          AttributeList(scores: summary.attributes),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.recentTitle, style: text.titleMedium),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(l10n.recentEmpty, style: text.bodyMedium),
            ),
          for (final e in recent) ActivityTile(event: e),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.xpHowTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final line in [l10n.xpHow1, l10n.xpHow2, l10n.xpHow3])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_outline, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(line, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
