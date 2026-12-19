import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../../core/widgets/tab_page.dart';
import '../../knowledge/application/knowledge_providers.dart';
import '../../knowledge/presentation/knowledge_widgets.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/presentation/progression_widgets.dart';

/// The Today tab, the first screen users see.
///
/// It greets the user by name when they gave one and shows their level. Milestone 7 replaces the
/// placeholder with daily quests. Due Knowledge Card reviews already
/// show here.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = ref.watch(profileControllerProvider).value?.displayName;
    final dueReviews = ref.watch(dueReviewsProvider);
    final summary =
        ref.watch(progressionSummaryProvider).value ?? ProgressionSummary.empty;

    return TabPage(
      title: l10n.tabToday,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name != null)
                    Text(l10n.greeting(name), style: text.headlineMedium),
                  Text(
                    l10n.motto,
                    style: text.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LevelCard(level: summary.level),
                  if (dueReviews.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ReviewsDueBanner(
                      count: dueReviews.length,
                      buttonLabel: l10n.startReview,
                      onPressed: () =>
                          context.push(AppRoutes.review(dueReviews.first.id)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: ComingSoonView(
              icon: Icons.wb_sunny_outlined,
              accent: AppColors.study,
              description: l10n.todayDescription,
              milestone: 7,
            ),
          ),
        ],
      ),
    );
  }
}
