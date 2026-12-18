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
}
