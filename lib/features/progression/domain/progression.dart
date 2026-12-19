import 'xp_rules.dart';

/// One XP reward that was given. The list of all of them is the "ledger".
class XpEvent {
  const XpEvent({
    required this.source,
    required this.sourceId,
    required this.amount,
    required this.attribute,
    required this.createdAt,
  });

  final XpSource source;
  final String sourceId;
  final int amount;
  final Attribute attribute;
  final DateTime createdAt;
}

/// Where the user is on the way to the next level.
class LevelProgress {
  const LevelProgress({
    required this.level,
    required this.totalXp,
    required this.levelStartXp,
    required this.nextLevelXp,
  });

  /// Total XP needed to reach [level]: 0 for level 1, then 100 × level².
  /// Level 2 at 400 XP, level 3 at 900, level 5 at 2,500.
  static int xpForLevel(int level) => level <= 1 ? 0 : 100 * level * level;

  factory LevelProgress.fromTotal(int totalXp) {
    var level = 1;
    while (totalXp >= xpForLevel(level + 1)) {
      level++;
    }
    return LevelProgress(
      level: level,
      totalXp: totalXp,
      levelStartXp: xpForLevel(level),
      nextLevelXp: xpForLevel(level + 1),
    );
  }

  final int level;
  final int totalXp;
  final int levelStartXp;
  final int nextLevelXp;

  int get xpIntoLevel => totalXp - levelStartXp;
  int get xpNeeded => nextLevelXp - levelStartXp;

  /// From 0.0 to 1.0, for progress bars.
  double get fraction => xpIntoLevel / xpNeeded;
}

/// Everything the progress screens need, calculated from the ledger.
class ProgressionSummary {
  const ProgressionSummary({
    required this.level,
    required this.attributes,
    required this.activeDays,
  });

  /// Each active day (a day with any reward) adds this much Consistency.
  static const consistencyPerActiveDay = 10;

  /// Rebuilds the summary from the ledger. Because nothing else is stored,
  /// the numbers can always be recalculated and checked.
  factory ProgressionSummary.fromEvents(Iterable<XpEvent> events) {
    final attributes = {for (final a in Attribute.values) a: 0};
    final days = <String>{};
    var total = 0;
    for (final e in events) {
      total += e.amount;
      attributes[e.attribute] = attributes[e.attribute]! + e.amount;
      days.add(XpRules.dayKey(e.createdAt));
    }
    attributes[Attribute.consistency] =
        attributes[Attribute.consistency]! +
        days.length * consistencyPerActiveDay;
    return ProgressionSummary(
      level: LevelProgress.fromTotal(total),
      attributes: attributes,
      activeDays: days.length,
    );
  }

  static final empty = ProgressionSummary.fromEvents(const []);

  final LevelProgress level;
  final Map<Attribute, int> attributes;
  final int activeDays;
}

/// What happened when the app tried to give XP.
enum AwardOutcome {
  awarded,

  /// This exact activity was already rewarded.
  alreadyRewarded,

  /// Today's limit for this kind of activity is reached.
  dailyLimitReached,

  /// The activity did not meet the minimum (too short).
  notEligible,
}
