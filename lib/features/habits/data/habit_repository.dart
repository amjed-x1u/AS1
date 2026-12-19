import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/habit.dart';

abstract interface class HabitRepository {
  Stream<List<Habit>> watchHabits();
  Future<int> addHabit(String name, DateTime now);
  Future<void> renameHabit(int id, String name);

  /// Deletes the habit and its ticks. XP already earned stays.
  Future<void> deleteHabit(int id);

  Future<void> setDone(int habitId, String day, {required bool done});

  /// For each habit, the days it was ticked, from [fromDay] on.
  Stream<Map<int, Set<String>>> watchDoneDays({required String fromDay});
}

class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Habit>> watchHabits() =>
      (_db.select(
        _db.habits,
      )..orderBy([(h) => OrderingTerm.asc(h.id)])).watch().map(
        (rows) => [
          for (final r in rows)
            Habit(id: r.id, name: r.name, createdAt: r.createdAt),
        ],
      );

  @override
  Future<int> addHabit(String name, DateTime now) => _db
      .into(_db.habits)
      .insert(HabitsCompanion.insert(name: name.trim(), createdAt: now));

  @override
  Future<void> renameHabit(int id, String name) =>
      (_db.update(_db.habits)..where((h) => h.id.equals(id))).write(
        HabitsCompanion(name: Value(name.trim())),
      );

  @override
  Future<void> deleteHabit(int id) => _db.transaction(() async {
    await (_db.delete(
      _db.habitChecks,
    )..where((c) => c.habitId.equals(id))).go();
    await (_db.delete(_db.habits)..where((h) => h.id.equals(id))).go();
  });

  @override
  Future<void> setDone(int habitId, String day, {required bool done}) async {
    if (done) {
      await _db
          .into(_db.habitChecks)
          .insert(
            HabitChecksCompanion.insert(habitId: habitId, day: day),
            mode: InsertMode.insertOrIgnore,
          );
    } else {
      await (_db.delete(
        _db.habitChecks,
      )..where((c) => c.habitId.equals(habitId) & c.day.equals(day))).go();
    }
  }

  @override
  Stream<Map<int, Set<String>>> watchDoneDays({required String fromDay}) =>
      (_db.select(
        _db.habitChecks,
      )..where((c) => c.day.isBiggerOrEqualValue(fromDay))).watch().map((rows) {
        final map = <int, Set<String>>{};
        for (final r in rows) {
          map.putIfAbsent(r.habitId, () => {}).add(r.day);
        }
        return map;
      });
}

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => DriftHabitRepository(ref.watch(appDatabaseProvider)),
);
