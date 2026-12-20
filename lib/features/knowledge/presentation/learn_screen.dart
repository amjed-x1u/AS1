import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/tab_page.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../application/knowledge_providers.dart';
import '../application/saved_cards_controller.dart';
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

  /// Only the cards the user saved.
  bool _savedOnly = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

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
    final saved = ref.watch(savedCardsProvider).value ?? const {};
    final shown = [
      for (final c in cards)
        if ((_topic == null || c.topic == _topic) &&
            (!_savedOnly || saved.contains(c.id)) &&
            c.matches(_search.text))
          c,
    ];

    return TabPage(
      title: l10n.tabLearn,
      actions: [
        IconButton(
          tooltip: l10n.myReflections,
          icon: const Icon(Icons.edit_note),
          onPressed: () => context.push(AppRoutes.reflections),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            l10n.learnIntro,
            style: text.bodyLarge?.copyWith(
              color: context.colors.textSecondary,
            ),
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
              FilterChip(
                avatar: Icon(
                  _savedOnly ? Icons.bookmark : Icons.bookmark_border,
                  size: 18,
                ),
                showCheckmark: false,
                label: Text(l10n.savedCardsFilter(saved.length)),
                selected: _savedOnly,
                onSelected: (on) => setState(() => _savedOnly = on),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchCards,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clearSearch,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (shown.isEmpty && cards.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                _savedOnly && saved.isEmpty
                    ? l10n.noSavedCards
                    : l10n.noCardsFound,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          for (final card in shown)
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
    final color = card.attribute.colorIn(context);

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
                            color: context.colors.textSecondary,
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
