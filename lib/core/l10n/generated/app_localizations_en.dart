// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Student System';

  @override
  String get motto => 'Learn. Understand. Apply. Evolve.';

  @override
  String get tabToday => 'Today';

  @override
  String get tabStudy => 'Study';

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabTrain => 'Train';

  @override
  String get tabProgress => 'Progress';

  @override
  String get todayDescription =>
      'Your daily quests, level and reviews will appear here.';

  @override
  String get studyDescription =>
      'Focus sessions and self-tests for your subjects.';

  @override
  String get learnDescription =>
      'Knowledge Cards that connect what you learn to what you do.';

  @override
  String get trainDescription =>
      'Workouts matched to your level and equipment.';

  @override
  String get progressDescription =>
      'Your XP, attributes and history over time.';

  @override
  String comingInMilestone(int number) {
    return 'Being built in milestone $number';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Same as device';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';
}
