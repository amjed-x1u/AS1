import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/knowledge_repository.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// All Knowledge Cards, loaded once from the app's bundled content.
final knowledgeCardsProvider = FutureProvider<List<KnowledgeCard>>(
  (ref) => ref.watch(knowledgeContentProvider).loadCards(),
);

/// One card by id, or `null` when there is no such card.
final knowledgeCardProvider = FutureProvider.family<KnowledgeCard?, String>((
  ref,
  id,
) async {
  final cards = await ref.watch(knowledgeCardsProvider.future);
  return cards.where((c) => c.id == id).firstOrNull;
});

/// The user's progress on every card they completed, by card id.
final cardProgressProvider = StreamProvider<Map<String, CardProgress>>(
  (ref) => ref.watch(cardProgressRepositoryProvider).watchAll(),
);

/// The cards whose review is due now, oldest first.
final dueReviewsProvider = Provider<List<KnowledgeCard>>((ref) {
  final cards = ref.watch(knowledgeCardsProvider).value ?? const [];
  final progress = ref.watch(cardProgressProvider).value ?? const {};
  final now = ref.watch(nowProvider);
  final due = [
    for (final c in cards)
      if (progress[c.id]?.isDue(now) ?? false) c,
  ];
  due.sort(
    (a, b) =>
        progress[a.id]!.nextReviewAt!.compareTo(progress[b.id]!.nextReviewAt!),
  );
  return due;
});
