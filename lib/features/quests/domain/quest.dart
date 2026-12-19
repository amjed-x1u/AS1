/// Daily quests: three small goals for today, chosen from the user's goals.
///
/// A quest is finished by doing the real activity (the XP ledger shows it),
/// then the user claims a 20 XP bonus. Nothing is lost if a quest is missed.
library;

import '../../onboarding/domain/user_profile.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';

enum QuestKind {
  /// Complete a new Knowledge Card (read, check, act, reflect).
  learnCard,

  /// Pass a spaced review, when all cards are already done.
  reviewCard,

  /// A focus session of at least 25 minutes.
  focus25,

  /// A self-test after a focus session.
  selfTest,

  /// A workout that counts (at least half the sets).
  workout,
}

class Quest {
  const Quest(this.kind);

  final QuestKind kind;

  String get id => kind.name;

  /// The attribute the bonus goes to.
  Attribute get attribute => switch (kind) {
    QuestKind.learnCard || QuestKind.reviewCard => Attribute.intelligence,
    QuestKind.focus25 => Attribute.focus,
    QuestKind.selfTest => Attribute.discipline,
    QuestKind.workout => Attribute.strength,
  };

  /// Whether [today]'s rewards (from the XP ledger) show the quest was done.
  bool isDoneBy(Iterable<XpEvent> today) => today.any(
    (e) => switch (kind) {
      QuestKind.learnCard => e.source == XpSource.cardAction,
      QuestKind.reviewCard => e.source == XpSource.cardReview,
      QuestKind.focus25 => e.source == XpSource.focusSession && e.amount >= 25,
      QuestKind.selfTest => e.source == XpSource.selfTest,
      QuestKind.workout => e.source == XpSource.workout,
    },
  );

  bool isClaimedBy(Iterable<XpEvent> today, DateTime day) {
    final claimId = XpRules.dailyQuest(
      questId: id,
      day: day,
      attribute: attribute,
    ).sourceId;
    return today.any(
      (e) => e.source == XpSource.dailyQuest && e.sourceId == claimId,
    );
  }

  @override
  bool operator ==(Object other) => other is Quest && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;
}

abstract final class QuestPlanner {
  /// Today's three quests: always one to learn, one to study, one to move.
  ///
  /// Learning: a new card, or a review once every card is done.
  /// Moving: a workout, unless the user did not pick fitness as a goal; then
  /// a self-test instead, so nobody is pushed to train.
  static List<Quest> forToday({
    required UserProfile profile,
    required bool hasNewCards,
  }) => [
    Quest(hasNewCards ? QuestKind.learnCard : QuestKind.reviewCard),
    const Quest(QuestKind.focus25),
    Quest(
      profile.goals.contains(Goal.fitness)
          ? QuestKind.workout
          : QuestKind.selfTest,
    ),
  ];
}
