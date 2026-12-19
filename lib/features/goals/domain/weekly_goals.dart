/// The user's targets for a week (the last 7 days, today included).
///
/// Goals give no XP: they are a way to plan, not another way to earn
/// points. Missing a goal costs nothing.
class WeeklyGoals {
  const WeeklyGoals({
    required this.focusMinutes,
    required this.workouts,
    required this.activeDays,
  });

  static const defaults = WeeklyGoals(
    focusMinutes: 150,
    workouts: 3,
    activeDays: 5,
  );

  /// The choices offered for each goal. 0 workouts means "no workout goal".
  static const focusOptions = [60, 90, 150, 240, 360];
  static const workoutOptions = [0, 1, 2, 3, 4, 5];
  static const activeDayOptions = [3, 4, 5, 6, 7];

  final int focusMinutes;
  final int workouts;
  final int activeDays;

  WeeklyGoals copyWith({int? focusMinutes, int? workouts, int? activeDays}) =>
      WeeklyGoals(
        focusMinutes: focusMinutes ?? this.focusMinutes,
        workouts: workouts ?? this.workouts,
        activeDays: activeDays ?? this.activeDays,
      );

  @override
  bool operator ==(Object other) =>
      other is WeeklyGoals &&
      other.focusMinutes == focusMinutes &&
      other.workouts == workouts &&
      other.activeDays == activeDays;

  @override
  int get hashCode => Object.hash(focusMinutes, workouts, activeDays);
}

/// What the user did in the last 7 days, next to the goals.
class WeeklyProgress {
  const WeeklyProgress({
    required this.goals,
    required this.focusMinutes,
    required this.workouts,
    required this.activeDays,
  });

  final WeeklyGoals goals;
  final int focusMinutes;
  final int workouts;
  final int activeDays;

  /// From 0.0 to 1.0, for a progress bar.
  static double fraction(int done, int goal) =>
      goal <= 0 ? 0 : (done / goal).clamp(0.0, 1.0);

  int get goalsSet => goals.workouts > 0 ? 3 : 2;

  int get goalsMet => [
    focusMinutes >= goals.focusMinutes,
    goals.workouts > 0 && workouts >= goals.workouts,
    activeDays >= goals.activeDays,
  ].where((met) => met).length;
}
