import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/knowledge_providers.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// One written reflection with the card it belongs to.
typedef Reflection = ({KnowledgeCard card, CardProgress progress});

/// Every reflection the user wrote, newest first. Cards finished without a
/// reflection are left out.
List<Reflection> reflectionsOf(
  List<KnowledgeCard> cards,
  Map<String, CardProgress> progress,
) {
  final list = <Reflection>[
    for (final card in cards)
      if (progress[card.id] case final p?
          when (p.reflection?.trim().isNotEmpty ?? false))
        (card: card, progress: p),
  ];
  list.sort((a, b) => b.progress.completedAt.compareTo(a.progress.completedAt));
  return list;
}

final reflectionsProvider = Provider<List<Reflection>>(
  (ref) => reflectionsOf(
    ref.watch(knowledgeCardsProvider).value ?? const [],
    ref.watch(cardProgressProvider).value ?? const {},
  ),
);

/// "My reflections": what the user wrote in each card's Reflect step, with
/// the question it answered. Reading them back is a light way to notice
/// what changed; nothing here earns XP.
class ReflectionsScreen extends ConsumerWidget {
  const ReflectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final dates = MaterialLocalizations.of(context);
    final items = ref.watch(reflectionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.myReflections)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              items.isEmpty ? l10n.reflectionsEmpty : l10n.reflectionsIntro,
              style: text.bodyLarge?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (:card, :progress) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(AppRoutes.card(card.id)),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(card.title.of(lang), style: text.titleMedium),
                          Text(
                            dates.formatMediumDate(
                              progress.completedAt.toLocal(),
                            ),
                            style: text.bodySmall?.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            card.reflection.of(lang),
                            style: text.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            progress.reflection!.trim(),
                            style: text.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
