import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../data/knowledge_repository.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// The Knowledge-to-Action loop for one card, in order:
/// read the idea, check you understood it, act on it, reflect on it.
enum CardStep { read, check, act, reflect, done }

class CardFlowState {
  const CardFlowState({
    this.step = CardStep.read,
    this.answers = const {},
    this.actionXp = 0,
    this.actionOutcome,
    this.reflectionXp = 0,
    this.nextReviewAt,
  });

  final CardStep step;

  /// The option the user picked for each question, by question index.
  final Map<int, int> answers;
  final int actionXp;
  final AwardOutcome? actionOutcome;
  final int reflectionXp;
  final DateTime? nextReviewAt;

  int get totalXp => actionXp + reflectionXp;

  bool allAnswered(KnowledgeCard card) =>
      answers.length == card.questions.length;

  CardFlowState copyWith({
    CardStep? step,
    Map<int, int>? answers,
    int? actionXp,
    AwardOutcome? actionOutcome,
    int? reflectionXp,
    DateTime? nextReviewAt,
  }) => CardFlowState(
    step: step ?? this.step,
    answers: answers ?? this.answers,
    actionXp: actionXp ?? this.actionXp,
    actionOutcome: actionOutcome ?? this.actionOutcome,
    reflectionXp: reflectionXp ?? this.reflectionXp,
    nextReviewAt: nextReviewAt ?? this.nextReviewAt,
  );
}

/// Runs the loop for one card. One controller per card id, thrown away when
/// the card screen closes.
///
/// Reading and the check earn nothing: XP comes from doing (the action) and
/// thinking about it (the reflection), as the plan says.
class CardFlowController extends Notifier<CardFlowState> {
  CardFlowController(this.cardId);

  final String cardId;

  DateTime _now() => ref.read(clockProvider)();

  @override
  CardFlowState build() => const CardFlowState();

  void startCheck() {
    if (state.step != CardStep.read) return;
    state = state.copyWith(step: CardStep.check);
  }

  /// The first answer counts: the user sees right away whether it was
  /// correct, so changing it afterwards would mean nothing.
  void answer(int question, int option) {
    if (state.step != CardStep.check || state.answers.containsKey(question)) {
      return;
    }
    state = state.copyWith(answers: {...state.answers, question: option});
  }

  void startAction(KnowledgeCard card) {
    if (state.step != CardStep.check || !state.allAnswered(card)) return;
    state = state.copyWith(step: CardStep.act);
  }

  /// The user says they did the action. Pays once per card, ever.
  Future<void> completeAction(KnowledgeCard card) async {
    if (state.step != CardStep.act) return;
    final claim = XpRules.cardAction(
      cardId: card.id,
      attribute: card.attribute,
    );
    final outcome = await ref.read(progressionServiceProvider).award(claim);
    state = state.copyWith(
      step: CardStep.reflect,
      actionOutcome: outcome,
      actionXp: outcome == AwardOutcome.awarded ? claim.amount : 0,
    );
  }

  /// Saves the reflection and schedules the first review.
  Future<void> finish(KnowledgeCard card, String reflection) async {
    if (state.step != CardStep.reflect) return;
    final text = reflection.trim();
    final now = _now();
    final claim = XpRules.reflection(forId: 'card-${card.id}', text: text);
    final outcome = await ref.read(progressionServiceProvider).award(claim);
    final next = ReviewSchedule.firstReview(now);
    await ref
        .read(cardProgressRepositoryProvider)
        .complete(
          CardProgress(
            cardId: card.id,
            completedAt: now,
            reflection: text.isEmpty ? null : text,
            reviewStep: 0,
            nextReviewAt: next,
          ),
        );
    state = state.copyWith(
      step: CardStep.done,
      reflectionXp: outcome == AwardOutcome.awarded ? claim!.amount : 0,
      nextReviewAt: next,
    );
  }
}

final cardFlowControllerProvider = NotifierProvider.autoDispose
    .family<CardFlowController, CardFlowState, String>(CardFlowController.new);
