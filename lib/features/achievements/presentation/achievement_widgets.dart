import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/achievement_providers.dart';
import '../domain/achievement.dart';

extension AchievementLook on Achievement {
  String title(AppLocalizations l10n) => switch (this) {
    Achievement.firstCard => l10n.achFirstCard,
    Achievement.fiveCards => l10n.achFiveCards,
    Achievement.firstMastery => l10n.achFirstMastery,
    Achievement.firstFocus => l10n.achFirstFocus,
    Achievement.tenFocus => l10n.achTenFocus,
    Achievement.fiveSelfTests => l10n.achFiveSelfTests,
    Achievement.firstWorkout => l10n.achFirstWorkout,
    Achievement.tenWorkouts => l10n.achTenWorkouts,
    Achievement.fiveReviews => l10n.achFiveReviews,
    Achievement.allQuestsInADay => l10n.achAllQuests,
    Achievement.sevenActiveDays => l10n.achSevenDays,
    Achievement.levelThree => l10n.achLevelThree,
  };

  String hint(AppLocalizations l10n) => switch (this) {
    Achievement.firstCard => l10n.achFirstCardHint,
    Achievement.fiveCards => l10n.achFiveCardsHint,
    Achievement.firstMastery => l10n.achFirstMasteryHint,
    Achievement.firstFocus => l10n.achFirstFocusHint,
    Achievement.tenFocus => l10n.achTenFocusHint,
    Achievement.fiveSelfTests => l10n.achFiveSelfTestsHint,
    Achievement.firstWorkout => l10n.achFirstWorkoutHint,
    Achievement.tenWorkouts => l10n.achTenWorkoutsHint,
    Achievement.fiveReviews => l10n.achFiveReviewsHint,
    Achievement.allQuestsInADay => l10n.achAllQuestsHint,
    Achievement.sevenActiveDays => l10n.achSevenDaysHint,
    Achievement.levelThree => l10n.achLevelThreeHint,
  };

  IconData get icon => switch (this) {
    Achievement.firstCard => Icons.lightbulb_outline,
    Achievement.fiveCards => Icons.auto_stories_outlined,
    Achievement.firstMastery => Icons.workspace_premium_outlined,
    Achievement.firstFocus => Icons.timer_outlined,
    Achievement.tenFocus => Icons.psychology_outlined,
    Achievement.fiveSelfTests => Icons.edit_note,
    Achievement.firstWorkout => Icons.fitness_center,
    Achievement.tenWorkouts => Icons.sports_gymnastics,
    Achievement.fiveReviews => Icons.event_repeat,
    Achievement.allQuestsInADay => Icons.emoji_events_outlined,
    Achievement.sevenActiveDays => Icons.calendar_month_outlined,
    Achievement.levelThree => Icons.trending_up,
  };
}

/// The achievements section of the Progress tab.
class AchievementGrid extends ConsumerWidget {
  const AchievementGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final all = ref.watch(achievementsProvider) ?? const [];
    final unlocked = all.where((a) => a.unlocked).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.achievementsTitle, style: text.titleMedium),
            ),
            Text(
              l10n.achievementsCount(unlocked, all.length),
              style: text.labelMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Unlocked first, then the closest to unlocking.
        for (final a
            in [...all]..sort((x, y) {
              if (x.unlocked != y.unlocked) return x.unlocked ? -1 : 1;
              return y.fraction.compareTo(x.fraction);
            }))
          _AchievementTile(progress: a),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.progress});

  final AchievementProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final a = progress.achievement;
    final color = progress.unlocked
        ? context.colors.discipline
        : context.colors.textSecondary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(a.icon, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.title(l10n),
                    style: text.titleSmall?.copyWith(
                      color: progress.unlocked
                          ? context.colors.textPrimary
                          : context.colors.textSecondary,
                    ),
                  ),
                  Text(a.hint(l10n), style: text.bodySmall),
                  if (!progress.unlocked) ...[
                    const SizedBox(height: AppSpacing.xs),
                    LinearProgressIndicator(
                      value: progress.fraction,
                      minHeight: 4,
                      color: context.colors.discipline,
                      backgroundColor: context.colors.surfaceRaised,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            progress.unlocked
                ? Icon(Icons.check_circle, color: context.colors.discipline)
                : Text(
                    '${progress.current > progress.target ? progress.target : progress.current}/${progress.target}',
                    style: text.labelMedium,
                  ),
          ],
        ),
      ),
    );
  }
}

/// Shows a short message whenever an achievement unlocks, wherever the
/// user is in the app.
class AchievementListener extends ConsumerWidget {
  const AchievementListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(achievementsProvider, (previous, next) {
      if (previous == null || next == null) return;
      final before = {
        for (final a in previous)
          if (a.unlocked) a.achievement,
      };
      final l10n = AppLocalizations.of(context);
      final unlocked = [
        for (final a in next)
          if (a.unlocked && !before.contains(a.achievement)) a,
      ];
      // Normal use unlocks one or two at a time. Many at once means a backup
      // was restored, and a pile of messages would only be noise.
      if (unlocked.length > 3) return;
      for (final a in unlocked) {
        final height = MediaQuery.sizeOf(context).height;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            // Shown near the top, so it never covers the main button at
            // the bottom of a screen.
            behavior: SnackBarBehavior.floating,
            dismissDirection: DismissDirection.up,
            margin: EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              (height - 160).clamp(AppSpacing.md, double.infinity),
            ),
            content: Row(
              children: [
                Icon(Icons.emoji_events, color: context.colors.discipline),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.achievementUnlocked(a.achievement.title(l10n)),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    });
    return child;
  }
}
