import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The one database the whole app shares.
///
/// Tests replace it with an in-memory database using `overrideWithValue`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
