/// An exam the user is preparing for.
class Exam {
  const Exam({required this.id, required this.name, required this.day});

  final int id;
  final String name;

  /// Midnight at the start of the exam day, local time.
  final DateTime day;

  /// Calendar days from [now] to the exam: 0 today, 1 tomorrow, negative
  /// once it has passed. Counted by date, so the time of day and
  /// daylight-saving changes do not matter.
  int daysLeft(DateTime now) => DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

/// Exams from today on, soonest first. Past exams are not shown.
List<Exam> upcomingExams(Iterable<Exam> exams, DateTime now) =>
    [
      for (final e in exams)
        if (e.daysLeft(now) >= 0) e,
    ]..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      return byDay != 0 ? byDay : a.id.compareTo(b.id);
    });
