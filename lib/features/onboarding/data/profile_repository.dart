import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/user_profile.dart';

/// Where the user's profile is kept.
///
/// The rest of the app only knows this interface. Today it is backed by the
/// local database; in milestone 10 a Supabase version can replace it.
abstract interface class ProfileRepository {
  Future<UserProfile?> load();
  Future<void> save(UserProfile profile);
}

class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db);

  final AppDatabase _db;

  @override
  Future<UserProfile?> load() async {
    final row = await (_db.select(_db.profiles)..limit(1)).getSingleOrNull();
    if (row == null) return null;
    return UserProfile(
      displayName: row.displayName,
      ageRange: row.ageRange,
      goals: row.goals,
      fitnessLevel: row.fitnessLevel,
      equipment: row.equipment,
      exerciseRestricted: row.exerciseRestricted,
      createdAt: row.createdAt,
    );
  }

  /// Replaces any existing profile, so there is always at most one.
  @override
  Future<void> save(UserProfile profile) => _db.transaction(() async {
    await _db.delete(_db.profiles).go();
    await _db
        .into(_db.profiles)
        .insert(
          ProfilesCompanion.insert(
            displayName: Value(profile.displayName),
            ageRange: profile.ageRange,
            goals: profile.goals,
            fitnessLevel: profile.fitnessLevel,
            equipment: profile.equipment,
            exerciseRestricted: Value(profile.exerciseRestricted),
            createdAt: profile.createdAt,
          ),
        );
  });
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => DriftProfileRepository(ref.watch(appDatabaseProvider)),
);
