import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/flashcard.dart';

/// Reads and writes the user's flashcards.
class FlashcardRepository {
  FlashcardRepository(this._db);

  final AppDatabase _db;

  /// All flashcards, oldest first.
  Stream<List<Flashcard>> watchAll() =>
      (_db.select(_db.flashcards)..orderBy([(f) => OrderingTerm.asc(f.id)]))
          .watch()
          .map((rows) => rows.map(_toCard).toList());

  /// A new card is due straight away: from the start of today, so it shows
  /// as due even where the app's clock only ticks once a minute.
  Future<void> add({
    required int subjectId,
    required String question,
    required String answer,
    required DateTime now,
  }) => _db
      .into(_db.flashcards)
      .insert(
        FlashcardsCompanion.insert(
          subjectId: subjectId,
          question: question.trim(),
          answer: answer.trim(),
          dueAt: DateTime(now.year, now.month, now.day),
          createdAt: now,
        ),
      );

  /// Changes the text only; the review schedule is kept.
  Future<void> updateText(int id, String question, String answer) =>
      (_db.update(_db.flashcards)..where((f) => f.id.equals(id))).write(
        FlashcardsCompanion(
          question: Value(question.trim()),
          answer: Value(answer.trim()),
        ),
      );

  Future<void> delete(int id) =>
      (_db.delete(_db.flashcards)..where((f) => f.id.equals(id))).go();

  Future<void> review(
    Flashcard card, {
    required bool knewIt,
    required DateTime now,
  }) {
    final (box, dueAt) = Leitner.review(
      box: card.box,
      knewIt: knewIt,
      now: now,
    );
    return (_db.update(_db.flashcards)..where((f) => f.id.equals(card.id)))
        .write(FlashcardsCompanion(box: Value(box), dueAt: Value(dueAt)));
  }

  static Flashcard _toCard(FlashcardRow r) => Flashcard(
    id: r.id,
    subjectId: r.subjectId,
    question: r.question,
    answer: r.answer,
    box: r.box,
    dueAt: r.dueAt,
  );
}

final flashcardRepositoryProvider = Provider<FlashcardRepository>(
  (ref) => FlashcardRepository(ref.watch(appDatabaseProvider)),
);
