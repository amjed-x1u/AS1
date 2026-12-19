import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Reads and writes small settings, such as the chosen language.
abstract interface class SettingsRepository {
  Future<String?> read(String key);

  /// Saves [value], or removes the setting when [value] is null.
  Future<void> write(String key, String? value);

  /// Deletes everything the app has stored on this device.
  Future<void> resetAllData();
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> read(String key) async {
    final query = _db.select(_db.appSettings)..where((s) => s.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  }

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: key, value: value),
          );
    }
  }

  @override
  Future<void> resetAllData() => _db.deleteEverything();
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(appDatabaseProvider)),
);
