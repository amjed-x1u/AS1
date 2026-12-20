// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام الطالب';

  @override
  String get motto => 'تعلّم. افهم. طبّق. تطوّر.';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabStudy => 'الدراسة';

  @override
  String get tabLearn => 'التعلّم';

  @override
  String get tabTrain => 'التمرين';

  @override
  String get tabProgress => 'التقدّم';

  @override
  String get todayDescription =>
      'ستظهر هنا مهامك اليومية ومستواك والمراجعات المستحقة.';

  @override
  String get studyDescription => 'جلسات تركيز واختبارات ذاتية لموادك الدراسية.';

  @override
  String get learnDescription => 'بطاقات معرفة تربط ما تتعلمه بما تفعله.';

  @override
  String get trainDescription => 'تمارين تناسب مستواك والأدوات المتاحة لديك.';

  @override
  String get progressDescription =>
      'نقاط الخبرة والسمات وسجلّ تقدّمك عبر الزمن.';

  @override
  String comingInMilestone(int number) {
    return 'قيد البناء في المرحلة $number';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String greeting(String name) {
    return 'مرحبًا، $name';
  }

  @override
  String get welcomeBody1 =>
      'يربط نظام الطالب ما تدرسه بما تفعله، لعقلك وجسدك وعاداتك.';

  @override
  String get welcomeTitle2 => 'المعرفة تصبح فعلًا';

  @override
  String get welcomeBody2 =>
      'اقرأ فكرة قصيرة، وتحقّق مما فهمته، ثم جرّبها في حياتك: تمرين أو أسلوب دراسة أو تجربة صغيرة.';

  @override
  String get welcomeTitle3 => 'تقدّم له معنى';

  @override
  String get welcomeBody3 =>
      'تكسب نقاط الخبرة مقابل الجهد الحقيقي فقط، وأيام الراحة لا تُنقص منك شيئًا.';

  @override
  String get notMedicalAdvice =>
      'يقدّم نظام الطالب معلومات عامة، وليس نصيحة طبية.';

  @override
  String get chooseLanguage => 'اختر لغتك';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get continueButton => 'متابعة';

  @override
  String get finish => 'إنهاء';

  @override
  String get profileTitle => 'عنك';

  @override
  String get profileNameLabel => 'بماذا نناديك؟ (اختياري)';

  @override
  String get profileAgeLabel => 'عمرك';

  @override
  String get ageUnder16 => 'أقل من 16';

  @override
  String get age16to17 => '16 إلى 17';

  @override
  String get age18to24 => '18 إلى 24';

  @override
  String get age25to34 => '25 إلى 34';

  @override
  String get age35plus => '35 أو أكثر';

  @override
  String get under16Notice =>
      'نظام الطالب مخصّص حاليًا لمن هم في سن 16 فما فوق، ونخطط لنسخة مصمّمة للطلاب الأصغر سنًا.';

  @override
  String get profileGoalsLabel => 'ما الذي تريد تحسينه؟ (اختياري)';

  @override
  String get goalStudy => 'الدراسة بفعالية';

  @override
  String get goalFitness => 'اللياقة البدنية';

  @override
  String get goalMind => 'تنمية التفكير';

  @override
  String get goalHabits => 'بناء عادات أفضل';

  @override
  String get profileFitnessLabel => 'مستوى لياقتك';

  @override
  String get fitnessBeginner => 'مبتدئ';

  @override
  String get fitnessIntermediate => 'متوسط';

  @override
  String get fitnessAdvanced => 'متقدّم';

  @override
  String get profileEquipmentLabel => 'الأدوات المتاحة لك';

  @override
  String get equipmentNone => 'بدون أدوات';

  @override
  String get equipmentDumbbells => 'أثقال يدوية';

  @override
  String get equipmentPullUpBar => 'عقلة';

  @override
  String get equipmentBands => 'أحزمة مقاومة';

  @override
  String get equipmentGym => 'نادٍ رياضي';

  @override
  String get safetyTitle => 'قبل أن تتمرّن';

  @override
  String get safetyIntro => 'سؤالان سريعان يساعداننا على جعل التمارين آمنة لك.';

  @override
  String get safetyQuestionDoctor =>
      'هل أخبرك طبيب بتجنّب التمارين، أو بأن لديك مشكلة في القلب؟';

  @override
  String get safetyQuestionSymptoms =>
      'هل تشعر بألم في الصدر أو إغماء أو دوخة أثناء النشاط البدني؟';

  @override
  String get yes => 'نعم';

  @override
  String get no => 'لا';

  @override
  String get safetyRestrictedNotice =>
      'سنقترح عليك نشاطًا خفيفًا فقط. يُرجى استشارة طبيب أو مختص مؤهّل قبل البدء بتمارين أصعب.';

  @override
  String get settingsProfile => 'ملفك الشخصي';

  @override
  String get settingsPrivacy => 'الخصوصية';

  @override
  String get privacyLocal =>
      'تُحفظ بياناتك على هذا الجهاز فقط، ولا يُرسل أي شيء إلى خادم.';

  @override
  String get resetData => 'حذف جميع البيانات';

  @override
  String get resetConfirmTitle => 'حذف جميع بياناتك؟';

  @override
  String get resetConfirmBody =>
      'ستُحذف من هذا الجهاز بيانات ملفك الشخصي وإعداداتك ونقاط الخبرة وجلسات الدراسة والتمارين وتقدّمك في البطاقات والتسجيلات اليومية والعادات والبطاقات التعليمية، ولا يمكن التراجع عن ذلك. لحفظ نسخة منها، اضغط «انسخ نسخة احتياطية» أولًا.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get noName => 'لم يُحدَّد اسم';

  @override
  String levelLabel(int level) {
    return 'المستوى $level';
  }

  @override
  String xpProgress(int current, int needed, int next) {
    return '$current من $needed نقطة خبرة للوصول إلى المستوى $next';
  }

  @override
  String totalXp(int xp) {
    return 'إجمالي نقاط الخبرة: $xp';
  }

  @override
  String activeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم نشاط',
      many: '$count يومًا من النشاط',
      few: '$count أيام نشاط',
      two: 'يوما نشاط',
      one: 'يوم نشاط واحد',
      zero: 'لا أيام نشاط بعد',
    );
    return '$_temp0';
  }

  @override
  String get attributesTitle => 'السمات';

  @override
  String get attrIntelligence => 'الذكاء';

  @override
  String get attrStrength => 'القوة';

  @override
  String get attrEndurance => 'التحمّل';

  @override
  String get attrFocus => 'التركيز';

  @override
  String get attrDiscipline => 'الانضباط';

  @override
  String get attrConsistency => 'الاستمرارية';

  @override
  String get xpHowTitle => 'كيف تكسب نقاط الخبرة';

  @override
  String get xpHow1 =>
      'جلسات الدراسة والتمارين وبطاقات المعرفة والمهام اليومية تمنحك نقاط خبرة.';

  @override
  String get xpHow2 => 'كل نشاط يُكافأ مرة واحدة، مع حدود يومية عادلة.';

  @override
  String get xpHow3 => 'أيام الراحة لا تُنقص نقاط الخبرة أو السمات أبدًا.';

  @override
  String studyTodayMinutes(int minutes) {
    return '$minutes دقيقة تركيز اليوم';
  }

  @override
  String studyTodaySessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جلسة',
      many: '$count جلسة',
      few: '$count جلسات',
      two: 'جلستان',
      one: 'جلسة واحدة',
      zero: 'لا جلسات بعد',
    );
    return '$_temp0';
  }

  @override
  String get subjectsTitle => 'موادك';

  @override
  String get addSubject => 'إضافة مادة';

  @override
  String get editSubject => 'تعديل المادة';

  @override
  String get subjectNameLabel => 'اسم المادة';

  @override
  String get subjectColorLabel => 'اللون';

  @override
  String get save => 'حفظ';

  @override
  String get noSubjects => 'أضف مادتك الأولى، ثم اضغط عليها لبدء جلسة تركيز.';

  @override
  String get tapToFocus => 'اضغط لبدء جلسة تركيز';

  @override
  String get focusLengthTitle => 'كم دقيقة ستركّز؟';

  @override
  String minutesShort(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get focusTip =>
      'ضع هاتفك بعيدًا عن متناول يدك واختر مهمة واحدة قبل أن تبدأ.';

  @override
  String get start => 'ابدأ';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get resume => 'استئناف';

  @override
  String get finishEarly => 'إنهاء الآن';

  @override
  String get cancelSession => 'إلغاء الجلسة';

  @override
  String get cancelSessionTitle => 'إلغاء هذه الجلسة؟';

  @override
  String get cancelSessionBody => 'لن يُحفظ الوقت الذي قضيته حتى الآن.';

  @override
  String get keepGoing => 'متابعة الجلسة';

  @override
  String get pausedLabel => 'متوقفة مؤقتًا';

  @override
  String get checkoutTitle => 'ماذا تتذكّر؟';

  @override
  String checkoutFocused(int minutes) {
    return 'ركّزت لمدة $minutes دقيقة.';
  }

  @override
  String get recallPrompt =>
      'دون النظر إلى ملاحظاتك، اكتب 3 أشياء تتذكّرها من هذه الجلسة.';

  @override
  String get recallWhy =>
      'استرجاع المعلومات من الذاكرة (ممارسة الاسترجاع) يساعدك على التذكّر مدة أطول من إعادة القراءة، وهذا مثبت جيدًا في الأبحاث.';

  @override
  String get ratingPrompt => 'ما مدى فهمك لعمل اليوم؟';

  @override
  String get ratingLow => 'ليس بعد';

  @override
  String get ratingHigh => 'جيدًا جدًا';

  @override
  String get saveSession => 'حفظ الجلسة';

  @override
  String get doneTitle => 'حُفظت الجلسة';

  @override
  String xpGained(int xp) {
    return '+$xp نقطة خبرة';
  }

  @override
  String xpFocusLine(int xp) {
    return 'التركيز: +$xp نقطة خبرة';
  }

  @override
  String xpSelfTestLine(int xp) {
    return 'الاختبار الذاتي: +$xp نقطة خبرة';
  }

  @override
  String get xpTooShort =>
      'الجلسات الأقصر من 10 دقائق تُحفظ لكنها لا تمنح نقاط خبرة.';

  @override
  String get xpDailyLimit =>
      'وصلت إلى الحد اليومي وهو 4 جلسات تركيز مكافأة. الراحة جزء من التعلّم أيضًا.';

  @override
  String get xpNoSelfTest =>
      'اكتب 10 أحرف على الأقل في المرة القادمة لتكسب نقاط الاختبار الذاتي.';

  @override
  String get backToStudy => 'العودة إلى الدراسة';

  @override
  String get learnIntro =>
      'أفكار قصيرة من العلم، كل منها مرتبط بشيء يمكنك فعله اليوم.';

  @override
  String reviewsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة للمراجعة',
      few: '$count بطاقات للمراجعة',
      two: 'بطاقتان للمراجعة',
      one: 'بطاقة واحدة للمراجعة',
      zero: 'لا بطاقات للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get reviewsDueBody => 'استرجاع سريع الآن يساعدك على تثبيت ما تعلّمته.';

  @override
  String get startReview => 'راجِع';

  @override
  String get cardStatusNew => 'جديدة';

  @override
  String get cardStatusDue => 'حان وقت المراجعة';

  @override
  String get cardStatusReviewing => 'مكتملة';

  @override
  String get cardStatusMastered => 'متقَنة';

  @override
  String cardMinutes(int minutes) {
    return 'قراءة $minutes دقائق';
  }

  @override
  String get evidenceEstablished => 'مُثبتة علميًا';

  @override
  String get evidenceEmerging => 'أدلة ناشئة';

  @override
  String get evidenceHypothesis => 'فرضية';

  @override
  String get stepRead => 'اقرأ';

  @override
  String get stepCheck => 'تحقّق';

  @override
  String get stepAct => 'طبّق';

  @override
  String get stepReflect => 'تأمّل';

  @override
  String get checkUnderstanding => 'قرأتها، اختبر فهمي';

  @override
  String get answerCorrect => 'إجابة صحيحة.';

  @override
  String get answerWrong => 'ليس تمامًا.';

  @override
  String get continueToAction => 'تابع إلى التطبيق';

  @override
  String get actionTitle => 'طبّق الفكرة';

  @override
  String actionMinutes(int minutes) {
    return 'حوالي $minutes دقيقة';
  }

  @override
  String get gentleNote => 'هذه نسخة أخف، بناءً على إجاباتك في فحص السلامة.';

  @override
  String get actionDone => 'أنجزتها';

  @override
  String get actionLater => 'سأفعلها لاحقًا';

  @override
  String get reflectHint =>
      'اكتب بضع جمل. 10 أحرف على الأقل تمنحك نقاط التأمّل.';

  @override
  String get finishCard => 'أنهِ البطاقة';

  @override
  String get cardDoneTitle => 'اكتملت البطاقة';

  @override
  String xpActionLine(int xp) {
    return 'التطبيق: +$xp نقطة خبرة';
  }

  @override
  String xpReflectionLine(int xp) {
    return 'التأمّل: +$xp نقطة خبرة';
  }

  @override
  String get xpNoReflection =>
      'اكتب 10 أحرف على الأقل في المرة القادمة لتحصل على نقاط التأمّل.';

  @override
  String nextReviewOn(String date) {
    return 'المراجعة القادمة: $date';
  }

  @override
  String get backToLearn => 'العودة إلى التعلّم';

  @override
  String get sourcesTitle => 'المصادر';

  @override
  String get yourReflection => 'تأمّلك';

  @override
  String get reviewTitle => 'مراجعة';

  @override
  String get reviewIntro => 'أجب من ذاكرتك. سترى النتائج في النهاية.';

  @override
  String get checkAnswers => 'تحقّق من الإجابات';

  @override
  String get reviewPassed =>
      'كل الإجابات صحيحة. المراجعة القادمة بعد فترة أطول.';

  @override
  String get reviewFailed =>
      'بعض الإجابات خاطئة. ستعود هذه البطاقة أسرع، وهكذا تقوى الذاكرة.';

  @override
  String get reviewMastered => 'أتقنتها! نجحت في المراجعات الخمس كلها.';

  @override
  String xpReviewLine(int xp) {
    return 'المراجعة: +$xp نقطة خبرة';
  }

  @override
  String reviewSteps(int step) {
    return 'المراجعات الناجحة: $step من 5';
  }

  @override
  String get cardNotFound => 'لم يتم العثور على هذه البطاقة.';

  @override
  String get openLearn => 'افتح التعلّم';

  @override
  String get done => 'تم';

  @override
  String get trainSuggested => 'مقترح لك';

  @override
  String get trainAllPlans => 'خطط تناسبك';

  @override
  String trainWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تمرينًا هذا الأسبوع',
      few: '$count تمارين هذا الأسبوع',
      two: 'تمرينان هذا الأسبوع',
      one: 'تمرين واحد هذا الأسبوع',
      zero: 'لا تمارين بعد هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get trainTodayDone =>
      'أنجزت تمرين اليوم. الراحة تساعد عضلاتك على التكيّف.';

  @override
  String get trainXpNote =>
      'تمرين واحد في اليوم يمنح نقاط خبرة. أيام الراحة لا تُنقص نقاطك أبدًا.';

  @override
  String get trainRestricted =>
      'بسبب إجاباتك في فحص السلامة، تظهر الخطط اللطيفة فقط. يُرجى استشارة طبيب أو أخصائي علاج طبيعي قبل التمارين الأصعب.';

  @override
  String get trainNoPlans => 'لا توجد خطط تناسب معداتك بعد.';

  @override
  String workoutMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String workoutSets(int count) {
    return '$count مجموعات';
  }

  @override
  String get gentleLabel => 'لطيف';

  @override
  String get startWorkout => 'ابدأ التمرين';

  @override
  String get workoutSafety =>
      'ابدأ ببطء كإحماء. توقّف إذا شعرت بألم حاد أو دوخة أو ألم في الصدر.';

  @override
  String exerciseOf(int current, int total) {
    return 'التمرين $current من $total';
  }

  @override
  String setOf(int current, int total) {
    return 'المجموعة $current من $total';
  }

  @override
  String repsTarget(int reps) {
    return '$reps تكرارات';
  }

  @override
  String secondsTarget(int seconds) {
    return '$seconds ثانية';
  }

  @override
  String get setDone => 'أنهيت المجموعة';

  @override
  String get restTitle => 'استراحة';

  @override
  String get restSkip => 'تخطَّ الاستراحة';

  @override
  String nextUp(String name) {
    return 'التالي: $name';
  }

  @override
  String get skipExercise => 'تخطَّ التمرين';

  @override
  String get stopWorkout => 'أوقف التمرين';

  @override
  String get summaryTitle => 'كيف كان التمرين؟';

  @override
  String effortLabel(int value) {
    return 'الجهد: $value من 10';
  }

  @override
  String get effortHint => '1 سهل جدًا، و10 أقصى ما تستطيع.';

  @override
  String get notesHint => 'ملاحظات (اختياري)';

  @override
  String get saveWorkout => 'احفظ التمرين';

  @override
  String setsDoneLine(int done, int total) {
    return 'أنجزت $done من $total مجموعات';
  }

  @override
  String get workoutSaved => 'تم حفظ التمرين';

  @override
  String xpWorkoutLine(int xp) {
    return 'التمرين: +$xp نقطة خبرة';
  }

  @override
  String get xpWorkoutTooShort =>
      'أنجز نصف المجموعات على الأقل، خلال نصف الوقت المخطط على الأقل، لتحصل على نقاط التمرين. تم حفظ التمرين على أي حال.';

  @override
  String get xpWorkoutLimit =>
      'حصلت على نقاط التمرين اليوم بالفعل. الراحة جزء من التدريب أيضًا.';

  @override
  String get backToTrain => 'العودة إلى التمرين';

  @override
  String get leaveWorkoutTitle => 'هل تريد مغادرة التمرين؟';

  @override
  String get leaveWorkoutBody =>
      'لن يُحفظ شيء من هذا التمرين. لحفظ ما أنجزته، استخدم \"أوقف التمرين\".';

  @override
  String get leave => 'غادر';

  @override
  String get questsTitle => 'مهام اليوم';

  @override
  String get questLearnCard => 'أكمل بطاقة معرفة';

  @override
  String get questLearnCardHint => 'اقرأ، تحقّق، طبّق، وتأمّل.';

  @override
  String get questReviewCard => 'اجتز مراجعة بطاقة';

  @override
  String get questReviewCardHint => 'أجب عن مراجعة مستحقة من ذاكرتك.';

  @override
  String get questFocus25 => 'ركّز لمدة 25 دقيقة';

  @override
  String get questFocus25Hint => 'جلسة تركيز واحدة لا تقل عن 25 دقيقة.';

  @override
  String get questSelfTest => 'اختبر نفسك بعد الدراسة';

  @override
  String get questSelfTestHint => 'اكتب ما تتذكره بعد جلسة تركيز.';

  @override
  String get questWorkout => 'أنهِ تمرينًا';

  @override
  String get questWorkoutHint => 'نصف مجموعات أي خطة على الأقل.';

  @override
  String get questGo => 'ابدأ';

  @override
  String get questClaim => 'احصل على +20 نقطة خبرة';

  @override
  String get questClaimed => 'تم الحصول على +20 نقطة خبرة';

  @override
  String get questsAllDone => 'أنجزت كل المهام. نراك غدًا!';

  @override
  String get questsNote =>
      'المهام الفائتة لا تُكلّفك شيئًا. مهام جديدة كل يوم.';

  @override
  String get todayStatsTitle => 'اليوم حتى الآن';

  @override
  String get statXpToday => 'نقاط اليوم';

  @override
  String get statFocusMinutes => 'دقائق التركيز';

  @override
  String get statQuests => 'المهام';

  @override
  String questsProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get historyTitle => 'نقاط الخبرة عبر الوقت';

  @override
  String get range7 => '7 أيام';

  @override
  String get range30 => '30 يومًا';

  @override
  String historyTotal(int xp) {
    return '$xp نقطة خبرة في هذه الفترة';
  }

  @override
  String chartSemantics(int days, int xp) {
    return 'نقاط الخبرة لكل يوم خلال آخر $days يومًا، والمجموع $xp نقطة خبرة';
  }

  @override
  String get totalsTitle => 'منذ البداية';

  @override
  String get totalFocus => 'وقت التركيز';

  @override
  String get totalSessions => 'جلسات التركيز';

  @override
  String get totalWorkouts => 'التمارين';

  @override
  String get totalCardsLearned => 'بطاقات مكتملة';

  @override
  String get totalCardsMastered => 'بطاقات متقنة';

  @override
  String get recentTitle => 'النشاط الأخير';

  @override
  String get recentEmpty => 'ستظهر مكافآتك هنا.';

  @override
  String get activityFocus => 'جلسة تركيز';

  @override
  String get activitySelfTest => 'اختبار ذاتي';

  @override
  String get activityWorkout => 'تمرين';

  @override
  String get activityCardAction => 'تطبيق بطاقة';

  @override
  String get activityReflection => 'تأمّل';

  @override
  String get activityCardReview => 'مراجعة بطاقة';

  @override
  String get activityQuest => 'مهمة يومية';

  @override
  String get totalActiveDays => 'أيام النشاط';

  @override
  String get deleteSubject => 'احذف المادة';

  @override
  String deleteSubjectTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteSubjectBody =>
      'ستُحذف جلسات التركيز والبطاقات التعليمية الخاصة بها أيضًا. نقاط الخبرة التي حصلت عليها تبقى.';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get cautionSwitch => 'التمرين بحذر';

  @override
  String get cautionSwitchBody =>
      'فعّل هذا إذا أخبرك طبيب بالحد من التمارين، أو إذا شعرت بألم في الصدر أو إغماء أو دوخة عند النشاط. ستحصل على الخطط اللطيفة فقط.';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي';

  @override
  String questBonus(int xp, String attribute) {
    return '+$xp نقطة خبرة · $attribute';
  }

  @override
  String get topicAll => 'الكل';

  @override
  String get topicLearning => 'التعلّم';

  @override
  String get topicBody => 'الجسم';

  @override
  String get topicHealth => 'الصحة';

  @override
  String get topicMind => 'العقل';

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String achievementsCount(int unlocked, int total) {
    return 'تم فتح $unlocked من $total';
  }

  @override
  String achievementUnlocked(String name) {
    return 'إنجاز جديد: $name';
  }

  @override
  String get achFirstCard => 'الخطوة الأولى';

  @override
  String get achFirstCardHint => 'أكمل أول بطاقة معرفة.';

  @override
  String get achFiveCards => 'عقل فضولي';

  @override
  String get achFiveCardsHint => 'أكمل 5 بطاقات معرفة.';

  @override
  String get achFirstMastery => 'إتقان';

  @override
  String get achFirstMasteryHint => 'اجتز المراجعات الخمس لبطاقة واحدة.';

  @override
  String get achFirstFocus => 'في قمة التركيز';

  @override
  String get achFirstFocusHint => 'أنهِ جلسة تركيز تمنح نقاط خبرة.';

  @override
  String get achTenFocus => 'العمل العميق';

  @override
  String get achTenFocusHint => 'أنهِ 10 جلسات تركيز تمنح نقاط خبرة.';

  @override
  String get achFiveSelfTests => 'مختبر نفسه';

  @override
  String get achFiveSelfTestsHint => 'اكتب 5 اختبارات ذاتية بعد المذاكرة.';

  @override
  String get achFirstWorkout => 'أول عرق';

  @override
  String get achFirstWorkoutHint => 'أنهِ أول تمرين لك.';

  @override
  String get achTenWorkouts => 'عادة قوية';

  @override
  String get achTenWorkoutsHint => 'أنهِ 10 تمارين.';

  @override
  String get achFiveReviews => 'حافظ الذاكرة';

  @override
  String get achFiveReviewsHint => 'اجتز 5 مراجعات للبطاقات.';

  @override
  String get achAllQuests => 'يوم كامل';

  @override
  String get achAllQuestsHint => 'احصل على مكافآت المهام الثلاث في يوم واحد.';

  @override
  String get achSevenDays => 'أسبوع من الجهد';

  @override
  String get achSevenDaysHint =>
      'كن نشطًا في 7 أيام مختلفة، ولا يلزم أن تكون متتالية.';

  @override
  String get achLevelThree => 'في صعود';

  @override
  String get achLevelThreeHint => 'صل إلى المستوى 3.';

  @override
  String get checkInTitle => 'تسجيل الحال اليومي';

  @override
  String get checkInPrompt => 'كيف حالك اليوم؟ يستغرق نحو 20 ثانية.';

  @override
  String get checkInStart => 'سجّل حالك';

  @override
  String get checkInEdit => 'تعديل';

  @override
  String get checkInDoneLine => 'سجّلت حالك اليوم.';

  @override
  String get checkInMood => 'المزاج';

  @override
  String get checkInEnergy => 'الطاقة';

  @override
  String get checkInSleep => 'نوم الليلة الماضية';

  @override
  String get score1 => 'منخفض جدًا';

  @override
  String get score2 => 'منخفض';

  @override
  String get score3 => 'متوسط';

  @override
  String get score4 => 'جيد';

  @override
  String get score5 => 'جيد جدًا';

  @override
  String get checkInNoteHint => 'هل يشغل بالك شيء؟ (اختياري)';

  @override
  String get checkInSave => 'احفظ التسجيل';

  @override
  String checkInSavedXp(int xp) {
    return 'تم الحفظ. +$xp نقطة خبرة';
  }

  @override
  String get checkInUpdated => 'تم تحديث تسجيل اليوم.';

  @override
  String get checkInPrivacy =>
      'تبقى إجاباتك على هذا الجهاز. تساعدك على ملاحظة الأنماط، وليست اختبارًا صحيًا.';

  @override
  String get checkInSupport =>
      'مرّت عليك عدة أيام صعبة هذا الأسبوع. الحديث مع شخص تثق به، مثل صديق أو أحد أفراد العائلة أو معلم أو طبيب، قد يساعدك. إذا كنت في خطر، اتصل برقم الطوارئ في بلدك.';

  @override
  String get checkInWeekTitle => 'تسجيلات هذا الأسبوع';

  @override
  String get checkInWeekEmpty =>
      'لا توجد تسجيلات هذا الأسبوع بعد. سجّل حالك من تبويب اليوم.';

  @override
  String checkInCount(int count) {
    return '$count من 7 أيام';
  }

  @override
  String checkInAverages(String mood, String energy, String sleep) {
    return 'المتوسط من 5: المزاج $mood، الطاقة $energy، النوم $sleep';
  }

  @override
  String get activityCheckIn => 'تسجيل الحال';

  @override
  String get habitsTitle => 'عاداتي';

  @override
  String get habitsEmpty =>
      'اختر شيئًا صغيرًا تفعله كل يوم، مثل «اقرأ 10 صفحات» أو «اشرب الماء بعد الاستيقاظ».';

  @override
  String get habitAdd => 'أضف عادة';

  @override
  String get habitEdit => 'عدّل العادة';

  @override
  String get habitNameLabel => 'العادة';

  @override
  String habitDays(int count) {
    return '$count من 7 أيام هذا الأسبوع';
  }

  @override
  String habitXp(int xp) {
    return 'أحسنت. +$xp نقطة خبرة';
  }

  @override
  String get habitLimit =>
      'أحسنت. العادات تمنح نقاط خبرة لثلاث عادات في اليوم كحد أقصى.';

  @override
  String habitDeleteTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get habitDeleteBody =>
      'ستُحذف علامات الإنجاز. نقاط الخبرة التي كسبتها تبقى.';

  @override
  String get habitDelete => 'احذف العادة';

  @override
  String get habitsMax => 'لديك 5 عادات. الالتزام بعادات قليلة أسهل من الكثير.';

  @override
  String get activityHabit => 'عادة';

  @override
  String get settingsBackup => 'النسخ الاحتياطي';

  @override
  String get backupCopy => 'انسخ نسخة احتياطية';

  @override
  String get backupCopyHint =>
      'ينسخ كل بياناتك كنص. الصقه في مكان آمن، مثل ملاحظة لنفسك.';

  @override
  String get backupCopied =>
      'تم نسخ النسخة الاحتياطية. فيها ملاحظاتك، فاحتفظ بها لنفسك.';

  @override
  String get backupRestore => 'استعد من نسخة احتياطية';

  @override
  String get backupRestoreHint => 'يستبدل بيانات هذا الجهاز بنسخة احتياطية.';

  @override
  String get backupPasteLabel => 'الصق النسخة الاحتياطية هنا';

  @override
  String get backupRestoreBody =>
      'الصق نص النسخة الاحتياطية الذي نسخته سابقًا. سيحل محل كل ما على هذا الجهاز.';

  @override
  String get backupRestoreButton => 'استعد';

  @override
  String get backupConfirmTitle => 'استبدال كل البيانات؟';

  @override
  String get backupConfirmBody =>
      'ستُحذف بياناتك الحالية على هذا الجهاز وتحل محلها النسخة الاحتياطية. لا يمكن التراجع عن ذلك.';

  @override
  String get backupReplace => 'استبدل';

  @override
  String get backupRestored => 'تمت استعادة النسخة الاحتياطية.';

  @override
  String get backupErrorNotBackup =>
      'هذا النص ليس نسخة احتياطية من نظام الطالب، أو أن جزءًا منه مفقود.';

  @override
  String get backupErrorTooNew =>
      'هذه النسخة من إصدار أحدث من التطبيق. حدّث التطبيق أولًا.';

  @override
  String get backupCopyFailed =>
      'لم ينجح النسخ هنا. حاول مرة أخرى، أو استخدم متصفحًا آخر.';

  @override
  String get goalsTitle => 'أهداف الأسبوع';

  @override
  String get goalsWindow => 'آخر 7 أيام';

  @override
  String goalsMet(int met, int total) {
    return 'تحقق $met من $total';
  }

  @override
  String get goalsEdit => 'عدّل الأهداف';

  @override
  String get goalFocus => 'دقائق التركيز';

  @override
  String get goalWorkouts => 'التمارين';

  @override
  String get goalActiveDays => 'الأيام النشطة';

  @override
  String goalValue(int done, int goal) {
    return '$done من $goal';
  }

  @override
  String get goalNone => 'بلا هدف';

  @override
  String get goalsNote =>
      'الأهداف تساعدك على التخطيط. لا تمنح نقاط خبرة، ولا يكلّفك تفويت أحدها شيئًا.';

  @override
  String get calendarTitle => 'تقويم النشاط';

  @override
  String calendarSemantics(int active, int days) {
    return 'نشِط في $active من آخر $days يومًا';
  }

  @override
  String get calendarLess => 'أقل';

  @override
  String get calendarMore => 'أكثر';

  @override
  String breakStart(int minutes) {
    return 'خذ استراحة $minutes دقائق';
  }

  @override
  String get breakTitle => 'استراحة';

  @override
  String get breakTip => 'قف أو تمدّد أو اشرب بعض الماء، واترك هاتفك في مكانه.';

  @override
  String get breakOver => 'انتهت الاستراحة. هل أنت مستعد للجلسة التالية؟';

  @override
  String get nextSession => 'ابدأ الجلسة التالية';

  @override
  String subjectWeekMinutes(int minutes) {
    return '$minutes دقيقة في آخر 7 أيام';
  }

  @override
  String get breakMoves => 'جرّب حركات استراحة المذاكرة (5 دقائق)';

  @override
  String get searchCards => 'ابحث في البطاقات';

  @override
  String get noCardsFound => 'لا توجد بطاقات تطابق بحثك.';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String focusStillOpen(String subject) {
    return 'جلسة $subject ما زالت مفتوحة';
  }

  @override
  String focusFinishFirst(String subject) {
    return 'أنهِ جلسة $subject أو ألغِها أولًا.';
  }

  @override
  String get planFilterAll => 'الكل';

  @override
  String get planFilterShort => '15 دقيقة أو أقل';

  @override
  String get planFilterStrength => 'قوة';

  @override
  String get planFilterCardio => 'كارديو';

  @override
  String get planFilterGentle => 'لطيف';

  @override
  String get trainNoMatch =>
      'لا توجد خطط أخرى من هذا النوع تناسب مستواك ومعداتك بعد.';

  @override
  String get subjectHistory => 'الجلسات السابقة';

  @override
  String get subjectHistoryEmpty =>
      'لا توجد جلسات بعد. ستظهر هنا جلسات التركيز المنتهية والملاحظات التي تكتبها من ذاكرتك.';

  @override
  String subjectHistoryTotal(int count, int minutes) {
    return 'عدد الجلسات: $count · المجموع $minutes دقيقة';
  }

  @override
  String sessionFocused(int minutes) {
    return '$minutes دقيقة تركيز';
  }

  @override
  String sessionRating(int rating) {
    return 'الفهم: $rating من 5';
  }

  @override
  String get sessionNoNotes => 'لم تُكتب ملاحظات';

  @override
  String planLastDone(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'آخر مرة قبل $days يومًا',
      few: 'آخر مرة قبل $days أيام',
      two: 'آخر مرة قبل يومين',
      one: 'أنجزتها أمس',
      zero: 'أنجزتها اليوم',
    );
    return '$_temp0';
  }

  @override
  String get pastWorkouts => 'التمارين السابقة';

  @override
  String get pastWorkoutsEmpty =>
      'لا توجد تمارين بعد. ستظهر هنا التمارين المنتهية ومستوى جهدك وملاحظاتك.';

  @override
  String workoutSetsDone(int done, int planned) {
    return '$done من $planned مجموعات';
  }

  @override
  String get flashcards => 'البطاقات التعليمية';

  @override
  String get flashcardsIntro =>
      'اكتب سؤالًا على الوجه الأمامي والإجابة على الخلفي. في كل مرة تعرفها تتأخر المراجعة التالية: بعد 1 ثم 2 ثم 4 ثم 8 ثم 16 يومًا.';

  @override
  String get flashcardsEmpty =>
      'لا توجد بطاقات بعد. أضف أول بطاقة بالزر في الأسفل.';

  @override
  String get addFlashcard => 'إضافة بطاقة';

  @override
  String get editFlashcard => 'تعديل البطاقة';

  @override
  String get flashcardQuestion => 'السؤال (الوجه الأمامي)';

  @override
  String get flashcardAnswer => 'الإجابة (الوجه الخلفي)';

  @override
  String get flashcardDueNow => 'مستحقة الآن';

  @override
  String flashcardsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بطاقة للمراجعة',
      few: '$count بطاقات للمراجعة',
      two: 'بطاقتان للمراجعة',
      one: 'بطاقة واحدة للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get reviewFlashcards => 'راجع الآن';

  @override
  String get showAnswer => 'أظهر الإجابة';

  @override
  String get knewIt => 'عرفتها';

  @override
  String get notYet => 'ليس بعد';

  @override
  String flashcardsReviewDone(int known, int total) {
    return 'انتهت المراجعة. عرفت $known من $total.';
  }

  @override
  String get flashcardsNoneDue => 'لا شيء للمراجعة الآن. عد لاحقًا.';

  @override
  String get flashcardsTip => 'حاول أن تجيب بصوت عالٍ أو على ورقة قبل أن تنظر.';

  @override
  String get deleteFlashcard => 'حذف البطاقة';

  @override
  String flashcardNext(String date) {
    return 'المراجعة التالية: $date';
  }

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'مثل الجهاز';

  @override
  String get questCheckIn => 'سجّل حالك اليوم';

  @override
  String get questCheckInHint => 'سجّل مزاجك وطاقتك ونومك. نحو 20 ثانية.';

  @override
  String get weekReportTitle => 'هذا الأسبوع';

  @override
  String get weekReportNote =>
      'آخر 7 أيام بجانب الأيام السبعة التي قبلها. الأسابيع الأخف طبيعية، والراحة لها قيمتها أيضًا.';

  @override
  String get weekXp => 'نقاط الخبرة';

  @override
  String get weekFocus => 'دقائق التركيز';

  @override
  String get weekWorkouts => 'التمارين';

  @override
  String get weekCards => 'بطاقات طبّقتها';

  @override
  String get weekActiveDays => 'أيام النشاط';

  @override
  String weekLastWeek(String value) {
    return 'الأسبوع الماضي: $value';
  }

  @override
  String get weekMore => 'أكثر من الأسبوع الماضي';

  @override
  String get myReflections => 'تأملاتي';

  @override
  String get reflectionsIntro =>
      'ما كتبته بعد كل بطاقة، من الأحدث إلى الأقدم. اضغط على أي منها لفتح بطاقتها مجددًا.';

  @override
  String get reflectionsEmpty =>
      'لا توجد تأملات بعد. أكمل بطاقة معرفة واكتب جملة واحدة في خطوة التأمل، وستظهر هنا.';

  @override
  String get ideaOfTheDay => 'فكرة اليوم';

  @override
  String get ideaOpen => 'افتح هذه البطاقة';

  @override
  String get ideaReadAgain => 'اقرأها مجددًا';

  @override
  String get saveCard => 'احفظ هذه البطاقة';

  @override
  String get unsaveCard => 'أزلها من المحفوظات';

  @override
  String savedCardsFilter(int count) {
    return 'المحفوظة ($count)';
  }

  @override
  String get noSavedCards =>
      'لا توجد بطاقات محفوظة بعد. افتح بطاقة واضغط على علامة الحفظ في الأعلى لتبقى هنا.';

  @override
  String get examsTitle => 'الاختبارات';

  @override
  String get addExam => 'أضف اختبارًا';

  @override
  String get examsEmpty =>
      'أضف اختبارًا قادمًا لترى كم يومًا بقي. توزيع الدراسة على تلك الأيام أفضل من الحفظ المكثّف في آخر لحظة.';

  @override
  String get examName => 'اسم الاختبار، مثل نهائي الرياضيات';

  @override
  String get changeDate => 'غيّر التاريخ';

  @override
  String get examToday => 'اليوم';

  @override
  String get examTomorrow => 'غدًا';

  @override
  String examInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get deleteExam => 'احذف الاختبار';

  @override
  String deleteExamTitle(String name) {
    return 'حذف \"$name\"؟';
  }
}
