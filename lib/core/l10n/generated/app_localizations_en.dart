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

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get welcomeBody1 =>
      'Student System connects what you study with what you do, for your mind, your body and your habits.';

  @override
  String get welcomeTitle2 => 'Knowledge becomes action';

  @override
  String get welcomeBody2 =>
      'Read a short idea, check what you understood, then try it in real life: a workout, a study technique or a small experiment.';

  @override
  String get welcomeTitle3 => 'Progress that means something';

  @override
  String get welcomeBody3 =>
      'You earn XP for real effort only. Rest days never cost you anything.';

  @override
  String get notMedicalAdvice =>
      'Student System shares general information. It is not medical advice.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueButton => 'Continue';

  @override
  String get finish => 'Finish';

  @override
  String get profileTitle => 'About you';

  @override
  String get profileNameLabel => 'What should we call you? (optional)';

  @override
  String get profileAgeLabel => 'Your age';

  @override
  String get ageUnder16 => 'Under 16';

  @override
  String get age16to17 => '16 to 17';

  @override
  String get age18to24 => '18 to 24';

  @override
  String get age25to34 => '25 to 34';

  @override
  String get age35plus => '35 or older';

  @override
  String get under16Notice =>
      'Student System is for people aged 16 and over for now. A version designed for younger students is planned.';

  @override
  String get profileGoalsLabel => 'What do you want to improve? (optional)';

  @override
  String get goalStudy => 'Study better';

  @override
  String get goalFitness => 'Get fitter';

  @override
  String get goalMind => 'Sharpen my mind';

  @override
  String get goalHabits => 'Build better habits';

  @override
  String get profileFitnessLabel => 'Your fitness level';

  @override
  String get fitnessBeginner => 'Beginner';

  @override
  String get fitnessIntermediate => 'Intermediate';

  @override
  String get fitnessAdvanced => 'Advanced';

  @override
  String get profileEquipmentLabel => 'Equipment you can use';

  @override
  String get equipmentNone => 'No equipment';

  @override
  String get equipmentDumbbells => 'Dumbbells';

  @override
  String get equipmentPullUpBar => 'Pull-up bar';

  @override
  String get equipmentBands => 'Resistance bands';

  @override
  String get equipmentGym => 'Gym';

  @override
  String get safetyTitle => 'Before you exercise';

  @override
  String get safetyIntro =>
      'Two quick questions help us keep workouts safe for you.';

  @override
  String get safetyQuestionDoctor =>
      'Has a doctor told you to avoid exercise, or that you have a heart condition?';

  @override
  String get safetyQuestionSymptoms =>
      'Do you feel chest pain, faintness or dizziness during physical activity?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get safetyRestrictedNotice =>
      'We will suggest gentle activity only. Please talk to a doctor or qualified professional before starting harder exercise.';

  @override
  String get settingsProfile => 'Your profile';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get privacyLocal =>
      'Your data is stored only on this device. Nothing is sent to a server.';

  @override
  String get resetData => 'Reset all data';

  @override
  String get resetConfirmTitle => 'Delete all your data?';

  @override
  String get resetConfirmBody =>
      'Your profile, settings, XP, study sessions, workouts, card progress, check-ins, habits and flashcards will be removed from this device. This cannot be undone. To keep a copy, tap \"Copy backup\" first.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get noName => 'No name set';

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String xpProgress(int current, int needed, int next) {
    return '$current / $needed XP to level $next';
  }

  @override
  String totalXp(int xp) {
    return '$xp XP in total';
  }

  @override
  String activeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active days',
      one: '1 active day',
      zero: 'No active days yet',
    );
    return '$_temp0';
  }

  @override
  String get attributesTitle => 'Attributes';

  @override
  String get attrIntelligence => 'Intelligence';

  @override
  String get attrStrength => 'Strength';

  @override
  String get attrEndurance => 'Endurance';

  @override
  String get attrFocus => 'Focus';

  @override
  String get attrDiscipline => 'Discipline';

  @override
  String get attrConsistency => 'Consistency';

  @override
  String get xpHowTitle => 'How you earn XP';

  @override
  String get xpHow1 =>
      'Study sessions, workouts, Knowledge Cards and daily quests earn XP.';

  @override
  String get xpHow2 => 'Each activity pays once, with fair daily limits.';

  @override
  String get xpHow3 => 'Rest days never remove XP or attribute points.';

  @override
  String studyTodayMinutes(int minutes) {
    return '$minutes min focused today';
  }

  @override
  String studyTodaySessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions yet',
    );
    return '$_temp0';
  }

  @override
  String get subjectsTitle => 'Your subjects';

  @override
  String get addSubject => 'Add subject';

  @override
  String get editSubject => 'Edit subject';

  @override
  String get subjectNameLabel => 'Subject name';

  @override
  String get subjectColorLabel => 'Color';

  @override
  String get save => 'Save';

  @override
  String get noSubjects =>
      'Add your first subject, then tap it to start a focus session.';

  @override
  String get tapToFocus => 'Tap to start a focus session';

  @override
  String get focusLengthTitle => 'How long will you focus?';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get focusTip =>
      'Put your phone out of reach and choose one task before you start.';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get finishEarly => 'Finish now';

  @override
  String get cancelSession => 'Cancel session';

  @override
  String get cancelSessionTitle => 'Cancel this session?';

  @override
  String get cancelSessionBody => 'Your time so far will not be saved.';

  @override
  String get keepGoing => 'Keep going';

  @override
  String get pausedLabel => 'Paused';

  @override
  String get checkoutTitle => 'What do you remember?';

  @override
  String checkoutFocused(int minutes) {
    return 'You focused for $minutes min.';
  }

  @override
  String get recallPrompt =>
      'Without looking at your notes, write 3 things you remember from this session.';

  @override
  String get recallWhy =>
      'Recalling from memory (retrieval practice) helps you remember longer than rereading. This is well established by research.';

  @override
  String get ratingPrompt => 'How well did you understand today\'s work?';

  @override
  String get ratingLow => 'Not yet';

  @override
  String get ratingHigh => 'Very well';

  @override
  String get saveSession => 'Save session';

  @override
  String get doneTitle => 'Session saved';

  @override
  String xpGained(int xp) {
    return '+$xp XP';
  }

  @override
  String xpFocusLine(int xp) {
    return 'Focus: +$xp XP';
  }

  @override
  String xpSelfTestLine(int xp) {
    return 'Self-test: +$xp XP';
  }

  @override
  String get xpTooShort =>
      'Sessions shorter than 10 minutes are saved but do not earn XP.';

  @override
  String get xpDailyLimit =>
      'You reached today\'s limit of 4 rewarded focus sessions. Rest is part of learning too.';

  @override
  String get xpNoSelfTest =>
      'Write at least 10 characters next time to earn self-test XP.';

  @override
  String get backToStudy => 'Back to Study';

  @override
  String get learnIntro =>
      'Short ideas from science, each linked to something you can do today.';

  @override
  String reviewsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards to review',
      one: '1 card to review',
    );
    return '$_temp0';
  }

  @override
  String get reviewsDueBody =>
      'A quick recall now helps you keep what you learned.';

  @override
  String get startReview => 'Review';

  @override
  String get cardStatusNew => 'New';

  @override
  String get cardStatusDue => 'Review due';

  @override
  String get cardStatusReviewing => 'Done';

  @override
  String get cardStatusMastered => 'Mastered';

  @override
  String cardMinutes(int minutes) {
    return '$minutes min read';
  }

  @override
  String get evidenceEstablished => 'Well established';

  @override
  String get evidenceEmerging => 'Emerging evidence';

  @override
  String get evidenceHypothesis => 'Hypothesis';

  @override
  String get stepRead => 'Read';

  @override
  String get stepCheck => 'Check';

  @override
  String get stepAct => 'Act';

  @override
  String get stepReflect => 'Reflect';

  @override
  String get checkUnderstanding => 'I read it, check my understanding';

  @override
  String get answerCorrect => 'Correct.';

  @override
  String get answerWrong => 'Not quite.';

  @override
  String get continueToAction => 'Continue to the action';

  @override
  String get actionTitle => 'Put it into action';

  @override
  String actionMinutes(int minutes) {
    return 'About $minutes minutes';
  }

  @override
  String get gentleNote =>
      'This is the gentler version, based on your safety check.';

  @override
  String get actionDone => 'I did it';

  @override
  String get actionLater => 'I\'ll do it later';

  @override
  String get reflectHint =>
      'Write a few sentences. At least 10 characters earn reflection XP.';

  @override
  String get finishCard => 'Finish card';

  @override
  String get cardDoneTitle => 'Card complete';

  @override
  String xpActionLine(int xp) {
    return 'Action: +$xp XP';
  }

  @override
  String xpReflectionLine(int xp) {
    return 'Reflection: +$xp XP';
  }

  @override
  String get xpNoReflection =>
      'Write at least 10 characters next time to earn reflection XP.';

  @override
  String nextReviewOn(String date) {
    return 'Next review: $date';
  }

  @override
  String get backToLearn => 'Back to Learn';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get yourReflection => 'Your reflection';

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewIntro =>
      'Answer from memory. You will see the results at the end.';

  @override
  String get checkAnswers => 'Check answers';

  @override
  String get reviewPassed =>
      'All correct. The next review comes after a longer gap.';

  @override
  String get reviewFailed =>
      'Some answers were wrong. This card will come back sooner, which is how memory gets stronger.';

  @override
  String get reviewMastered => 'Mastered. You passed all five reviews.';

  @override
  String xpReviewLine(int xp) {
    return 'Review: +$xp XP';
  }

  @override
  String reviewSteps(int step) {
    return 'Reviews passed: $step of 5';
  }

  @override
  String get cardNotFound => 'This card was not found.';

  @override
  String get openLearn => 'Open Learn';

  @override
  String get done => 'Done';

  @override
  String get trainSuggested => 'Suggested for you';

  @override
  String get trainAllPlans => 'Plans that fit you';

  @override
  String trainWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts this week',
      one: '1 workout this week',
      zero: 'No workouts yet this week',
    );
    return '$_temp0';
  }

  @override
  String get trainTodayDone =>
      'Today\'s workout is done. Rest helps your muscles adapt.';

  @override
  String get trainXpNote =>
      'One workout a day earns XP. Rest days never take XP away.';

  @override
  String get trainRestricted =>
      'Because of your safety check, only gentle plans are shown. Please ask a doctor or physiotherapist before harder training.';

  @override
  String get trainNoPlans => 'No plans match your equipment yet.';

  @override
  String workoutMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String workoutSets(int count) {
    return '$count sets';
  }

  @override
  String get gentleLabel => 'Gentle';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get workoutSafety =>
      'Warm up by starting slowly. Stop if you feel sharp pain, dizziness or chest pain.';

  @override
  String exerciseOf(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String setOf(int current, int total) {
    return 'Set $current of $total';
  }

  @override
  String repsTarget(int reps) {
    return '$reps reps';
  }

  @override
  String secondsTarget(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get setDone => 'Set done';

  @override
  String get restTitle => 'Rest';

  @override
  String get restSkip => 'Skip rest';

  @override
  String nextUp(String name) {
    return 'Next: $name';
  }

  @override
  String get skipExercise => 'Skip exercise';

  @override
  String get stopWorkout => 'Stop workout';

  @override
  String get summaryTitle => 'How did it go?';

  @override
  String effortLabel(int value) {
    return 'Effort: $value of 10';
  }

  @override
  String get effortHint => '1 is very easy, 10 is the hardest you can do.';

  @override
  String get notesHint => 'Notes (optional)';

  @override
  String get saveWorkout => 'Save workout';

  @override
  String setsDoneLine(int done, int total) {
    return '$done of $total sets done';
  }

  @override
  String get workoutSaved => 'Workout saved';

  @override
  String xpWorkoutLine(int xp) {
    return 'Workout: +$xp XP';
  }

  @override
  String get xpWorkoutTooShort =>
      'Finish at least half the sets, over at least half the planned time, to earn workout XP. The workout is still saved.';

  @override
  String get xpWorkoutLimit =>
      'You already earned workout XP today. Rest is part of training too.';

  @override
  String get backToTrain => 'Back to Train';

  @override
  String get leaveWorkoutTitle => 'Leave the workout?';

  @override
  String get leaveWorkoutBody =>
      'Nothing from this workout will be saved. To save what you did, use Stop workout.';

  @override
  String get leave => 'Leave';

  @override
  String get questsTitle => 'Today\'s quests';

  @override
  String get questLearnCard => 'Complete a Knowledge Card';

  @override
  String get questLearnCardHint => 'Read, check, act and reflect.';

  @override
  String get questReviewCard => 'Pass a card review';

  @override
  String get questReviewCardHint => 'Answer a due review from memory.';

  @override
  String get questFocus25 => 'Focus for 25 minutes';

  @override
  String get questFocus25Hint => 'One focus session of at least 25 minutes.';

  @override
  String get questSelfTest => 'Test yourself after studying';

  @override
  String get questSelfTestHint =>
      'Write what you remember after a focus session.';

  @override
  String get questWorkout => 'Finish a workout';

  @override
  String get questWorkoutHint => 'At least half the sets of any plan.';

  @override
  String get questGo => 'Go';

  @override
  String get questClaim => 'Claim +20 XP';

  @override
  String get questClaimed => '+20 XP claimed';

  @override
  String get questsAllDone => 'All quests done. See you tomorrow!';

  @override
  String get questsNote =>
      'Missed quests never cost anything. New quests come every day.';

  @override
  String get todayStatsTitle => 'Today so far';

  @override
  String get statXpToday => 'XP today';

  @override
  String get statFocusMinutes => 'Focus min';

  @override
  String get statQuests => 'Quests';

  @override
  String questsProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get historyTitle => 'XP over time';

  @override
  String get range7 => '7 days';

  @override
  String get range30 => '30 days';

  @override
  String historyTotal(int xp) {
    return '$xp XP in this period';
  }

  @override
  String chartSemantics(int days, int xp) {
    return 'XP per day for the last $days days, $xp XP in total';
  }

  @override
  String get totalsTitle => 'All time';

  @override
  String get totalFocus => 'Focus time';

  @override
  String get totalSessions => 'Focus sessions';

  @override
  String get totalWorkouts => 'Workouts';

  @override
  String get totalCardsLearned => 'Cards learned';

  @override
  String get totalCardsMastered => 'Cards mastered';

  @override
  String get recentTitle => 'Recent activity';

  @override
  String get recentEmpty => 'Your rewards will appear here.';

  @override
  String get activityFocus => 'Focus session';

  @override
  String get activitySelfTest => 'Self-test';

  @override
  String get activityWorkout => 'Workout';

  @override
  String get activityCardAction => 'Card action';

  @override
  String get activityReflection => 'Reflection';

  @override
  String get activityCardReview => 'Card review';

  @override
  String get activityQuest => 'Daily quest';

  @override
  String get totalActiveDays => 'Active days';

  @override
  String get deleteSubject => 'Delete subject';

  @override
  String deleteSubjectTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteSubjectBody =>
      'Its focus sessions and flashcards are deleted too. XP you already earned stays.';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get cautionSwitch => 'Exercise with caution';

  @override
  String get cautionSwitchBody =>
      'Turn this on if a doctor told you to limit exercise, or you feel chest pain, faintness or dizziness when active. You will only get gentle plans.';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String questBonus(int xp, String attribute) {
    return '+$xp XP · $attribute';
  }

  @override
  String get topicAll => 'All';

  @override
  String get topicLearning => 'Learning';

  @override
  String get topicBody => 'Body';

  @override
  String get topicHealth => 'Health';

  @override
  String get topicMind => 'Mind';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String achievementsCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String achievementUnlocked(String name) {
    return 'Achievement unlocked: $name';
  }

  @override
  String get achFirstCard => 'First step';

  @override
  String get achFirstCardHint => 'Complete your first Knowledge Card.';

  @override
  String get achFiveCards => 'Curious mind';

  @override
  String get achFiveCardsHint => 'Complete 5 Knowledge Cards.';

  @override
  String get achFirstMastery => 'Mastered';

  @override
  String get achFirstMasteryHint => 'Pass all 5 reviews of one card.';

  @override
  String get achFirstFocus => 'In the zone';

  @override
  String get achFirstFocusHint => 'Finish a focus session that earns XP.';

  @override
  String get achTenFocus => 'Deep worker';

  @override
  String get achTenFocusHint => 'Finish 10 focus sessions that earn XP.';

  @override
  String get achFiveSelfTests => 'Self-tester';

  @override
  String get achFiveSelfTestsHint => 'Write 5 self-tests after studying.';

  @override
  String get achFirstWorkout => 'First sweat';

  @override
  String get achFirstWorkoutHint => 'Finish your first workout.';

  @override
  String get achTenWorkouts => 'Strong habit';

  @override
  String get achTenWorkoutsHint => 'Finish 10 workouts.';

  @override
  String get achFiveReviews => 'Memory keeper';

  @override
  String get achFiveReviewsHint => 'Pass 5 card reviews.';

  @override
  String get achAllQuests => 'Full day';

  @override
  String get achAllQuestsHint => 'Claim all 3 quests in one day.';

  @override
  String get achSevenDays => 'Week of effort';

  @override
  String get achSevenDaysHint =>
      'Be active on 7 different days. They do not need to be in a row.';

  @override
  String get achLevelThree => 'Rising';

  @override
  String get achLevelThreeHint => 'Reach level 3.';

  @override
  String get checkInTitle => 'Daily check-in';

  @override
  String get checkInPrompt => 'How are you today? It takes about 20 seconds.';

  @override
  String get checkInStart => 'Check in';

  @override
  String get checkInEdit => 'Edit';

  @override
  String get checkInDoneLine => 'You checked in today.';

  @override
  String get checkInMood => 'Mood';

  @override
  String get checkInEnergy => 'Energy';

  @override
  String get checkInSleep => 'Sleep last night';

  @override
  String get score1 => 'Very low';

  @override
  String get score2 => 'Low';

  @override
  String get score3 => 'Okay';

  @override
  String get score4 => 'Good';

  @override
  String get score5 => 'Very good';

  @override
  String get checkInNoteHint => 'Anything on your mind? (optional)';

  @override
  String get checkInSave => 'Save check-in';

  @override
  String checkInSavedXp(int xp) {
    return 'Saved. +$xp XP';
  }

  @override
  String get checkInUpdated => 'Today\'s check-in is updated.';

  @override
  String get checkInPrivacy =>
      'Your answers stay on this device. They help you notice patterns. They are not a health test.';

  @override
  String get checkInSupport =>
      'You have had several low days this week. Talking to someone you trust, like a friend, family member, teacher or doctor, can help. If you are in danger, call your local emergency number.';

  @override
  String get checkInWeekTitle => 'Check-ins this week';

  @override
  String get checkInWeekEmpty =>
      'No check-ins this week yet. Check in from the Today tab.';

  @override
  String checkInCount(int count) {
    return '$count of 7 days';
  }

  @override
  String checkInAverages(String mood, String energy, String sleep) {
    return 'Average out of 5: mood $mood, energy $energy, sleep $sleep';
  }

  @override
  String get activityCheckIn => 'Daily check-in';

  @override
  String get habitsTitle => 'My habits';

  @override
  String get habitsEmpty =>
      'Pick one small thing to do every day, like \"Read 10 pages\" or \"Drink water after waking up\".';

  @override
  String get habitAdd => 'Add habit';

  @override
  String get habitEdit => 'Edit habit';

  @override
  String get habitNameLabel => 'Habit';

  @override
  String habitDays(int count) {
    return '$count of 7 days this week';
  }

  @override
  String habitXp(int xp) {
    return 'Done. +$xp XP';
  }

  @override
  String get habitLimit => 'Done. Habits earn XP for up to 3 a day.';

  @override
  String habitDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get habitDeleteBody =>
      'Its ticks are deleted. XP you already earned stays.';

  @override
  String get habitDelete => 'Delete habit';

  @override
  String get habitsMax =>
      'You have 5 habits. A few habits are easier to keep than many.';

  @override
  String get activityHabit => 'Habit';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get backupCopy => 'Copy backup';

  @override
  String get backupCopyHint =>
      'Copies all your data as text. Paste it somewhere safe, like a note to yourself.';

  @override
  String get backupCopied =>
      'Backup copied. It includes your notes, so keep it private.';

  @override
  String get backupRestore => 'Restore from backup';

  @override
  String get backupRestoreHint =>
      'Replaces the data on this device with a backup.';

  @override
  String get backupPasteLabel => 'Paste your backup here';

  @override
  String get backupRestoreBody =>
      'Paste the backup text you copied earlier. Everything on this device will be replaced by it.';

  @override
  String get backupRestoreButton => 'Restore';

  @override
  String get backupConfirmTitle => 'Replace all data?';

  @override
  String get backupConfirmBody =>
      'Your current data on this device will be deleted and replaced by the backup. This cannot be undone.';

  @override
  String get backupReplace => 'Replace';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupErrorNotBackup =>
      'This text is not a Student System backup, or part of it is missing.';

  @override
  String get backupErrorTooNew =>
      'This backup is from a newer version of the app. Update the app first.';

  @override
  String get backupCopyFailed =>
      'Copying did not work here. Try again, or use another browser.';

  @override
  String get goalsTitle => 'Weekly goals';

  @override
  String get goalsWindow => 'Last 7 days';

  @override
  String goalsMet(int met, int total) {
    return '$met of $total met';
  }

  @override
  String get goalsEdit => 'Edit goals';

  @override
  String get goalFocus => 'Focus minutes';

  @override
  String get goalWorkouts => 'Workouts';

  @override
  String get goalActiveDays => 'Active days';

  @override
  String goalValue(int done, int goal) {
    return '$done / $goal';
  }

  @override
  String get goalNone => 'No goal';

  @override
  String get goalsNote =>
      'Goals help you plan. They give no XP, and missing one costs nothing.';

  @override
  String get calendarTitle => 'Activity calendar';

  @override
  String calendarSemantics(int active, int days) {
    return 'Active on $active of the last $days days';
  }

  @override
  String get calendarLess => 'Less';

  @override
  String get calendarMore => 'More';

  @override
  String breakStart(int minutes) {
    return 'Take a $minutes-minute break';
  }

  @override
  String get breakTitle => 'Break';

  @override
  String get breakTip =>
      'Stand up, stretch or get some water. Leave your phone where it is.';

  @override
  String get breakOver => 'Break over. Ready for the next session?';

  @override
  String get nextSession => 'Start next session';

  @override
  String subjectWeekMinutes(int minutes) {
    return '$minutes min in the last 7 days';
  }

  @override
  String get breakMoves => 'Do the 5-minute study break moves';

  @override
  String get searchCards => 'Search cards';

  @override
  String get noCardsFound => 'No cards match your search.';

  @override
  String get clearSearch => 'Clear search';

  @override
  String focusStillOpen(String subject) {
    return 'Your $subject session is still open';
  }

  @override
  String focusFinishFirst(String subject) {
    return 'Finish or cancel your $subject session first.';
  }

  @override
  String get planFilterAll => 'All';

  @override
  String get planFilterShort => '15 min or less';

  @override
  String get planFilterStrength => 'Strength';

  @override
  String get planFilterCardio => 'Cardio';

  @override
  String get planFilterGentle => 'Gentle';

  @override
  String get trainNoMatch =>
      'No other plans of this kind fit your level and equipment yet.';

  @override
  String get subjectHistory => 'Past sessions';

  @override
  String get subjectHistoryEmpty =>
      'No sessions yet. Finished focus sessions and the notes you write from memory will show here.';

  @override
  String subjectHistoryTotal(int count, int minutes) {
    return '$count sessions · $minutes min in total';
  }

  @override
  String sessionFocused(int minutes) {
    return '$minutes min focused';
  }

  @override
  String sessionRating(int rating) {
    return 'Understanding: $rating of 5';
  }

  @override
  String get sessionNoNotes => 'No notes written';

  @override
  String planLastDone(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last done $days days ago',
      one: 'Done yesterday',
      zero: 'Done today',
    );
    return '$_temp0';
  }

  @override
  String get pastWorkouts => 'Past workouts';

  @override
  String get pastWorkoutsEmpty =>
      'No workouts yet. Finished workouts, your effort and notes will show here.';

  @override
  String workoutSetsDone(int done, int planned) {
    return '$done of $planned sets';
  }

  @override
  String get flashcards => 'Flashcards';

  @override
  String get flashcardsIntro =>
      'Write a question on the front and the answer on the back. Each time you know it, the next review comes later: after 1, 2, 4, 8 and then 16 days.';

  @override
  String get flashcardsEmpty =>
      'No flashcards yet. Add your first one with the button below.';

  @override
  String get addFlashcard => 'Add flashcard';

  @override
  String get editFlashcard => 'Edit flashcard';

  @override
  String get flashcardQuestion => 'Question (front)';

  @override
  String get flashcardAnswer => 'Answer (back)';

  @override
  String get flashcardDueNow => 'Due now';

  @override
  String flashcardsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flashcards to review',
      one: '1 flashcard to review',
    );
    return '$_temp0';
  }

  @override
  String get reviewFlashcards => 'Review now';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get knewIt => 'I knew it';

  @override
  String get notYet => 'Not yet';

  @override
  String flashcardsReviewDone(int known, int total) {
    return 'Review done. You knew $known of $total.';
  }

  @override
  String get flashcardsNoneDue =>
      'Nothing to review right now. Come back later.';

  @override
  String get flashcardsTip =>
      'Try to answer out loud or on paper before you look.';

  @override
  String get deleteFlashcard => 'Delete flashcard';

  @override
  String flashcardNext(String date) {
    return 'Next review: $date';
  }

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'Same as device';

  @override
  String get questCheckIn => 'Check in with yourself';

  @override
  String get questCheckInHint =>
      'Note your mood, energy and sleep. About 20 seconds.';

  @override
  String get weekReportTitle => 'This week';

  @override
  String get weekReportNote =>
      'The last 7 days, next to the 7 days before. Lighter weeks are normal; rest counts too.';

  @override
  String get weekXp => 'XP earned';

  @override
  String get weekFocus => 'Focus minutes';

  @override
  String get weekWorkouts => 'Workouts';

  @override
  String get weekCards => 'Cards put into action';

  @override
  String get weekActiveDays => 'Active days';

  @override
  String weekLastWeek(String value) {
    return 'Last week: $value';
  }

  @override
  String get weekMore => 'More than last week';

  @override
  String get myReflections => 'My reflections';

  @override
  String get reflectionsIntro =>
      'What you wrote after each card, newest first. Tap one to open its card again.';

  @override
  String get reflectionsEmpty =>
      'No reflections yet. Finish a Knowledge Card and write one sentence in its Reflect step; it will appear here.';

  @override
  String get ideaOfTheDay => 'Idea of the day';

  @override
  String get ideaOpen => 'Open this card';

  @override
  String get ideaReadAgain => 'Read it again';

  @override
  String get saveCard => 'Save this card';

  @override
  String get unsaveCard => 'Remove from saved';

  @override
  String savedCardsFilter(int count) {
    return 'Saved ($count)';
  }

  @override
  String get noSavedCards =>
      'No saved cards yet. Open a card and tap the bookmark at the top to keep it here.';

  @override
  String get examsTitle => 'Exams';

  @override
  String get addExam => 'Add exam';

  @override
  String get examsEmpty =>
      'Add an upcoming exam to see how many days are left. Spreading your study over those days works better than cramming.';

  @override
  String get examName => 'Exam name, for example Maths final';

  @override
  String get changeDate => 'Change date';

  @override
  String get examToday => 'Today';

  @override
  String get examTomorrow => 'Tomorrow';

  @override
  String examInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get deleteExam => 'Delete exam';

  @override
  String deleteExamTitle(String name) {
    return 'Delete \"$name\"?';
  }
}
