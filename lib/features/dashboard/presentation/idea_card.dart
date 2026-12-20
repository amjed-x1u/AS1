import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../knowledge/application/knowledge_providers.dart';
import '../../knowledge/domain/idea_of_the_day.dart';
import '../../knowledge/presentation/knowledge_widgets.dart';
import '../../progression/presentation/progression_widgets.dart';

/// "Idea of the day": one Knowledge Card's main idea, with a button to open
/// it. A small daily nudge from knowledge towards action; no XP for reading.
class IdeaOfTheDayCard extends ConsumerWidget {
  const IdeaOfTheDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final cards = ref.watch(knowledgeCardsProvider).value ?? const [];
    final progress = ref.watch(cardProgressProvider).value ?? const {};
    final card = ideaOfTheDay(
      cards,
      progress.keys.toSet(),
      ref.watch(nowProvider),
    );
    if (card == null) return const SizedBox.shrink();
    final color = card.attribute.colorIn(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.card(card.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(card.iconData, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.ideaOfTheDay,
                      style: text.labelMedium?.copyWith(color: color),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(card.title.of(lang), style: text.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      card.summary.of(lang),
                      style: text.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      progress.containsKey(card.id)
                          ? l10n.ideaReadAgain
                          : l10n.ideaOpen,
                      style: text.labelLarge?.copyWith(color: color),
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
