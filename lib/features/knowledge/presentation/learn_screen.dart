import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/tab_page.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../application/knowledge_providers.dart';
import '../domain/knowledge_card.dart';
import 'knowledge_widgets.dart';

/// The Learn tab: the library of Knowledge Cards and any reviews due.
class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnScreenState();
}

/// Card topics as written in the content file, in display order.
const _topics = ['learning', 'body', 'health', 'mind'];

class _LearnScreenState extends ConsumerState<LearnScreen> {
  /// `null` shows every topic.
  String? _topic;

  String _topicLabel(AppLocalizations l10n, String topic) => switch (topic) {
    'learning' => l10n.topicLearning,
    'body' => l10n.topicBody,
    'health' => l10n.topicHealth,
    'mind' => l10n.topicMind,
    _ => topic,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cards = ref.watch(knowledgeCardsProvider).value ?? const [];
    final progress = ref.watch(cardProgressProvider).value ?? const {};
    final due = ref.watch(dueReviewsProvider);
    final now = ref.watch(nowProvider);

    return TabPage(
      title: l10n.tabLearn,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            l10n.learnIntro,
            style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          if (due.isNotEmpty) ...[
            ReviewsDueBanner(
              count: due.length,
              buttonLabel: l10n.startReview,
              onPressed: () => context.push(AppRoutes.review(due.first.id)),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final topic in [null, ..._topics])
                ChoiceChip(
                  label: Text(
                    topic == null ? l10n.topicAll : _topicLabel(l10n, topic),
                  ),
                  selected: _topic == topic,
                  onSelected: (_) => setState(() => _topic = topic),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final card in cards.where(
            (c) => _topic == null || c.topic == _topic,
          ))
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _CardTile(
                card: card,
                badge: badgeFor(progress[card.id], now),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.badge});

  final KnowledgeCard card;
  final CardBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final color = card.attribute.color;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          badge == CardBadge.due
              ? AppRoutes.review(card.id)
              : AppRoutes.card(card.id),
        ),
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
                child: Icon(card.iconData, color: color),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.title.of(lang), style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(card.summary.of(lang), style: text.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(badge: badge),
                        EvidenceChip(level: card.evidence),
                        Text(
                          '${l10n.cardMinutes(card.minutes)} · '
                          '${card.attribute.label(l10n)}',
                          style: text.labelMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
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
