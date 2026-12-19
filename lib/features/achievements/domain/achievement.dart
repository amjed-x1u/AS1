/// Achievements: milestones the user reaches by doing real activities.
///
/// They are worked out from data that is already stored (the XP ledger and
/// card progress), so there is nothing extra to save and they can never get
/// out of step. They give no XP, so they cannot be used to farm points.
library;

import '../../knowledge/domain/card_progress.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';

enum Achievement {
  firstCard,
  fiveCards,
  firstMastery,
  firstFocus,
  tenFocus,
  fiveSelfTests,
  firstWorkout,
  tenWorkouts,
  fiveReviews,
  allQuestsInADay,
  sevenActiveDays,
  levelThree,
}

class AchievementProgress {
  const AchievementProgress(this.achievement, this.current, this.target);

  final Achievement achievement;
  final int current;
  final int target;

  bool get unlocked => current >= target;

  /// From 0.0 to 1.0, for a small progress bar.
  double get fraction => (current / target).clamp(0.0, 1.0);
}

abstract final class Achievements {
  static List<AchievementProgress> evaluate({
    required List<XpEvent> events,
    required Map<String, CardProgress> cards,
  }) {
    int count(XpSource s) => events.where((e) => e.source == s).length;

    final questsPerDay = <String, int>{};
    for (final e in events.where((e) => e.source == XpSource.dailyQuest)) {
      final day = XpRules.dayKey(e.createdAt);
      questsPerDay[day] = (questsPerDay[day] ?? 0) + 1;
    }
    final bestQuestDay = questsPerDay.values.fold(0, (m, v) => v > m ? v : m);
    final summary = ProgressionSummary.fromEvents(events);
    final mastered = cards.values
        .where((c) => c.status == CardStatus.mastered)
        .length;

    return [
      AchievementProgress(Achievement.firstCard, count(XpSource.cardAction), 1),
      AchievementProgress(Achievement.fiveCards, count(XpSource.cardAction), 5),
      AchievementProgress(Achievement.firstMastery, mastered, 1),
      AchievementProgress(
        Achievement.firstFocus,
        count(XpSource.focusSession),
        1,
      ),
      AchievementProgress(
        Achievement.tenFocus,
        count(XpSource.focusSession),
        10,
      ),
      AchievementProgress(
        Achievement.fiveSelfTests,
        count(XpSource.selfTest),
        5,
      ),
      AchievementProgress(Achievement.firstWorkout, count(XpSource.workout), 1),
      AchievementProgress(Achievement.tenWorkouts, count(XpSource.workout), 10),
      AchievementProgress(
        Achievement.fiveReviews,
        count(XpSource.cardReview),
        5,
      ),
      AchievementProgress(Achievement.allQuestsInADay, bestQuestDay, 3),
      AchievementProgress(Achievement.sevenActiveDays, summary.activeDays, 7),
      AchievementProgress(Achievement.levelThree, summary.level.level, 3),
    ];
  }
}
