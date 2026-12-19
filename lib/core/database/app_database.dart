import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/onboarding/domain/user_profile.dart';
import '../../features/progression/domain/xp_rules.dart';

part 'app_database.g.dart';

/// The user's profile. The app keeps one row.
///
/// Drift turns this class into a real SQLite table. Column names become
/// snake_case in SQL (`display_name`), matching the future PostgreSQL tables.
@DataClassName('ProfileRow')
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get displayName => text().nullable()();
  TextColumn get ageRange => textEnum<AgeRange>()();
  TextColumn get goals => text().map(const EnumSetConverter(Goal.values))();
  TextColumn get fitnessLevel => textEnum<FitnessLevel>()();
  TextColumn get equipment =>
      text().map(const EnumSetConverter(Equipment.values))();
  BoolColumn get exerciseRestricted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Small app settings, stored as key and value (for example `locale` = `ar`).
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The XP ledger: one row for every reward ever given.
///
/// The unique key on source + source_id is what makes double rewards
/// impossible: the database itself refuses a second row for the same activity.
@DataClassName('XpEventRow')
class XpEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => textEnum<XpSource>()();
  TextColumn get sourceId => text()();
  IntColumn get amount => integer()();
  TextColumn get attribute => textEnum<Attribute>()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {source, sourceId},
  ];
}

/// Stores a set of enum values as text, for example `study,fitness`.
class EnumSetConverter<T extends Enum> extends TypeConverter<Set<T>, String> {
  const EnumSetConverter(this.values);

  final List<T> values;

  @override
  Set<T> fromSql(String fromDb) => {
    for (final name in fromDb.split(','))
      if (name.isNotEmpty) values.byName(name),
  };

  @override
  String toSql(Set<T> value) => value.map((e) => e.name).join(',');
}

/// The app's local database.
///
/// [schemaVersion] must go up by one every time a table changes, together
/// with a migration step, so users never lose data when they update.
@DriftDatabase(tables: [Profiles, AppSettings, XpEvents])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  @override
  int get schemaVersion => 2;

  /// How to update an existing database to the newest version.
  /// Version 2 (milestone 3) added the XP ledger.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(xpEvents);
    },
  );

  /// Deletes every row in every table. Used by "Reset all data".
  Future<void> deleteEverything() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  static QueryExecutor _openDefault() => driftDatabase(
    name: 'student_system',
    // On the web, SQLite runs from these two files in the web/ folder.
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
