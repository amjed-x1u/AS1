import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/flashcard_repository.dart';
import '../domain/flashcard.dart';

final flashcardsProvider = StreamProvider<List<Flashcard>>(
  (ref) => ref.watch(flashcardRepositoryProvider).watchAll(),
);

/// Cards due now, oldest due first. Pass a subject id, or `null` for all.
final dueFlashcardsProvider = Provider.family<List<Flashcard>, int?>((
  ref,
  subjectId,
) {
  final now = ref.watch(nowProvider);
  final all = ref.watch(flashcardsProvider).value ?? const <Flashcard>[];
  return [
    for (final c in all)
      if ((subjectId == null || c.subjectId == subjectId) && c.isDue(now)) c,
  ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
});
