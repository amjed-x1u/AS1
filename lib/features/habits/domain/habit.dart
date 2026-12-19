/// A small daily habit the user chose, such as "Read 10 pages".
class Habit {
  const Habit({required this.id, required this.name, required this.createdAt});

  /// Few habits at a time work better than many, so the app keeps it small.
  static const maxHabits = 5;
  static const maxNameLength = 40;

  final int id;
  final String name;
  final DateTime createdAt;
}

/// A habit with what the user did with it, for the habit list.
class HabitStatus {
  const HabitStatus({
    required this.habit,
    required this.doneToday,
    required this.daysThisWeek,
  });

  final Habit habit;
  final bool doneToday;

  /// On how many of the last 7 days (today included) it was done.
  final int daysThisWeek;

  /// Builds the status list from the habits and the days each was ticked
  /// (`2026-12-19` style keys), for the 7 days ending on [todayKey].
  static List<HabitStatus> build({
    required List<Habit> habits,
    required Map<int, Set<String>> doneDays,
    required String todayKey,
    required Set<String> weekKeys,
  }) => [
    for (final h in habits)
      HabitStatus(
        habit: h,
        doneToday: doneDays[h.id]?.contains(todayKey) ?? false,
        daysThisWeek: (doneDays[h.id] ?? const <String>{})
            .where(weekKeys.contains)
            .length,
      ),
  ];
}
