import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:student_system/app/app.dart';
import 'package:student_system/core/database/app_database.dart';
import 'package:student_system/core/database/database_provider.dart';
import 'package:student_system/core/time/clock.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';

/// A fresh database that lives only in memory, so every test starts clean.
AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

final sampleProfile = UserProfile(
  displayName: 'Sara',
  ageRange: AgeRange.age18to24,
  goals: const {Goal.study, Goal.fitness},
  fitnessLevel: FitnessLevel.beginner,
  equipment: const {Equipment.none},
  createdAt: DateTime.utc(2026, 12, 19),
);

/// Starts the real app on [db]. With [withProfile], onboarding is already
/// finished, as for a returning user.
Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  AppDatabase? db,
  bool withProfile = false,
  DateTime Function()? clock,
}) async {
  final database = db ?? memoryDatabase();
  if (withProfile) {
    await tester.runAsync(
      () => DriftProfileRepository(database).save(sampleProfile),
    );
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
      child: const StudentSystemApp(),
    ),
  );
  await settle(tester);
  return database;
}

/// Lets database work finish (it runs outside the test's fake clock), then
/// lets animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
  }
}

/// Finds a screen's title in the top bar (not the same word in the tab bar).
Finder appBarTitle(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle(); // let the scroll finish before tapping
  await tester.tap(find.text(text).last);
  await settle(tester);
}

/// A clock that only moves when a test says so.
class FakeClock {
  FakeClock(this.now);

  DateTime now;

  DateTime call() => now;

  void advance(Duration d) => now = now.add(d);
}
