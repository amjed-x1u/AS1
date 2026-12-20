/// Daily quests: three small goals for today, chosen from the user's goals
/// and the date.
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

  /// The daily check-in (mood, energy, sleep): the mind quest.
  checkIn,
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
    QuestKind.checkIn => Attribute.discipline,
  };

  /// Whether [today]'s rewards (from the XP ledger) show the quest was done.
  bool isDoneBy(Iterable<XpEvent> today) => today.any(
    (e) => switch (kind) {
      QuestKind.learnCard => e.source == XpSource.cardAction,
      QuestKind.reviewCard => e.source == XpSource.cardReview,
      QuestKind.focus25 => e.source == XpSource.focusSession && e.amount >= 25,
      QuestKind.selfTest => e.source == XpSource.selfTest,
      QuestKind.workout => e.source == XpSource.workout,
      QuestKind.checkIn => e.source == XpSource.checkIn,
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
  /// Today's three quests: one to learn, one to study, and a third that
  /// changes from day to day.
  ///
  /// Learning: a new card, or a review once every card is done.
  /// Third quest: a workout (users with a fitness goal) or a self-test
  /// (everyone else) on even days, and the daily check-in on odd days. So
  /// every other day is free of a workout quest, as rest days matter, and
  /// the mind pillar gets its own quest. Days are counted from the calendar
  /// date, so the quests stay the same all day.
  static List<Quest> forToday({
    required UserProfile profile,
    required bool hasNewCards,
    required DateTime day,
  }) => [
    Quest(hasNewCards ? QuestKind.learnCard : QuestKind.reviewCard),
    const Quest(QuestKind.focus25),
    Quest(
      isCheckInDay(day)
          ? QuestKind.checkIn
          : profile.goals.contains(Goal.fitness)
          ? QuestKind.workout
          : QuestKind.selfTest,
    ),
  ];

  /// Odd calendar days (counted from 1970-01-01) are check-in days.
  static bool isCheckInDay(DateTime day) =>
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay %
          2 ==
      1;
}
