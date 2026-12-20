/// A short daily check-in: how the user feels today.
///
/// Each answer is a number from 1 (very low) to 5 (very good). The app keeps
/// one check-in per day; checking in again the same day updates it.
/// These are the user's own notes for spotting patterns, not a health test.
class CheckIn {
  const CheckIn({
    required this.day,
    required this.mood,
    required this.energy,
    required this.sleep,
    this.note,
    required this.updatedAt,
  });

  static const minScore = 1;
  static const maxScore = 5;

  /// The day as `2026-12-19` (see `XpRules.dayKey`).
  final String day;
  final int mood;
  final int energy;

  /// How well the user slept last night.
  final int sleep;
  final String? note;
  final DateTime updatedAt;

  static bool isValidScore(int value) => value >= minScore && value <= maxScore;
}

/// Simple numbers over several check-ins.
class CheckInSummary {
  const CheckInSummary._({
    required this.count,
    required this.averageMood,
    required this.averageEnergy,
    required this.averageSleep,
    required this.lowMoodDays,
  });

  /// Mood at or below this counts as a low day.
  static const lowMood = 2;

  /// With this many low days in the list, the app shows a gentle note about
  /// talking to someone.
  static const lowDaysForSupportNote = 3;

  factory CheckInSummary.of(List<CheckIn> checkIns) {
    if (checkIns.isEmpty) {
      return const CheckInSummary._(
        count: 0,
        averageMood: 0,
        averageEnergy: 0,
        averageSleep: 0,
        lowMoodDays: 0,
      );
    }
    double avg(int Function(CheckIn c) pick) =>
        checkIns.fold(0, (sum, c) => sum + pick(c)) / checkIns.length;
    return CheckInSummary._(
      count: checkIns.length,
      averageMood: avg((c) => c.mood),
      averageEnergy: avg((c) => c.energy),
      averageSleep: avg((c) => c.sleep),
      lowMoodDays: checkIns.where((c) => c.mood <= lowMood).length,
    );
  }

  final int count;
  final double averageMood;
  final double averageEnergy;
  final double averageSleep;
  final int lowMoodDays;

  bool get showSupportNote => lowMoodDays >= lowDaysForSupportNote;
}
