import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Why a backup could not be restored.
enum BackupError {
  /// The text is not a Student System backup (or it was cut off).
  notABackup,

  /// The backup comes from a newer version of the app.
  tooNew,
}

class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}

/// Turns the whole database into one text (JSON), and back.
///
/// The backup copies the raw table rows, so it needs no code per feature:
/// a new table is included automatically. Restoring replaces everything on
/// this device. Only known tables and columns are read back, so a changed
/// or damaged text cannot write anything unexpected.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const format = 'student-system-backup';

  Future<String> export({DateTime? now}) async {
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _db.allTables) {
      final rows = await _db
          .customSelect('SELECT * FROM "${table.actualTableName}"')
          .get();
      tables[table.actualTableName] = [for (final r in rows) r.data];
    }
    return jsonEncode({
      'format': format,
      'schemaVersion': _db.schemaVersion,
      'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'tables': tables,
    });
  }

  /// Replaces all data with the backup in [text]. Throws [BackupException]
  /// and changes nothing when the text cannot be used.
  Future<void> restore(String text) async {
    final Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(text.trim());
      if (decoded is! Map<String, dynamic> || decoded['format'] != format) {
        throw const BackupException(BackupError.notABackup);
      }
      json = decoded;
    } on FormatException {
      throw const BackupException(BackupError.notABackup);
    }
    final version = json['schemaVersion'];
    final tables = json['tables'];
    if (version is! int || tables is! Map<String, dynamic>) {
      throw const BackupException(BackupError.notABackup);
    }
    if (version > _db.schemaVersion) {
      throw const BackupException(BackupError.tooNew);
    }

    // An older backup simply has fewer tables. Tables are filled parents
    // first (the order they are declared), so foreign keys always match.
    try {
      await _db.transaction(() async {
        await _db.deleteEverything();
        for (final table in _db.allTables) {
          final rows = tables[table.actualTableName];
          if (rows == null) continue;
          if (rows is! List) {
            throw const BackupException(BackupError.notABackup);
          }
          final known = {for (final c in table.$columns) c.name};
          for (final row in rows) {
            if (row is! Map<String, dynamic>) {
              throw const BackupException(BackupError.notABackup);
            }
            final cols = row.keys.where(known.contains).toList();
            if (cols.isEmpty) continue;
            final names = cols.map((c) => '"$c"').join(', ');
            final marks = List.filled(cols.length, '?').join(', ');
            await _db.customInsert(
              'INSERT INTO "${table.actualTableName}" ($names) '
              'VALUES ($marks)',
              variables: [for (final c in cols) _variable(row[c])],
              updates: {table},
            );
          }
        }
      });
    } on BackupException {
      rethrow;
    } catch (_) {
      // For example a missing required value. The transaction has already
      // undone every change.
      throw const BackupException(BackupError.notABackup);
    }
  }

  static Variable<Object> _variable(Object? value) => switch (value) {
    null => const Variable(null),
    int v => Variable<int>(v),
    double v => Variable<double>(v),
    String v => Variable<String>(v),
    bool v => Variable<bool>(v),
    _ => throw const BackupException(BackupError.notABackup),
  };
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);
