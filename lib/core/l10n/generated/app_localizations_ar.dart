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
      'ستُحذف بيانات ملفك الشخصي وإعداداتك من هذا الجهاز، ولا يمكن التراجع عن ذلك.';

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
      'جلسات الدراسة والتمارين وبطاقات المعرفة تمنحك نقاط خبرة، وستُضاف في المراحل 4 إلى 6.';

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
}
