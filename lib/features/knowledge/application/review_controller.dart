import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/knowledge_repository.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// What happened in a finished review.
class ReviewResult {
  const ReviewResult({
    required this.passed,
    required this.xp,
    required this.newStep,
    this.nextReviewAt,
  });

  final bool passed;
  final int xp;
  final int newStep;

  /// `null` when the card is now mastered.
  final DateTime? nextReviewAt;

  bool get mastered => nextReviewAt == null;
}

class ReviewState {
  const ReviewState({this.answers = const {}, this.result});

  final Map<int, int> answers;
  final ReviewResult? result;
}

/// A review: the card's questions again, from memory.
///
/// Retrieval practice works best with feedback after the attempt, so
/// answers are only marked once all of them are given. All correct moves the
/// card to a longer gap; any mistake brings it back sooner.
class ReviewController extends Notifier<ReviewState> {
  ReviewController(this.cardId);

  final String cardId;

  @override
  ReviewState build() => const ReviewState();

  void answer(int question, int option) {
    if (state.result != null) return;
    state = ReviewState(answers: {...state.answers, question: option});
  }

  Future<void> submit(KnowledgeCard card, CardProgress progress) async {
    if (state.result != null ||
        state.answers.length != card.questions.length ||
        progress.nextReviewAt == null) {
      return;
    }
    final now = ref.read(clockProvider)();
    final passed = [
      for (var i = 0; i < card.questions.length; i++)
        state.answers[i] == card.questions[i].answer,
    ].every((ok) => ok);

    final (step, next) = ReviewSchedule.afterReview(
      step: progress.reviewStep,
      passed: passed,
      now: now,
    );
    await ref
        .read(cardProgressRepositoryProvider)
        .updateSchedule(card.id, step, next);

    var xp = 0;
    if (passed) {
      final claim = XpRules.cardReview(
        cardId: card.id,
        step: progress.reviewStep,
      );
      final outcome = await ref.read(progressionServiceProvider).award(claim);
      if (outcome == AwardOutcome.awarded) xp = claim.amount;
    }
    state = ReviewState(
      answers: state.answers,
      result: ReviewResult(
        passed: passed,
        xp: xp,
        newStep: step,
        nextReviewAt: next,
      ),
    );
  }
}

final reviewControllerProvider = NotifierProvider.autoDispose
    .family<ReviewController, ReviewState, String>(ReviewController.new);
