/// The rules for earning XP, in one place.
///
/// Principles (from the project plan):
/// - XP comes only from meaningful activities, never from opening the app.
/// - The same activity never pays twice.
/// - Daily limits stop farming XP by repeating short activities.
/// - Nothing ever takes XP away, so missed days cause no guilt.
///
/// Everything here is plain Dart, so it is easy to test.
library;

import '../../onboarding/domain/user_profile.dart';

/// The six skill attributes a user develops.
enum Attribute {
  intelligence,
  strength,
  endurance,
  focus,
  discipline,
  consistency,
}

/// Every kind of activity that can earn XP.
enum XpSource {
  focusSession,
  selfTest,
  workout,
  cardAction,
  reflection,
  cardReview,
  dailyQuest,

  /// The daily check-in. Added last: the ledger stores names, so order is
  /// free, but keeping new values at the end is a safe habit.
  checkIn,

  /// One of the user's own habits, done today.
  habit,
}

/// A request to earn XP for one specific activity.
///
/// [sourceId] identifies the exact activity (for example a session's id).
/// The pair of [source] and [sourceId] can only ever be rewarded once.
class XpClaim {
  const XpClaim({
    required this.source,
    required this.sourceId,
    required this.amount,
    required this.attribute,
  });

  final XpSource source;
  final String sourceId;
  final int amount;
  final Attribute attribute;
}

abstract final class XpRules {
  /// Focus sessions shorter than this earn nothing.
  static const minFocusMinutes = 10;
  static const maxFocusXp = 50;
  static const minReflectionLength = 10;

  /// How many rewards of each kind count per day. Missing means no limit
  /// beyond "once per activity".
  static const dailyLimits = {
    XpSource.focusSession: 4,
    XpSource.workout: 1,
    XpSource.dailyQuest: 3,
    XpSource.habit: 3,
  };

  /// 1 XP per focused minute, up to 50. `null` when too short to count.
  static XpClaim? focusSession({
    required String sessionId,
    required int minutes,
  }) {
    if (minutes < minFocusMinutes) return null;
    return XpClaim(
      source: XpSource.focusSession,
      sourceId: sessionId,
      amount: minutes > maxFocusXp ? maxFocusXp : minutes,
      attribute: Attribute.focus,
    );
  }

  static XpClaim selfTest({required String sessionId}) => XpClaim(
    source: XpSource.selfTest,
    sourceId: sessionId,
    amount: 10,
    attribute: Attribute.intelligence,
  );

  static XpClaim workout({
    required String workoutId,
    required FitnessLevel level,
    bool cardio = false,
  }) => XpClaim(
    source: XpSource.workout,
    sourceId: workoutId,
    amount: switch (level) {
      FitnessLevel.beginner => 30,
      FitnessLevel.intermediate => 45,
      FitnessLevel.advanced => 60,
    },
    attribute: cardio ? Attribute.endurance : Attribute.strength,
  );

  static XpClaim cardAction({
    required String cardId,
    required Attribute attribute,
  }) => XpClaim(
    source: XpSource.cardAction,
    sourceId: cardId,
    amount: 40,
    attribute: attribute,
  );

  /// 10 XP for a real reflection. `null` when it is too short to count.
  static XpClaim? reflection({required String forId, required String text}) {
    if (text.trim().length < minReflectionLength) return null;
    return XpClaim(
      source: XpSource.reflection,
      sourceId: forId,
      amount: 10,
      attribute: Attribute.discipline,
    );
  }

  /// A correct answer to a review that was due. Each review step of a card
  /// pays once.
  static XpClaim cardReview({required String cardId, required int step}) =>
      XpClaim(
        source: XpSource.cardReview,
        sourceId: '$cardId#$step',
        amount: 5,
        attribute: Attribute.intelligence,
      );

  static XpClaim dailyQuest({
    required String questId,
    required DateTime day,
    required Attribute attribute,
  }) => XpClaim(
    source: XpSource.dailyQuest,
    sourceId: '$questId@${dayKey(day)}',
    amount: 20,
    attribute: attribute,
  );

  /// 5 XP for the first check-in of a day. Updating it the same day pays
  /// nothing more, because the day is the activity's id.
  static XpClaim checkIn({required DateTime day}) => XpClaim(
    source: XpSource.checkIn,
    sourceId: dayKey(day),
    amount: checkInXp,
    attribute: Attribute.discipline,
  );

  static const checkInXp = 5;

  /// 5 XP for a habit done today, for up to 3 habits a day. Unticking keeps
  /// the XP (nothing takes XP away) and ticking again pays nothing more.
  static XpClaim habit({required int habitId, required DateTime day}) =>
      XpClaim(
        source: XpSource.habit,
        sourceId: '$habitId@${dayKey(day)}',
        amount: habitXp,
        attribute: Attribute.discipline,
      );

  static const habitXp = 5;

  /// A date as `2026-12-19`, in the user's local time.
  static String dayKey(DateTime time) {
    final t = time.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)}';
  }
}
