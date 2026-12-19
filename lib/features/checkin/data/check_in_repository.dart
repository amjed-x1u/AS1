import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/check_in.dart';

abstract interface class CheckInRepository {
  /// Saves the check-in for [CheckIn.day], replacing an earlier one that day.
  Future<void> save(CheckIn checkIn);

  /// The newest [limit] check-ins, newest first, updated live.
  Stream<List<CheckIn>> watchRecent({int limit = 30});
}

class DriftCheckInRepository implements CheckInRepository {
  DriftCheckInRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> save(CheckIn c) => _db
      .into(_db.checkIns)
      .insertOnConflictUpdate(
        CheckInsCompanion.insert(
          day: c.day,
          mood: c.mood,
          energy: c.energy,
          sleep: c.sleep,
          note: Value(c.note),
          updatedAt: c.updatedAt,
        ),
      );

  @override
  Stream<List<CheckIn>> watchRecent({int limit = 30}) =>
      (_db.select(_db.checkIns)
            ..orderBy([(c) => OrderingTerm.desc(c.day)])
            ..limit(limit))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                CheckIn(
                  day: r.day,
                  mood: r.mood,
                  energy: r.energy,
                  sleep: r.sleep,
                  note: r.note,
                  updatedAt: r.updatedAt,
                ),
            ],
          );
}

final checkInRepositoryProvider = Provider<CheckInRepository>(
  (ref) => DriftCheckInRepository(ref.watch(appDatabaseProvider)),
);
