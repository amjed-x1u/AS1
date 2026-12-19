/// A question-and-answer card the user wrote for one of their subjects.
class Flashcard {
  const Flashcard({
    required this.id,
    required this.subjectId,
    required this.question,
    required this.answer,
    required this.box,
    required this.dueAt,
  });

  final int id;
  final int subjectId;
  final String question;
  final String answer;

  /// How many reviews in a row the user knew it: 0 to [Leitner.maxBox].
  final int box;
  final DateTime dueAt;

  bool isDue(DateTime now) => !dueAt.isAfter(now);
}

/// A simple Leitner schedule: each time you know a card, the gap before
/// its next review grows (1, 2, 4, 8, then 16 days). When you don't, it
/// starts again tomorrow. Gaps that grow like this follow the spacing
/// research behind the "Spacing" Knowledge Card.
abstract final class Leitner {
  static const intervalsInDays = [1, 2, 4, 8, 16];
  static const maxBox = 5;

  /// The new box and due time after a review at [now].
  static (int box, DateTime dueAt) review({
    required int box,
    required bool knewIt,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    if (!knewIt) return (0, DateTime(today.year, today.month, today.day + 1));
    final next = box >= maxBox ? maxBox : box + 1;
    final days = intervalsInDays[next - 1];
    return (next, DateTime(today.year, today.month, today.day + days));
  }
}
