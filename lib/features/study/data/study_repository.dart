import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/study.dart';

/// Reads and writes subjects and study sessions.
abstract interface class StudyRepository {
  Stream<List<Subject>> watchSubjects();
  Future<Subject> addSubject(String name, int colorIndex);
  Future<void> updateSubject(Subject subject);

  /// Deletes a subject, its sessions and its flashcards. XP already earned
  /// is kept.
  Future<void> deleteSubject(int id);

  /// Saves a finished session and returns it with its new id.
  Future<StudySession> saveSession({
    required int subjectId,
    required int plannedMinutes,
    required int focusedMinutes,
    required DateTime startedAt,
    required DateTime endedAt,
    String? recallNotes,
    int? selfRating,
  });

  /// Sessions that ended between [from] and [to], newest first.
  Stream<List<StudySession>> watchSessionsBetween(DateTime from, DateTime to);

  /// The latest [limit] sessions of one subject, newest first.
  Stream<List<StudySession>> watchSubjectSessions(int subjectId, {int limit});
}

class DriftStudyRepository implements StudyRepository {
  DriftStudyRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Subject>> watchSubjects() =>
      (_db.select(_db.subjects)
            ..orderBy([(s) => OrderingTerm(expression: s.name)]))
          .watch()
          .map((rows) => rows.map(_toSubject).toList());

  @override
  Future<Subject> addSubject(String name, int colorIndex) async {
    final row = await _db
        .into(_db.subjects)
        .insertReturning(
          SubjectsCompanion.insert(
            name: name.trim(),
            colorIndex: colorIndex,
            createdAt: DateTime.now(),
          ),
        );
    return _toSubject(row);
  }

  @override
  Future<void> updateSubject(Subject subject) =>
      (_db.update(_db.subjects)..where((s) => s.id.equals(subject.id))).write(
        SubjectsCompanion(
          name: Value(subject.name.trim()),
          colorIndex: Value(subject.colorIndex),
        ),
      );

  @override
  Future<void> deleteSubject(int id) => _db.transaction(() async {
    await (_db.delete(
      _db.flashcards,
    )..where((f) => f.subjectId.equals(id))).go();
    await (_db.delete(
      _db.studySessions,
    )..where((s) => s.subjectId.equals(id))).go();
    await (_db.delete(_db.subjects)..where((s) => s.id.equals(id))).go();
  });

  @override
  Future<StudySession> saveSession({
    required int subjectId,
    required int plannedMinutes,
    required int focusedMinutes,
    required DateTime startedAt,
    required DateTime endedAt,
    String? recallNotes,
    int? selfRating,
  }) async {
    final row = await _db
        .into(_db.studySessions)
        .insertReturning(
          StudySessionsCompanion.insert(
            subjectId: subjectId,
            plannedMinutes: plannedMinutes,
            focusedMinutes: focusedMinutes,
            startedAt: startedAt,
            endedAt: endedAt,
            recallNotes: Value(recallNotes),
            selfRating: Value(selfRating),
          ),
        );
    return _toSession(row);
  }

  @override
  Stream<List<StudySession>> watchSessionsBetween(DateTime from, DateTime to) =>
      (_db.select(_db.studySessions)
            ..where(
              (s) =>
                  s.endedAt.isBiggerOrEqualValue(from) &
                  s.endedAt.isSmallerThanValue(to),
            )
            ..orderBy([
              (s) =>
                  OrderingTerm(expression: s.endedAt, mode: OrderingMode.desc),
            ]))
          .watch()
          .map((rows) => rows.map(_toSession).toList());

  @override
  Stream<List<StudySession>> watchSubjectSessions(
    int subjectId, {
    int limit = 100,
  }) =>
      (_db.select(_db.studySessions)
            ..where((s) => s.subjectId.equals(subjectId))
            ..orderBy([
              (s) =>
                  OrderingTerm(expression: s.endedAt, mode: OrderingMode.desc),
            ])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map(_toSession).toList());

  static Subject _toSubject(SubjectRow r) =>
      Subject(id: r.id, name: r.name, colorIndex: r.colorIndex);

  static StudySession _toSession(StudySessionRow r) => StudySession(
    id: r.id,
    subjectId: r.subjectId,
    plannedMinutes: r.plannedMinutes,
    focusedMinutes: r.focusedMinutes,
    startedAt: r.startedAt,
    endedAt: r.endedAt,
    recallNotes: r.recallNotes,
    selfRating: r.selfRating,
  );
}

final studyRepositoryProvider = Provider<StudyRepository>(
  (ref) => DriftStudyRepository(ref.watch(appDatabaseProvider)),
);
