import 'package:drift/drift.dart' show TableInfo;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_system/features/flashcards/data/flashcard_repository.dart';
import 'package:student_system/features/onboarding/application/onboarding_draft.dart';
import 'package:student_system/features/onboarding/data/profile_repository.dart';
import 'package:student_system/features/onboarding/domain/user_profile.dart';
import 'package:student_system/features/settings/data/settings_repository.dart';
import 'package:student_system/features/study/data/study_repository.dart';

import 'helpers.dart';

void main() {
  group('ProfileRepository', () {
    test('returns null before onboarding', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      expect(await DriftProfileRepository(db).load(), isNull);
    });

    test('saves and loads the same profile', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final repo = DriftProfileRepository(db);
      await repo.save(sampleProfile);
      expect(await repo.load(), sampleProfile);
    });

    test('saving again replaces the profile instead of adding one', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final repo = DriftProfileRepository(db);
      await repo.save(sampleProfile);
      final updated = UserProfile(
        ageRange: AgeRange.age35plus,
        createdAt: DateTime.utc(2026, 12, 20),
      );
      await repo.save(updated);
      expect(await repo.load(), updated);
      expect(await db.select(db.profiles).get(), hasLength(1));
    });
  });

  group('SettingsRepository', () {
    test('writes, reads and removes a setting', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final repo = DriftSettingsRepository(db);
      await repo.write('locale', 'ar');
      expect(await repo.read('locale'), 'ar');
      await repo.write('locale', 'en');
      expect(await repo.read('locale'), 'en');
      await repo.write('locale', null);
      expect(await repo.read('locale'), isNull);
    });

    test('reset deletes the profile and every setting', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      await DriftProfileRepository(db).save(sampleProfile);
      final settings = DriftSettingsRepository(db);
      await settings.write('locale', 'ar');

      await settings.resetAllData();

      expect(await DriftProfileRepository(db).load(), isNull);
      expect(await settings.read('locale'), isNull);
    });

    test(
      'reset empties every table, including subjects and flashcards',
      () async {
        final db = memoryDatabase();
        addTearDown(db.close);
        await DriftProfileRepository(db).save(sampleProfile);
        final subject = await DriftStudyRepository(db).addSubject('Maths', 0);
        await FlashcardRepository(db).add(
          subjectId: subject.id,
          question: 'What is 2 + 2?',
          answer: '4',
          now: DateTime(2026, 12, 20, 10),
        );
        expect(await db.select(db.flashcards).get(), hasLength(1));

        await DriftSettingsRepository(db).resetAllData();

        for (final TableInfo table in db.allTables) {
          expect(
            await db.select(table).get(),
            isEmpty,
            reason: '${table.actualTableName} should be empty',
          );
        }
      },
    );
  });

  group('OnboardingDraft', () {
    // A ProviderContainer runs providers without any screen.
    late ProviderContainer container;
    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());
    OnboardingDraftController edit() =>
        container.read(onboardingDraftProvider.notifier);
    OnboardingDraft draft() => container.read(onboardingDraftProvider);

    test('"No equipment" and real equipment exclude each other', () {
      edit().toggleEquipment(Equipment.bands);
      expect(draft().equipment, {Equipment.bands});
      edit().toggleEquipment(Equipment.none);
      expect(draft().equipment, {Equipment.none});
      edit().toggleEquipment(Equipment.gym);
      edit().toggleEquipment(Equipment.gym);
      expect(draft().equipment, {Equipment.none});
    });

    test('under 16 clears the age and blocks continuing', () {
      edit().chooseAge(AgeRange.age18to24);
      expect(draft().canContinueFromProfile, isTrue);
      edit().chooseUnder16();
      expect(draft().ageRange, isNull);
      expect(draft().canContinueFromProfile, isFalse);
    });

    test('a blank name is saved as no name', () {
      const blank = OnboardingDraft(
        displayName: '   ',
        ageRange: AgeRange.age16to17,
      );
      expect(blank.toProfile(DateTime.utc(2026)).displayName, isNull);
    });
  });
}
