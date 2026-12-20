import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/exam.dart';

/// Reads and writes the user's exams.
class ExamRepository {
  ExamRepository(this._db);

  final AppDatabase _db;

  Stream<List<Exam>> watchAll() => _db
      .select(_db.exams)
      .watch()
      .map(
        (rows) => [
          for (final r in rows) Exam(id: r.id, name: r.name, day: r.day),
        ],
      );

  /// Saves the exam on [day] (the time of day is dropped).
  Future<void> add(String name, DateTime day) => _db
      .into(_db.exams)
      .insert(
        ExamsCompanion.insert(
          name: name.trim(),
          day: DateTime(day.year, day.month, day.day),
        ),
      );

  Future<void> delete(int id) =>
      (_db.delete(_db.exams)..where((e) => e.id.equals(id))).go();
}

final examRepositoryProvider = Provider<ExamRepository>(
  (ref) => ExamRepository(ref.watch(appDatabaseProvider)),
);
