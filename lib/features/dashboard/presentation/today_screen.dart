import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tab_page.dart';
import '../../checkin/presentation/check_in_widgets.dart';
import '../../habits/presentation/habit_widgets.dart';
import '../../knowledge/application/knowledge_providers.dart';
import '../../knowledge/presentation/knowledge_widgets.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../../quests/application/quest_providers.dart';
import '../../quests/presentation/quest_widgets.dart';
import '../../study/application/study_providers.dart';
import '../../study/presentation/resume_focus_card.dart';
import 'idea_card.dart';

/// The Today tab, the first screen users see: greeting, level, today's
/// numbers, due reviews, the idea of the day, habits and the three daily
/// quests.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = ref.watch(profileControllerProvider).value?.displayName;
    final summary =
        ref.watch(progressionSummaryProvider).value ?? ProgressionSummary.empty;
    final dueReviews = ref.watch(dueReviewsProvider);
    final quests = ref.watch(todayQuestsProvider);
    final todayXp = ref
        .watch(todayXpEventsProvider)
        .fold(0, (sum, e) => sum + e.amount);
    final focusMinutes = (ref.watch(todaySessionsProvider).value ?? const [])
        .fold(0, (sum, s) => sum + s.focusedMinutes);
    final questsDone = quests.where((q) => q.done).length;
    final allClaimed = quests.isNotEmpty && quests.every((q) => q.claimed);

    return TabPage(
      title: l10n.tabToday,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        children: [
          if (name != null)
            Text(l10n.greeting(name), style: text.headlineMedium),
          Text(
            l10n.motto,
            style: text.titleMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const ResumeFocusCard(),
          LevelCard(level: summary.level),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              _Stat(
                value: '$todayXp',
                label: l10n.statXpToday,
                color: context.colors.study,
              ),
              const SizedBox(width: AppSpacing.sm),
              _Stat(
                value: '$focusMinutes',
                label: l10n.statFocusMinutes,
                color: context.colors.mind,
              ),
              const SizedBox(width: AppSpacing.sm),
              _Stat(
                value: l10n.questsProgress(questsDone, quests.length),
                label: l10n.statQuests,
                color: context.colors.fitness,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const CheckInCard(),
          if (dueReviews.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            ReviewsDueBanner(
              count: dueReviews.length,
              buttonLabel: l10n.startReview,
              onPressed: () =>
                  context.push(AppRoutes.review(dueReviews.first.id)),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const IdeaOfTheDayCard(),
          const SizedBox(height: AppSpacing.lg),
          const HabitsSection(),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.questsTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final status in quests)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: QuestTile(status: status),
            ),
          Text(
            allClaimed ? l10n.questsAllDone : l10n.questsNote,
            style: text.bodyMedium?.copyWith(
              color: allClaimed
                  ? context.colors.fitness
                  : context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          child: Column(
            children: [
              Text(value, style: text.titleLarge?.copyWith(color: color)),
              Text(
                label,
                style: text.labelMedium,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
