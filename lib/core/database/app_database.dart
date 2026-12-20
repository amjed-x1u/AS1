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

/// Subjects the user studies.
@DataClassName('SubjectRow')
class Subjects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  IntColumn get colorIndex => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Finished focus sessions. Each belongs to a subject.
@DataClassName('StudySessionRow')
class StudySessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subjectId => integer().references(Subjects, #id)();
  IntColumn get plannedMinutes => integer()();
  IntColumn get focusedMinutes => integer()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  TextColumn get recallNotes => text().nullable()();
  IntColumn get selfRating => integer().nullable()();
}

/// The user's progress on each Knowledge Card (one row per completed card).
@DataClassName('CardProgressRow')
class CardProgressTable extends Table {
  @override
  String get tableName => 'card_progress';

  TextColumn get cardId => text()();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get reflection => text().nullable()();
  IntColumn get reviewStep => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReviewAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// One finished (or stopped) workout. Exercises and plans are bundled
/// content; only what the user did is stored.
@DataClassName('WorkoutSessionRow')
class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get templateId => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  IntColumn get setsDone => integer()();
  IntColumn get setsPlanned => integer()();

  /// How hard it felt, 1 (very easy) to 10 (maximum effort).
  IntColumn get effort => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// One daily check-in (mood, energy, sleep, each 1 to 5). One row per day;
/// the day (`2026-12-19`) is the key, so a second check-in updates the first.
@DataClassName('CheckInRow')
class CheckIns extends Table {
  TextColumn get day => text()();
  IntColumn get mood => integer()();
  IntColumn get energy => integer()();
  IntColumn get sleep => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {day};
}

/// The user's own small daily habits.
@DataClassName('HabitRow')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();
  DateTimeColumn get createdAt => dateTime()();
}

/// One row for each day a habit was done. Unticking deletes the row.
@DataClassName('HabitCheckRow')
class HabitChecks extends Table {
  IntColumn get habitId => integer().references(Habits, #id)();
  TextColumn get day => text()();

  @override
  Set<Column> get primaryKey => {habitId, day};
}

/// The user's own question-and-answer cards for a subject, reviewed with
/// growing gaps (see `Leitner` in the flashcards feature).
@DataClassName('FlashcardRow')
class Flashcards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get subjectId => integer().references(Subjects, #id)();
  TextColumn get question => text().withLength(min: 1, max: 300)();
  TextColumn get answer => text().withLength(min: 1, max: 1000)();

  /// 0 for new or forgotten cards, up to 5 after five reviews in a row.
  IntColumn get box => integer().withDefault(const Constant(0))();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Upcoming exams or tests the user is preparing for, shown as a countdown.
@DataClassName('ExamRow')
class Exams extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// The exam day (midnight, local time).
  DateTimeColumn get day => dateTime()();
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
@DriftDatabase(
  tables: [
    Profiles,
    AppSettings,
    XpEvents,
    Subjects,
    StudySessions,
    CardProgressTable,
    WorkoutSessions,
    CheckIns,
    Habits,
    HabitChecks,
    Flashcards,
    Exams,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  @override
  int get schemaVersion => 9;

  /// How to update an existing database to the newest version.
  /// Version 2 (milestone 3) added the XP ledger.
  /// Version 3 (milestone 4) added subjects and study sessions.
  /// Version 4 (milestone 5) added Knowledge Card progress.
  /// Version 5 (milestone 6) added workouts.
  /// Version 6 added daily check-ins.
  /// Version 7 added personal habits.
  /// Version 8 added flashcards.
  /// Version 9 added exams.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(xpEvents);
      if (from < 3) {
        await m.createTable(subjects);
        await m.createTable(studySessions);
      }
      if (from < 4) await m.createTable(cardProgressTable);
      if (from < 5) await m.createTable(workoutSessions);
      if (from < 6) await m.createTable(checkIns);
      if (from < 7) {
        await m.createTable(habits);
        await m.createTable(habitChecks);
      }
      if (from < 8) await m.createTable(flashcards);
      if (from < 9) await m.createTable(exams);
    },
    // SQLite only checks "references" (foreign keys) when this is on.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Deletes every row in every table. Used by "Reset all data".
  Future<void> deleteEverything() => transaction(() async {
    // Children first, so foreign keys are never left pointing at nothing.
    for (final table in allTables.toList().reversed) {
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
