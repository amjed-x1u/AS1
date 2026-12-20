import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Student System'**
  String get appTitle;

  /// No description provided for @motto.
  ///
  /// In en, this message translates to:
  /// **'Learn. Understand. Apply. Evolve.'**
  String get motto;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get tabStudy;

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get tabTrain;

  /// No description provided for @tabProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get tabProgress;

  /// No description provided for @todayDescription.
  ///
  /// In en, this message translates to:
  /// **'Your daily quests, level and reviews will appear here.'**
  String get todayDescription;

  /// No description provided for @studyDescription.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions and self-tests for your subjects.'**
  String get studyDescription;

  /// No description provided for @learnDescription.
  ///
  /// In en, this message translates to:
  /// **'Knowledge Cards that connect what you learn to what you do.'**
  String get learnDescription;

  /// No description provided for @trainDescription.
  ///
  /// In en, this message translates to:
  /// **'Workouts matched to your level and equipment.'**
  String get trainDescription;

  /// No description provided for @progressDescription.
  ///
  /// In en, this message translates to:
  /// **'Your XP, attributes and history over time.'**
  String get progressDescription;

  /// Shown on screens that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Being built in milestone {number}'**
  String comingInMilestone(int number);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @welcomeBody1.
  ///
  /// In en, this message translates to:
  /// **'Student System connects what you study with what you do, for your mind, your body and your habits.'**
  String get welcomeBody1;

  /// No description provided for @welcomeTitle2.
  ///
  /// In en, this message translates to:
  /// **'Knowledge becomes action'**
  String get welcomeTitle2;

  /// No description provided for @welcomeBody2.
  ///
  /// In en, this message translates to:
  /// **'Read a short idea, check what you understood, then try it in real life: a workout, a study technique or a small experiment.'**
  String get welcomeBody2;

  /// No description provided for @welcomeTitle3.
  ///
  /// In en, this message translates to:
  /// **'Progress that means something'**
  String get welcomeTitle3;

  /// No description provided for @welcomeBody3.
  ///
  /// In en, this message translates to:
  /// **'You earn XP for real effort only. Rest days never cost you anything.'**
  String get welcomeBody3;

  /// No description provided for @notMedicalAdvice.
  ///
  /// In en, this message translates to:
  /// **'Student System shares general information. It is not medical advice.'**
  String get notMedicalAdvice;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get profileTitle;

  /// No description provided for @profileNameLabel.
  ///
  /// In en, this message translates to:
  /// **'What should we call you? (optional)'**
  String get profileNameLabel;

  /// No description provided for @profileAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your age'**
  String get profileAgeLabel;

  /// No description provided for @ageUnder16.
  ///
  /// In en, this message translates to:
  /// **'Under 16'**
  String get ageUnder16;

  /// No description provided for @age16to17.
  ///
  /// In en, this message translates to:
  /// **'16 to 17'**
  String get age16to17;

  /// No description provided for @age18to24.
  ///
  /// In en, this message translates to:
  /// **'18 to 24'**
  String get age18to24;

  /// No description provided for @age25to34.
  ///
  /// In en, this message translates to:
  /// **'25 to 34'**
  String get age25to34;

  /// No description provided for @age35plus.
  ///
  /// In en, this message translates to:
  /// **'35 or older'**
  String get age35plus;

  /// No description provided for @under16Notice.
  ///
  /// In en, this message translates to:
  /// **'Student System is for people aged 16 and over for now. A version designed for younger students is planned.'**
  String get under16Notice;

  /// No description provided for @profileGoalsLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you want to improve? (optional)'**
  String get profileGoalsLabel;

  /// No description provided for @goalStudy.
  ///
  /// In en, this message translates to:
  /// **'Study better'**
  String get goalStudy;

  /// No description provided for @goalFitness.
  ///
  /// In en, this message translates to:
  /// **'Get fitter'**
  String get goalFitness;

  /// No description provided for @goalMind.
  ///
  /// In en, this message translates to:
  /// **'Sharpen my mind'**
  String get goalMind;

  /// No description provided for @goalHabits.
  ///
  /// In en, this message translates to:
  /// **'Build better habits'**
  String get goalHabits;

  /// No description provided for @profileFitnessLabel.
  ///
  /// In en, this message translates to:
  /// **'Your fitness level'**
  String get profileFitnessLabel;

  /// No description provided for @fitnessBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get fitnessBeginner;

  /// No description provided for @fitnessIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get fitnessIntermediate;

  /// No description provided for @fitnessAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get fitnessAdvanced;

  /// No description provided for @profileEquipmentLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment you can use'**
  String get profileEquipmentLabel;

  /// No description provided for @equipmentNone.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get equipmentNone;

  /// No description provided for @equipmentDumbbells.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get equipmentDumbbells;

  /// No description provided for @equipmentPullUpBar.
  ///
  /// In en, this message translates to:
  /// **'Pull-up bar'**
  String get equipmentPullUpBar;

  /// No description provided for @equipmentBands.
  ///
  /// In en, this message translates to:
  /// **'Resistance bands'**
  String get equipmentBands;

  /// No description provided for @equipmentGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get equipmentGym;

  /// No description provided for @safetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you exercise'**
  String get safetyTitle;

  /// No description provided for @safetyIntro.
  ///
  /// In en, this message translates to:
  /// **'Two quick questions help us keep workouts safe for you.'**
  String get safetyIntro;

  /// No description provided for @safetyQuestionDoctor.
  ///
  /// In en, this message translates to:
  /// **'Has a doctor told you to avoid exercise, or that you have a heart condition?'**
  String get safetyQuestionDoctor;

  /// No description provided for @safetyQuestionSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Do you feel chest pain, faintness or dizziness during physical activity?'**
  String get safetyQuestionSymptoms;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @safetyRestrictedNotice.
  ///
  /// In en, this message translates to:
  /// **'We will suggest gentle activity only. Please talk to a doctor or qualified professional before starting harder exercise.'**
  String get safetyRestrictedNotice;

  /// No description provided for @settingsProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get settingsProfile;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @privacyLocal.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored only on this device. Nothing is sent to a server.'**
  String get privacyLocal;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get resetData;

  /// No description provided for @resetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all your data?'**
  String get resetConfirmTitle;

  /// No description provided for @resetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your profile, settings, XP, study sessions, workouts, card progress, check-ins, habits and flashcards will be removed from this device. This cannot be undone. To keep a copy, tap \"Copy backup\" first.'**
  String get resetConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No name set'**
  String get noName;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @xpProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {needed} XP to level {next}'**
  String xpProgress(int current, int needed, int next);

  /// No description provided for @totalXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP in total'**
  String totalXp(int xp);

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active days yet} =1{1 active day} other{{count} active days}}'**
  String activeDays(int count);

  /// No description provided for @attributesTitle.
  ///
  /// In en, this message translates to:
  /// **'Attributes'**
  String get attributesTitle;

  /// No description provided for @attrIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get attrIntelligence;

  /// No description provided for @attrStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get attrStrength;

  /// No description provided for @attrEndurance.
  ///
  /// In en, this message translates to:
  /// **'Endurance'**
  String get attrEndurance;

  /// No description provided for @attrFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get attrFocus;

  /// No description provided for @attrDiscipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get attrDiscipline;

  /// No description provided for @attrConsistency.
  ///
  /// In en, this message translates to:
  /// **'Consistency'**
  String get attrConsistency;

  /// No description provided for @xpHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How you earn XP'**
  String get xpHowTitle;

  /// No description provided for @xpHow1.
  ///
  /// In en, this message translates to:
  /// **'Study sessions, workouts, Knowledge Cards and daily quests earn XP.'**
  String get xpHow1;

  /// No description provided for @xpHow2.
  ///
  /// In en, this message translates to:
  /// **'Each activity pays once, with fair daily limits.'**
  String get xpHow2;

  /// No description provided for @xpHow3.
  ///
  /// In en, this message translates to:
  /// **'Rest days never remove XP or attribute points.'**
  String get xpHow3;

  /// No description provided for @studyTodayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min focused today'**
  String studyTodayMinutes(int minutes);

  /// No description provided for @studyTodaySessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions yet} =1{1 session} other{{count} sessions}}'**
  String studyTodaySessions(int count);

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your subjects'**
  String get subjectsTitle;

  /// No description provided for @addSubject.
  ///
  /// In en, this message translates to:
  /// **'Add subject'**
  String get addSubject;

  /// No description provided for @editSubject.
  ///
  /// In en, this message translates to:
  /// **'Edit subject'**
  String get editSubject;

  /// No description provided for @subjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get subjectNameLabel;

  /// No description provided for @subjectColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get subjectColorLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @noSubjects.
  ///
  /// In en, this message translates to:
  /// **'Add your first subject, then tap it to start a focus session.'**
  String get noSubjects;

  /// No description provided for @tapToFocus.
  ///
  /// In en, this message translates to:
  /// **'Tap to start a focus session'**
  String get tapToFocus;

  /// No description provided for @focusLengthTitle.
  ///
  /// In en, this message translates to:
  /// **'How long will you focus?'**
  String get focusLengthTitle;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @focusTip.
  ///
  /// In en, this message translates to:
  /// **'Put your phone out of reach and choose one task before you start.'**
  String get focusTip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @finishEarly.
  ///
  /// In en, this message translates to:
  /// **'Finish now'**
  String get finishEarly;

  /// No description provided for @cancelSession.
  ///
  /// In en, this message translates to:
  /// **'Cancel session'**
  String get cancelSession;

  /// No description provided for @cancelSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this session?'**
  String get cancelSessionTitle;

  /// No description provided for @cancelSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Your time so far will not be saved.'**
  String get cancelSessionBody;

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get keepGoing;

  /// No description provided for @pausedLabel.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get pausedLabel;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you remember?'**
  String get checkoutTitle;

  /// No description provided for @checkoutFocused.
  ///
  /// In en, this message translates to:
  /// **'You focused for {minutes} min.'**
  String checkoutFocused(int minutes);

  /// No description provided for @recallPrompt.
  ///
  /// In en, this message translates to:
  /// **'Without looking at your notes, write 3 things you remember from this session.'**
  String get recallPrompt;

  /// No description provided for @recallWhy.
  ///
  /// In en, this message translates to:
  /// **'Recalling from memory (retrieval practice) helps you remember longer than rereading. This is well established by research.'**
  String get recallWhy;

  /// No description provided for @ratingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How well did you understand today\'s work?'**
  String get ratingPrompt;

  /// No description provided for @ratingLow.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get ratingLow;

  /// No description provided for @ratingHigh.
  ///
  /// In en, this message translates to:
  /// **'Very well'**
  String get ratingHigh;

  /// No description provided for @saveSession.
  ///
  /// In en, this message translates to:
  /// **'Save session'**
  String get saveSession;

  /// No description provided for @doneTitle.
  ///
  /// In en, this message translates to:
  /// **'Session saved'**
  String get doneTitle;

  /// No description provided for @xpGained.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpGained(int xp);

  /// No description provided for @xpFocusLine.
  ///
  /// In en, this message translates to:
  /// **'Focus: +{xp} XP'**
  String xpFocusLine(int xp);

  /// No description provided for @xpSelfTestLine.
  ///
  /// In en, this message translates to:
  /// **'Self-test: +{xp} XP'**
  String xpSelfTestLine(int xp);

  /// No description provided for @xpTooShort.
  ///
  /// In en, this message translates to:
  /// **'Sessions shorter than 10 minutes are saved but do not earn XP.'**
  String get xpTooShort;

  /// No description provided for @xpDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached today\'s limit of 4 rewarded focus sessions. Rest is part of learning too.'**
  String get xpDailyLimit;

  /// No description provided for @xpNoSelfTest.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters next time to earn self-test XP.'**
  String get xpNoSelfTest;

  /// No description provided for @backToStudy.
  ///
  /// In en, this message translates to:
  /// **'Back to Study'**
  String get backToStudy;

  /// No description provided for @learnIntro.
  ///
  /// In en, this message translates to:
  /// **'Short ideas from science, each linked to something you can do today.'**
  String get learnIntro;

  /// No description provided for @reviewsDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card to review} other{{count} cards to review}}'**
  String reviewsDue(int count);

  /// No description provided for @reviewsDueBody.
  ///
  /// In en, this message translates to:
  /// **'A quick recall now helps you keep what you learned.'**
  String get reviewsDueBody;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get startReview;

  /// No description provided for @cardStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get cardStatusNew;

  /// No description provided for @cardStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Review due'**
  String get cardStatusDue;

  /// No description provided for @cardStatusReviewing.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get cardStatusReviewing;

  /// No description provided for @cardStatusMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get cardStatusMastered;

  /// No description provided for @cardMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min read'**
  String cardMinutes(int minutes);

  /// No description provided for @evidenceEstablished.
  ///
  /// In en, this message translates to:
  /// **'Well established'**
  String get evidenceEstablished;

  /// No description provided for @evidenceEmerging.
  ///
  /// In en, this message translates to:
  /// **'Emerging evidence'**
  String get evidenceEmerging;

  /// No description provided for @evidenceHypothesis.
  ///
  /// In en, this message translates to:
  /// **'Hypothesis'**
  String get evidenceHypothesis;

  /// No description provided for @stepRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get stepRead;

  /// No description provided for @stepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get stepCheck;

  /// No description provided for @stepAct.
  ///
  /// In en, this message translates to:
  /// **'Act'**
  String get stepAct;

  /// No description provided for @stepReflect.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get stepReflect;

  /// No description provided for @checkUnderstanding.
  ///
  /// In en, this message translates to:
  /// **'I read it, check my understanding'**
  String get checkUnderstanding;

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct.'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite.'**
  String get answerWrong;

  /// No description provided for @continueToAction.
  ///
  /// In en, this message translates to:
  /// **'Continue to the action'**
  String get continueToAction;

  /// No description provided for @actionTitle.
  ///
  /// In en, this message translates to:
  /// **'Put it into action'**
  String get actionTitle;

  /// No description provided for @actionMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} minutes'**
  String actionMinutes(int minutes);

  /// No description provided for @gentleNote.
  ///
  /// In en, this message translates to:
  /// **'This is the gentler version, based on your safety check.'**
  String get gentleNote;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'I did it'**
  String get actionDone;

  /// No description provided for @actionLater.
  ///
  /// In en, this message translates to:
  /// **'I\'ll do it later'**
  String get actionLater;

  /// No description provided for @reflectHint.
  ///
  /// In en, this message translates to:
  /// **'Write a few sentences. At least 10 characters earn reflection XP.'**
  String get reflectHint;

  /// No description provided for @finishCard.
  ///
  /// In en, this message translates to:
  /// **'Finish card'**
  String get finishCard;

  /// No description provided for @cardDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Card complete'**
  String get cardDoneTitle;

  /// No description provided for @xpActionLine.
  ///
  /// In en, this message translates to:
  /// **'Action: +{xp} XP'**
  String xpActionLine(int xp);

  /// No description provided for @xpReflectionLine.
  ///
  /// In en, this message translates to:
  /// **'Reflection: +{xp} XP'**
  String xpReflectionLine(int xp);

  /// No description provided for @xpNoReflection.
  ///
  /// In en, this message translates to:
  /// **'Write at least 10 characters next time to earn reflection XP.'**
  String get xpNoReflection;

  /// No description provided for @nextReviewOn.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String nextReviewOn(String date);

  /// No description provided for @backToLearn.
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get backToLearn;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesTitle;

  /// No description provided for @yourReflection.
  ///
  /// In en, this message translates to:
  /// **'Your reflection'**
  String get yourReflection;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer from memory. You will see the results at the end.'**
  String get reviewIntro;

  /// No description provided for @checkAnswers.
  ///
  /// In en, this message translates to:
  /// **'Check answers'**
  String get checkAnswers;

  /// No description provided for @reviewPassed.
  ///
  /// In en, this message translates to:
  /// **'All correct. The next review comes after a longer gap.'**
  String get reviewPassed;

  /// No description provided for @reviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Some answers were wrong. This card will come back sooner, which is how memory gets stronger.'**
  String get reviewFailed;

  /// No description provided for @reviewMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered. You passed all five reviews.'**
  String get reviewMastered;

  /// No description provided for @xpReviewLine.
  ///
  /// In en, this message translates to:
  /// **'Review: +{xp} XP'**
  String xpReviewLine(int xp);

  /// No description provided for @reviewSteps.
  ///
  /// In en, this message translates to:
  /// **'Reviews passed: {step} of 5'**
  String reviewSteps(int step);

  /// No description provided for @cardNotFound.
  ///
  /// In en, this message translates to:
  /// **'This card was not found.'**
  String get cardNotFound;

  /// No description provided for @openLearn.
  ///
  /// In en, this message translates to:
  /// **'Open Learn'**
  String get openLearn;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @trainSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested for you'**
  String get trainSuggested;

  /// No description provided for @trainAllPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans that fit you'**
  String get trainAllPlans;

  /// No description provided for @trainWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No workouts yet this week} =1{1 workout this week} other{{count} workouts this week}}'**
  String trainWeek(int count);

  /// No description provided for @trainTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s workout is done. Rest helps your muscles adapt.'**
  String get trainTodayDone;

  /// No description provided for @trainXpNote.
  ///
  /// In en, this message translates to:
  /// **'One workout a day earns XP. Rest days never take XP away.'**
  String get trainXpNote;

  /// No description provided for @trainRestricted.
  ///
  /// In en, this message translates to:
  /// **'Because of your safety check, only gentle plans are shown. Please ask a doctor or physiotherapist before harder training.'**
  String get trainRestricted;

  /// No description provided for @trainNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans match your equipment yet.'**
  String get trainNoPlans;

  /// No description provided for @workoutMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String workoutMinutes(int minutes);

  /// No description provided for @workoutSets.
  ///
  /// In en, this message translates to:
  /// **'{count} sets'**
  String workoutSets(int count);

  /// No description provided for @gentleLabel.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get gentleLabel;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @workoutSafety.
  ///
  /// In en, this message translates to:
  /// **'Warm up by starting slowly. Stop if you feel sharp pain, dizziness or chest pain.'**
  String get workoutSafety;

  /// No description provided for @exerciseOf.
  ///
  /// In en, this message translates to:
  /// **'Exercise {current} of {total}'**
  String exerciseOf(int current, int total);

  /// No description provided for @setOf.
  ///
  /// In en, this message translates to:
  /// **'Set {current} of {total}'**
  String setOf(int current, int total);

  /// No description provided for @repsTarget.
  ///
  /// In en, this message translates to:
  /// **'{reps} reps'**
  String repsTarget(int reps);

  /// No description provided for @secondsTarget.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String secondsTarget(int seconds);

  /// No description provided for @setDone.
  ///
  /// In en, this message translates to:
  /// **'Set done'**
  String get setDone;

  /// No description provided for @restTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get restTitle;

  /// No description provided for @restSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip rest'**
  String get restSkip;

  /// No description provided for @nextUp.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextUp(String name);

  /// No description provided for @skipExercise.
  ///
  /// In en, this message translates to:
  /// **'Skip exercise'**
  String get skipExercise;

  /// No description provided for @stopWorkout.
  ///
  /// In en, this message translates to:
  /// **'Stop workout'**
  String get stopWorkout;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get summaryTitle;

  /// No description provided for @effortLabel.
  ///
  /// In en, this message translates to:
  /// **'Effort: {value} of 10'**
  String effortLabel(int value);

  /// No description provided for @effortHint.
  ///
  /// In en, this message translates to:
  /// **'1 is very easy, 10 is the hardest you can do.'**
  String get effortHint;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesHint;

  /// No description provided for @saveWorkout.
  ///
  /// In en, this message translates to:
  /// **'Save workout'**
  String get saveWorkout;

  /// No description provided for @setsDoneLine.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} sets done'**
  String setsDoneLine(int done, int total);

  /// No description provided for @workoutSaved.
  ///
  /// In en, this message translates to:
  /// **'Workout saved'**
  String get workoutSaved;

  /// No description provided for @xpWorkoutLine.
  ///
  /// In en, this message translates to:
  /// **'Workout: +{xp} XP'**
  String xpWorkoutLine(int xp);

  /// No description provided for @xpWorkoutTooShort.
  ///
  /// In en, this message translates to:
  /// **'Finish at least half the sets, over at least half the planned time, to earn workout XP. The workout is still saved.'**
  String get xpWorkoutTooShort;

  /// No description provided for @xpWorkoutLimit.
  ///
  /// In en, this message translates to:
  /// **'You already earned workout XP today. Rest is part of training too.'**
  String get xpWorkoutLimit;

  /// No description provided for @backToTrain.
  ///
  /// In en, this message translates to:
  /// **'Back to Train'**
  String get backToTrain;

  /// No description provided for @leaveWorkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the workout?'**
  String get leaveWorkoutTitle;

  /// No description provided for @leaveWorkoutBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing from this workout will be saved. To save what you did, use Stop workout.'**
  String get leaveWorkoutBody;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @questsTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s quests'**
  String get questsTitle;

  /// No description provided for @questLearnCard.
  ///
  /// In en, this message translates to:
  /// **'Complete a Knowledge Card'**
  String get questLearnCard;

  /// No description provided for @questLearnCardHint.
  ///
  /// In en, this message translates to:
  /// **'Read, check, act and reflect.'**
  String get questLearnCardHint;

  /// No description provided for @questReviewCard.
  ///
  /// In en, this message translates to:
  /// **'Pass a card review'**
  String get questReviewCard;

  /// No description provided for @questReviewCardHint.
  ///
  /// In en, this message translates to:
  /// **'Answer a due review from memory.'**
  String get questReviewCardHint;

  /// No description provided for @questFocus25.
  ///
  /// In en, this message translates to:
  /// **'Focus for 25 minutes'**
  String get questFocus25;

  /// No description provided for @questFocus25Hint.
  ///
  /// In en, this message translates to:
  /// **'One focus session of at least 25 minutes.'**
  String get questFocus25Hint;

  /// No description provided for @questSelfTest.
  ///
  /// In en, this message translates to:
  /// **'Test yourself after studying'**
  String get questSelfTest;

  /// No description provided for @questSelfTestHint.
  ///
  /// In en, this message translates to:
  /// **'Write what you remember after a focus session.'**
  String get questSelfTestHint;

  /// No description provided for @questWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish a workout'**
  String get questWorkout;

  /// No description provided for @questWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'At least half the sets of any plan.'**
  String get questWorkoutHint;

  /// No description provided for @questGo.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get questGo;

  /// No description provided for @questClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim +20 XP'**
  String get questClaim;

  /// No description provided for @questClaimed.
  ///
  /// In en, this message translates to:
  /// **'+20 XP claimed'**
  String get questClaimed;

  /// No description provided for @questsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All quests done. See you tomorrow!'**
  String get questsAllDone;

  /// No description provided for @questsNote.
  ///
  /// In en, this message translates to:
  /// **'Missed quests never cost anything. New quests come every day.'**
  String get questsNote;

  /// No description provided for @todayStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Today so far'**
  String get todayStatsTitle;

  /// No description provided for @statXpToday.
  ///
  /// In en, this message translates to:
  /// **'XP today'**
  String get statXpToday;

  /// No description provided for @statFocusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Focus min'**
  String get statFocusMinutes;

  /// No description provided for @statQuests.
  ///
  /// In en, this message translates to:
  /// **'Quests'**
  String get statQuests;

  /// No description provided for @questsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String questsProgress(int done, int total);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'XP over time'**
  String get historyTitle;

  /// No description provided for @range7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get range7;

  /// No description provided for @range30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get range30;

  /// No description provided for @historyTotal.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP in this period'**
  String historyTotal(int xp);

  /// No description provided for @chartSemantics.
  ///
  /// In en, this message translates to:
  /// **'XP per day for the last {days} days, {xp} XP in total'**
  String chartSemantics(int days, int xp);

  /// No description provided for @totalsTitle.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get totalsTitle;

  /// No description provided for @totalFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get totalFocus;

  /// No description provided for @totalSessions.
  ///
  /// In en, this message translates to:
  /// **'Focus sessions'**
  String get totalSessions;

  /// No description provided for @totalWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get totalWorkouts;

  /// No description provided for @totalCardsLearned.
  ///
  /// In en, this message translates to:
  /// **'Cards learned'**
  String get totalCardsLearned;

  /// No description provided for @totalCardsMastered.
  ///
  /// In en, this message translates to:
  /// **'Cards mastered'**
  String get totalCardsMastered;

  /// No description provided for @recentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentTitle;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your rewards will appear here.'**
  String get recentEmpty;

  /// No description provided for @activityFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get activityFocus;

  /// No description provided for @activitySelfTest.
  ///
  /// In en, this message translates to:
  /// **'Self-test'**
  String get activitySelfTest;

  /// No description provided for @activityWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get activityWorkout;

  /// No description provided for @activityCardAction.
  ///
  /// In en, this message translates to:
  /// **'Card action'**
  String get activityCardAction;

  /// No description provided for @activityReflection.
  ///
  /// In en, this message translates to:
  /// **'Reflection'**
  String get activityReflection;

  /// No description provided for @activityCardReview.
  ///
  /// In en, this message translates to:
  /// **'Card review'**
  String get activityCardReview;

  /// No description provided for @activityQuest.
  ///
  /// In en, this message translates to:
  /// **'Daily quest'**
  String get activityQuest;

  /// No description provided for @totalActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get totalActiveDays;

  /// No description provided for @deleteSubject.
  ///
  /// In en, this message translates to:
  /// **'Delete subject'**
  String get deleteSubject;

  /// No description provided for @deleteSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteSubjectTitle(String name);

  /// No description provided for @deleteSubjectBody.
  ///
  /// In en, this message translates to:
  /// **'Its focus sessions and flashcards are deleted too. XP you already earned stays.'**
  String get deleteSubjectBody;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @cautionSwitch.
  ///
  /// In en, this message translates to:
  /// **'Exercise with caution'**
  String get cautionSwitch;

  /// No description provided for @cautionSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'Turn this on if a doctor told you to limit exercise, or you feel chest pain, faintness or dizziness when active. You will only get gentle plans.'**
  String get cautionSwitchBody;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @questBonus.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP · {attribute}'**
  String questBonus(int xp, String attribute);

  /// No description provided for @topicAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get topicAll;

  /// No description provided for @topicLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get topicLearning;

  /// No description provided for @topicBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get topicBody;

  /// No description provided for @topicHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get topicHealth;

  /// No description provided for @topicMind.
  ///
  /// In en, this message translates to:
  /// **'Mind'**
  String get topicMind;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsCount.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsCount(int unlocked, int total);

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked: {name}'**
  String achievementUnlocked(String name);

  /// No description provided for @achFirstCard.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get achFirstCard;

  /// No description provided for @achFirstCardHint.
  ///
  /// In en, this message translates to:
  /// **'Complete your first Knowledge Card.'**
  String get achFirstCardHint;

  /// No description provided for @achFiveCards.
  ///
  /// In en, this message translates to:
  /// **'Curious mind'**
  String get achFiveCards;

  /// No description provided for @achFiveCardsHint.
  ///
  /// In en, this message translates to:
  /// **'Complete 5 Knowledge Cards.'**
  String get achFiveCardsHint;

  /// No description provided for @achFirstMastery.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get achFirstMastery;

  /// No description provided for @achFirstMasteryHint.
  ///
  /// In en, this message translates to:
  /// **'Pass all 5 reviews of one card.'**
  String get achFirstMasteryHint;

  /// No description provided for @achFirstFocus.
  ///
  /// In en, this message translates to:
  /// **'In the zone'**
  String get achFirstFocus;

  /// No description provided for @achFirstFocusHint.
  ///
  /// In en, this message translates to:
  /// **'Finish a focus session that earns XP.'**
  String get achFirstFocusHint;

  /// No description provided for @achTenFocus.
  ///
  /// In en, this message translates to:
  /// **'Deep worker'**
  String get achTenFocus;

  /// No description provided for @achTenFocusHint.
  ///
  /// In en, this message translates to:
  /// **'Finish 10 focus sessions that earn XP.'**
  String get achTenFocusHint;

  /// No description provided for @achFiveSelfTests.
  ///
  /// In en, this message translates to:
  /// **'Self-tester'**
  String get achFiveSelfTests;

  /// No description provided for @achFiveSelfTestsHint.
  ///
  /// In en, this message translates to:
  /// **'Write 5 self-tests after studying.'**
  String get achFiveSelfTestsHint;

  /// No description provided for @achFirstWorkout.
  ///
  /// In en, this message translates to:
  /// **'First sweat'**
  String get achFirstWorkout;

  /// No description provided for @achFirstWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'Finish your first workout.'**
  String get achFirstWorkoutHint;

  /// No description provided for @achTenWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Strong habit'**
  String get achTenWorkouts;

  /// No description provided for @achTenWorkoutsHint.
  ///
  /// In en, this message translates to:
  /// **'Finish 10 workouts.'**
  String get achTenWorkoutsHint;

  /// No description provided for @achFiveReviews.
  ///
  /// In en, this message translates to:
  /// **'Memory keeper'**
  String get achFiveReviews;

  /// No description provided for @achFiveReviewsHint.
  ///
  /// In en, this message translates to:
  /// **'Pass 5 card reviews.'**
  String get achFiveReviewsHint;

  /// No description provided for @achAllQuests.
  ///
  /// In en, this message translates to:
  /// **'Full day'**
  String get achAllQuests;

  /// No description provided for @achAllQuestsHint.
  ///
  /// In en, this message translates to:
  /// **'Claim all 3 quests in one day.'**
  String get achAllQuestsHint;

  /// No description provided for @achSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Week of effort'**
  String get achSevenDays;

  /// No description provided for @achSevenDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Be active on 7 different days. They do not need to be in a row.'**
  String get achSevenDaysHint;

  /// No description provided for @achLevelThree.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get achLevelThree;

  /// No description provided for @achLevelThreeHint.
  ///
  /// In en, this message translates to:
  /// **'Reach level 3.'**
  String get achLevelThreeHint;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get checkInTitle;

  /// No description provided for @checkInPrompt.
  ///
  /// In en, this message translates to:
  /// **'How are you today? It takes about 20 seconds.'**
  String get checkInPrompt;

  /// No description provided for @checkInStart.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkInStart;

  /// No description provided for @checkInEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get checkInEdit;

  /// No description provided for @checkInDoneLine.
  ///
  /// In en, this message translates to:
  /// **'You checked in today.'**
  String get checkInDoneLine;

  /// No description provided for @checkInMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get checkInMood;

  /// No description provided for @checkInEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get checkInEnergy;

  /// No description provided for @checkInSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep last night'**
  String get checkInSleep;

  /// No description provided for @score1.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get score1;

  /// No description provided for @score2.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get score2;

  /// No description provided for @score3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get score3;

  /// No description provided for @score4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get score4;

  /// No description provided for @score5.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get score5;

  /// No description provided for @checkInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything on your mind? (optional)'**
  String get checkInNoteHint;

  /// No description provided for @checkInSave.
  ///
  /// In en, this message translates to:
  /// **'Save check-in'**
  String get checkInSave;

  /// No description provided for @checkInSavedXp.
  ///
  /// In en, this message translates to:
  /// **'Saved. +{xp} XP'**
  String checkInSavedXp(int xp);

  /// No description provided for @checkInUpdated.
  ///
  /// In en, this message translates to:
  /// **'Today\'s check-in is updated.'**
  String get checkInUpdated;

  /// No description provided for @checkInPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay on this device. They help you notice patterns. They are not a health test.'**
  String get checkInPrivacy;

  /// No description provided for @checkInSupport.
  ///
  /// In en, this message translates to:
  /// **'You have had several low days this week. Talking to someone you trust, like a friend, family member, teacher or doctor, can help. If you are in danger, call your local emergency number.'**
  String get checkInSupport;

  /// No description provided for @checkInWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-ins this week'**
  String get checkInWeekTitle;

  /// No description provided for @checkInWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'No check-ins this week yet. Check in from the Today tab.'**
  String get checkInWeekEmpty;

  /// No description provided for @checkInCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 7 days'**
  String checkInCount(int count);

  /// No description provided for @checkInAverages.
  ///
  /// In en, this message translates to:
  /// **'Average out of 5: mood {mood}, energy {energy}, sleep {sleep}'**
  String checkInAverages(String mood, String energy, String sleep);

  /// No description provided for @activityCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get activityCheckIn;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'My habits'**
  String get habitsTitle;

  /// No description provided for @habitsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Pick one small thing to do every day, like \"Read 10 pages\" or \"Drink water after waking up\".'**
  String get habitsEmpty;

  /// No description provided for @habitAdd.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get habitAdd;

  /// No description provided for @habitEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitEdit;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habitNameLabel;

  /// No description provided for @habitDays.
  ///
  /// In en, this message translates to:
  /// **'{count} of 7 days this week'**
  String habitDays(int count);

  /// No description provided for @habitXp.
  ///
  /// In en, this message translates to:
  /// **'Done. +{xp} XP'**
  String habitXp(int xp);

  /// No description provided for @habitLimit.
  ///
  /// In en, this message translates to:
  /// **'Done. Habits earn XP for up to 3 a day.'**
  String get habitLimit;

  /// No description provided for @habitDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String habitDeleteTitle(String name);

  /// No description provided for @habitDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Its ticks are deleted. XP you already earned stays.'**
  String get habitDeleteBody;

  /// No description provided for @habitDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete habit'**
  String get habitDelete;

  /// No description provided for @habitsMax.
  ///
  /// In en, this message translates to:
  /// **'You have 5 habits. A few habits are easier to keep than many.'**
  String get habitsMax;

  /// No description provided for @activityHabit.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get activityHabit;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @backupCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy backup'**
  String get backupCopy;

  /// No description provided for @backupCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Copies all your data as text. Paste it somewhere safe, like a note to yourself.'**
  String get backupCopyHint;

  /// No description provided for @backupCopied.
  ///
  /// In en, this message translates to:
  /// **'Backup copied. It includes your notes, so keep it private.'**
  String get backupCopied;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces the data on this device with a backup.'**
  String get backupRestoreHint;

  /// No description provided for @backupPasteLabel.
  ///
  /// In en, this message translates to:
  /// **'Paste your backup here'**
  String get backupPasteLabel;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Paste the backup text you copied earlier. Everything on this device will be replaced by it.'**
  String get backupRestoreBody;

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreButton;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your current data on this device will be deleted and replaced by the backup. This cannot be undone.'**
  String get backupConfirmBody;

  /// No description provided for @backupReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplace;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @backupErrorNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This text is not a Student System backup, or part of it is missing.'**
  String get backupErrorNotBackup;

  /// No description provided for @backupErrorTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of the app. Update the app first.'**
  String get backupErrorTooNew;

  /// No description provided for @backupCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copying did not work here. Try again, or use another browser.'**
  String get backupCopyFailed;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly goals'**
  String get goalsTitle;

  /// No description provided for @goalsWindow.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get goalsWindow;

  /// No description provided for @goalsMet.
  ///
  /// In en, this message translates to:
  /// **'{met} of {total} met'**
  String goalsMet(int met, int total);

  /// No description provided for @goalsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goals'**
  String get goalsEdit;

  /// No description provided for @goalFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes'**
  String get goalFocus;

  /// No description provided for @goalWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get goalWorkouts;

  /// No description provided for @goalActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get goalActiveDays;

  /// No description provided for @goalValue.
  ///
  /// In en, this message translates to:
  /// **'{done} / {goal}'**
  String goalValue(int done, int goal);

  /// No description provided for @goalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get goalNone;

  /// No description provided for @goalsNote.
  ///
  /// In en, this message translates to:
  /// **'Goals help you plan. They give no XP, and missing one costs nothing.'**
  String get goalsNote;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity calendar'**
  String get calendarTitle;

  /// No description provided for @calendarSemantics.
  ///
  /// In en, this message translates to:
  /// **'Active on {active} of the last {days} days'**
  String calendarSemantics(int active, int days);

  /// No description provided for @calendarLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get calendarLess;

  /// No description provided for @calendarMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get calendarMore;

  /// No description provided for @breakStart.
  ///
  /// In en, this message translates to:
  /// **'Take a {minutes}-minute break'**
  String breakStart(int minutes);

  /// No description provided for @breakTitle.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakTitle;

  /// No description provided for @breakTip.
  ///
  /// In en, this message translates to:
  /// **'Stand up, stretch or get some water. Leave your phone where it is.'**
  String get breakTip;

  /// No description provided for @breakOver.
  ///
  /// In en, this message translates to:
  /// **'Break over. Ready for the next session?'**
  String get breakOver;

  /// No description provided for @nextSession.
  ///
  /// In en, this message translates to:
  /// **'Start next session'**
  String get nextSession;

  /// No description provided for @subjectWeekMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min in the last 7 days'**
  String subjectWeekMinutes(int minutes);

  /// No description provided for @breakMoves.
  ///
  /// In en, this message translates to:
  /// **'Do the 5-minute study break moves'**
  String get breakMoves;

  /// No description provided for @searchCards.
  ///
  /// In en, this message translates to:
  /// **'Search cards'**
  String get searchCards;

  /// No description provided for @noCardsFound.
  ///
  /// In en, this message translates to:
  /// **'No cards match your search.'**
  String get noCardsFound;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @focusStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Your {subject} session is still open'**
  String focusStillOpen(String subject);

  /// No description provided for @focusFinishFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish or cancel your {subject} session first.'**
  String focusFinishFirst(String subject);

  /// No description provided for @planFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get planFilterAll;

  /// No description provided for @planFilterShort.
  ///
  /// In en, this message translates to:
  /// **'15 min or less'**
  String get planFilterShort;

  /// No description provided for @planFilterStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get planFilterStrength;

  /// No description provided for @planFilterCardio.
  ///
  /// In en, this message translates to:
  /// **'Cardio'**
  String get planFilterCardio;

  /// No description provided for @planFilterGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get planFilterGentle;

  /// No description provided for @trainNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No other plans of this kind fit your level and equipment yet.'**
  String get trainNoMatch;

  /// No description provided for @subjectHistory.
  ///
  /// In en, this message translates to:
  /// **'Past sessions'**
  String get subjectHistory;

  /// No description provided for @subjectHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet. Finished focus sessions and the notes you write from memory will show here.'**
  String get subjectHistoryEmpty;

  /// No description provided for @subjectHistoryTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions · {minutes} min in total'**
  String subjectHistoryTotal(int count, int minutes);

  /// No description provided for @sessionFocused.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min focused'**
  String sessionFocused(int minutes);

  /// No description provided for @sessionRating.
  ///
  /// In en, this message translates to:
  /// **'Understanding: {rating} of 5'**
  String sessionRating(int rating);

  /// No description provided for @sessionNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes written'**
  String get sessionNoNotes;

  /// No description provided for @planLastDone.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Done today} =1{Done yesterday} other{Last done {days} days ago}}'**
  String planLastDone(int days);

  /// No description provided for @pastWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Past workouts'**
  String get pastWorkouts;

  /// No description provided for @pastWorkoutsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No workouts yet. Finished workouts, your effort and notes will show here.'**
  String get pastWorkoutsEmpty;

  /// No description provided for @workoutSetsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {planned} sets'**
  String workoutSetsDone(int done, int planned);

  /// No description provided for @flashcards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcards;

  /// No description provided for @flashcardsIntro.
  ///
  /// In en, this message translates to:
  /// **'Write a question on the front and the answer on the back. Each time you know it, the next review comes later: after 1, 2, 4, 8 and then 16 days.'**
  String get flashcardsIntro;

  /// No description provided for @flashcardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No flashcards yet. Add your first one with the button below.'**
  String get flashcardsEmpty;

  /// No description provided for @addFlashcard.
  ///
  /// In en, this message translates to:
  /// **'Add flashcard'**
  String get addFlashcard;

  /// No description provided for @editFlashcard.
  ///
  /// In en, this message translates to:
  /// **'Edit flashcard'**
  String get editFlashcard;

  /// No description provided for @flashcardQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question (front)'**
  String get flashcardQuestion;

  /// No description provided for @flashcardAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer (back)'**
  String get flashcardAnswer;

  /// No description provided for @flashcardDueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get flashcardDueNow;

  /// No description provided for @flashcardsDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flashcard to review} other{{count} flashcards to review}}'**
  String flashcardsDue(int count);

  /// No description provided for @reviewFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get reviewFlashcards;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get showAnswer;

  /// No description provided for @knewIt.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get knewIt;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @flashcardsReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Review done. You knew {known} of {total}.'**
  String flashcardsReviewDone(int known, int total);

  /// No description provided for @flashcardsNoneDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review right now. Come back later.'**
  String get flashcardsNoneDue;

  /// No description provided for @flashcardsTip.
  ///
  /// In en, this message translates to:
  /// **'Try to answer out loud or on paper before you look.'**
  String get flashcardsTip;

  /// No description provided for @deleteFlashcard.
  ///
  /// In en, this message translates to:
  /// **'Delete flashcard'**
  String get deleteFlashcard;

  /// No description provided for @flashcardNext.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String flashcardNext(String date);

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get themeSystem;

  /// No description provided for @questCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in with yourself'**
  String get questCheckIn;

  /// No description provided for @questCheckInHint.
  ///
  /// In en, this message translates to:
  /// **'Note your mood, energy and sleep. About 20 seconds.'**
  String get questCheckInHint;

  /// No description provided for @weekReportTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekReportTitle;

  /// No description provided for @weekReportNote.
  ///
  /// In en, this message translates to:
  /// **'The last 7 days, next to the 7 days before. Lighter weeks are normal; rest counts too.'**
  String get weekReportNote;

  /// No description provided for @weekXp.
  ///
  /// In en, this message translates to:
  /// **'XP earned'**
  String get weekXp;

  /// No description provided for @weekFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus minutes'**
  String get weekFocus;

  /// No description provided for @weekWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get weekWorkouts;

  /// No description provided for @weekCards.
  ///
  /// In en, this message translates to:
  /// **'Cards put into action'**
  String get weekCards;

  /// No description provided for @weekActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get weekActiveDays;

  /// No description provided for @weekLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week: {value}'**
  String weekLastWeek(String value);

  /// No description provided for @weekMore.
  ///
  /// In en, this message translates to:
  /// **'More than last week'**
  String get weekMore;

  /// No description provided for @myReflections.
  ///
  /// In en, this message translates to:
  /// **'My reflections'**
  String get myReflections;

  /// No description provided for @reflectionsIntro.
  ///
  /// In en, this message translates to:
  /// **'What you wrote after each card, newest first. Tap one to open its card again.'**
  String get reflectionsIntro;

  /// No description provided for @reflectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reflections yet. Finish a Knowledge Card and write one sentence in its Reflect step; it will appear here.'**
  String get reflectionsEmpty;

  /// No description provided for @ideaOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Idea of the day'**
  String get ideaOfTheDay;

  /// No description provided for @ideaOpen.
  ///
  /// In en, this message translates to:
  /// **'Open this card'**
  String get ideaOpen;

  /// No description provided for @ideaReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read it again'**
  String get ideaReadAgain;

  /// No description provided for @saveCard.
  ///
  /// In en, this message translates to:
  /// **'Save this card'**
  String get saveCard;

  /// No description provided for @unsaveCard.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveCard;

  /// No description provided for @savedCardsFilter.
  ///
  /// In en, this message translates to:
  /// **'Saved ({count})'**
  String savedCardsFilter(int count);

  /// No description provided for @noSavedCards.
  ///
  /// In en, this message translates to:
  /// **'No saved cards yet. Open a card and tap the bookmark at the top to keep it here.'**
  String get noSavedCards;

  /// No description provided for @examsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get examsTitle;

  /// No description provided for @addExam.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get addExam;

  /// No description provided for @examsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add an upcoming exam to see how many days are left. Spreading your study over those days works better than cramming.'**
  String get examsEmpty;

  /// No description provided for @examName.
  ///
  /// In en, this message translates to:
  /// **'Exam name, for example Maths final'**
  String get examName;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @examToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get examToday;

  /// No description provided for @examTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get examTomorrow;

  /// No description provided for @examInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String examInDays(int count);

  /// No description provided for @deleteExam.
  ///
  /// In en, this message translates to:
  /// **'Delete exam'**
  String get deleteExam;

  /// No description provided for @deleteExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteExamTitle(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
