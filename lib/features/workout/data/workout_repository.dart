import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/workout.dart';

/// Loads the exercises and plans that ship with the app.
class WorkoutContent {
  WorkoutContent(this._bundle);

  final AssetBundle _bundle;
  static const path = 'assets/content/workouts.json';

  Future<List<WorkoutTemplate>> loadTemplates() async =>
      parse(await _bundle.loadString(path));

  static List<WorkoutTemplate> parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final exercises = {
      for (final e in json['exercises'] as List)
        e['id'] as String: Exercise.fromJson(e as Map<String, dynamic>),
    };
    return [
      for (final t in json['templates'] as List)
        WorkoutTemplate.fromJson(t as Map<String, dynamic>, exercises),
    ];
  }
}

final workoutContentProvider = Provider<WorkoutContent>(
  (ref) => WorkoutContent(rootBundle),
);

abstract interface class WorkoutRepository {
  Future<WorkoutSession> save({
    required String templateId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int setsDone,
    required int setsPlanned,
    int? effort,
    String? notes,
  });

  Stream<List<WorkoutSession>> watchBetween(DateTime from, DateTime to);

  /// The latest [limit] workouts, newest first.
  Stream<List<WorkoutSession>> watchRecent({int limit});
}

class DriftWorkoutRepository implements WorkoutRepository {
  DriftWorkoutRepository(this._db);

  final AppDatabase _db;

  @override
  Future<WorkoutSession> save({
    required String templateId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int setsDone,
    required int setsPlanned,
    int? effort,
    String? notes,
  }) async {
    final row = await _db
        .into(_db.workoutSessions)
        .insertReturning(
          WorkoutSessionsCompanion.insert(
            templateId: templateId,
            startedAt: startedAt,
            endedAt: endedAt,
            setsDone: setsDone,
            setsPlanned: setsPlanned,
            effort: Value(effort),
            notes: Value(notes),
          ),
        );
    return _toSession(row);
  }

  @override
  Stream<List<WorkoutSession>> watchBetween(DateTime from, DateTime to) =>
      (_db.select(_db.workoutSessions)
            ..where(
              (w) =>
                  w.startedAt.isBiggerOrEqualValue(from) &
                  w.startedAt.isSmallerThanValue(to),
            )
            ..orderBy([(w) => OrderingTerm.desc(w.startedAt)]))
          .watch()
          .map((rows) => rows.map(_toSession).toList());

  @override
  Stream<List<WorkoutSession>> watchRecent({int limit = 100}) =>
      (_db.select(_db.workoutSessions)
            ..orderBy([(w) => OrderingTerm.desc(w.startedAt)])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map(_toSession).toList());

  static WorkoutSession _toSession(WorkoutSessionRow r) => WorkoutSession(
    id: r.id,
    templateId: r.templateId,
    startedAt: r.startedAt,
    endedAt: r.endedAt,
    setsDone: r.setsDone,
    setsPlanned: r.setsPlanned,
    effort: r.effort,
    notes: r.notes,
  );
}

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => DriftWorkoutRepository(ref.watch(appDatabaseProvider)),
);
