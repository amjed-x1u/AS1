/// The user's progress on one Knowledge Card, and the review schedule.
library;

/// Where a card is in the Knowledge-to-Action loop.
enum CardStatus {
  /// Not started.
  fresh,

  /// Action and reflection done; reviews are scheduled.
  reviewing,

  /// All five reviews passed.
  mastered,
}

class CardProgress {
  const CardProgress({
    required this.cardId,
    required this.completedAt,
    this.reflection,
    required this.reviewStep,
    this.nextReviewAt,
  });

  final String cardId;
  final DateTime completedAt;
  final String? reflection;

  /// How many reviews in a row were passed (0 to 5).
  final int reviewStep;

  /// `null` once the card is mastered.
  final DateTime? nextReviewAt;

  CardStatus get status =>
      nextReviewAt == null ? CardStatus.mastered : CardStatus.reviewing;

  bool isDue(DateTime now) =>
      nextReviewAt != null && !nextReviewAt!.isAfter(now);
}

/// Spaced repetition in its simplest form (Leitner-style steps).
///
/// After the card is completed, the first review comes 1 day later. Each
/// passed review moves to the next, longer gap. A failed review goes back one
/// step, so the card comes back sooner. After the 30-day review the card is
/// mastered.
abstract final class ReviewSchedule {
  /// Days to wait before review number 1, 2, 3, 4 and 5.
  static const gapsInDays = [1, 3, 7, 14, 30];

  static DateTime firstReview(DateTime completedAt) =>
      _addDays(completedAt, gapsInDays.first);

  /// The new step and next review time after a review.
  /// The next review is `null` when the card is now mastered.
  static (int step, DateTime? next) afterReview({
    required int step,
    required bool passed,
    required DateTime now,
  }) {
    if (passed) {
      final newStep = step + 1;
      if (newStep >= gapsInDays.length) return (gapsInDays.length, null);
      return (newStep, _addDays(now, gapsInDays[newStep]));
    }
    final newStep = step > 0 ? step - 1 : 0;
    return (newStep, _addDays(now, gapsInDays[newStep]));
  }

  /// Due at the start of that day, so a review set for "in 1 day" is due all
  /// of tomorrow, not only after the same minute.
  static DateTime _addDays(DateTime from, int days) =>
      DateTime(from.year, from.month, from.day + days);
}
