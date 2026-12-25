// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Iam - hero';

  @override
  String get home => 'الرئيسية';

  @override
  String get create => 'إنشاء';

  @override
  String get library => 'المكتبة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get createFirstStory => 'أنشئ القصة الأولى';

  @override
  String get profileIncompleteTitle => 'هذه القلعة تحتاج إلى بطل!';

  @override
  String get profileIncompleteBody => 'أضف طفلاً، وستكون كل القصص هنا عنه.';

  @override
  String get setUpProfile => 'إضافة ملف';

  @override
  String get readingAs => 'القراءة باسم';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingAfternoon => 'طاب نهارك';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String get greetingNight => 'طابت ليلتك';

  @override
  String get greetingDraftsWaiting => 'قصص جديدة تنتظر أن يقرأها أحد الوالدين.';

  @override
  String get greetingCreateStory => 'قصة هذه الليلة لم تُكتب بعد.';

  @override
  String get keepReading => 'تابع القراءة';

  @override
  String get newStory => 'قصة جديدة';

  @override
  String readingBadgesEarned(int earned, int total) {
    return '$earned من $total';
  }

  @override
  String draftsWaitingForReview(int count) {
    return 'مسودات بانتظار المراجعة: $count';
  }

  @override
  String get draftsWaitingHint => 'للوالدين فقط · لا تظهر على الرف';

  @override
  String get onTheShelf => 'على الرف';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get editProfile => 'تعديل ملف البطل';

  @override
  String get profileTitle => 'ملف البطل';

  @override
  String get profilesTitle => 'ملفات الأبطال';

  @override
  String get profilesSubtitle =>
      'أضف ملفًا خاصًا لكل طفل يمكنه أن يكون بطل قصة.';

  @override
  String get addProfile => 'إضافة ملف';

  @override
  String get manageProfiles => 'إدارة ملفات الأبطال';

  @override
  String profileCount(int count) {
    return 'الملفات: $count';
  }

  @override
  String get noProfilesTitle => 'لا توجد ملفات أبطال بعد';

  @override
  String get noProfilesBody => 'أضف ملف الطفل الأول لبدء إنشاء قصص مخصصة.';

  @override
  String get profileIntro =>
      'تبقى معلومات هذا الطفل على الجهاز ولا تُحفظ أبدًا في الشفرة المصدرية للتطبيق.';

  @override
  String get childName => 'اسم الطفل';

  @override
  String get age => 'العمر';

  @override
  String get genderTitle => 'هل هذا البطل فتاة أم فتى؟';

  @override
  String get girl => 'فتاة';

  @override
  String get boy => 'فتى';

  @override
  String get genderRequired => 'اختر فتاة أو فتى.';

  @override
  String get genderNotSet => 'لم يتم اختيار فتاة أو فتى';

  @override
  String get referencePhoto => 'الصورة المرجعية';

  @override
  String get choosePhoto => 'اختيار صورة';

  @override
  String get replacePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get saveProfile => 'حفظ الملف';

  @override
  String get profileSaved => 'تم حفظ الملف';

  @override
  String get nameRequired => 'أدخل اسم الطفل.';

  @override
  String get ageInvalid => 'أدخل عمرًا من 1 إلى 17.';

  @override
  String get birthDate => 'تاريخ الميلاد';

  @override
  String get chooseBirthDate => 'اختر تاريخ الميلاد';

  @override
  String get changeBirthDate => 'تغيير التاريخ';

  @override
  String get birthDateHelper =>
      'يتحدّث العمر المستخدم في القصص تلقائيًا في كل عيد ميلاد.';

  @override
  String birthDateLegacyAge(int age) {
    return 'العمر المحفوظ: $age. اختر تاريخ ميلاد ليبقى صحيحًا.';
  }

  @override
  String get birthDateRequired => 'اختر تاريخ ميلاد الطفل.';

  @override
  String get photoTooLarge => 'اختر صورة أصغر من 2 ميغابايت.';

  @override
  String get photoReadFailed => 'تعذرت قراءة الصورة المحددة.';

  @override
  String get photoRequired => 'اختر صورة مرجعية.';

  @override
  String get createStoryTitle => 'قصة جديدة';

  @override
  String get whoIsTheHero => 'من هو البطل؟';

  @override
  String get add => 'إضافة';

  @override
  String heroAgeGender(int age, String gender) {
    return '$age · $gender';
  }

  @override
  String get whatHappens => 'ماذا يحدث؟';

  @override
  String get lessonHint => 'والدرس الذي تعلّمه';

  @override
  String get howLong => 'ما طولها؟';

  @override
  String get pages => 'صفحات';

  @override
  String get textPerPage => 'النص في كل صفحة';

  @override
  String get textLittle => 'قليل';

  @override
  String get textSome => 'متوسط';

  @override
  String get textLots => 'كثير';

  @override
  String sentencesPerPage(int min, int max) {
    return 'من $min إلى $max جمل';
  }

  @override
  String get storyMood => 'الإحساس';

  @override
  String get moodCalm => 'هادئة';

  @override
  String get moodCheerful => 'مبهجة';

  @override
  String get moodAdventurous => 'مغامرة';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نحو $count دقيقة للقراءة',
      few: 'نحو $count دقائق للقراءة',
      two: 'نحو دقيقتين للقراءة',
      one: 'نحو دقيقة للقراءة',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryTitle => 'لحظة حقيقية (اختياري)';

  @override
  String get storyMemoryIntro =>
      'تُرسل هذه الكلمات مع القصة. إذا اخترت أشخاصًا محفوظين فسنسألك أولًا إن كان يمكن إرسال صورهم أيضًا.';

  @override
  String get storyMemoryEvent => 'حدث حقيقي';

  @override
  String get storyMemoryEventHint => 'أول يوم في المدرسة';

  @override
  String get storyMemoryObject => 'شيء مفضّل';

  @override
  String get storyMemoryObjectHint => 'حقيبة حمراء';

  @override
  String get personRoleMother => 'الأم';

  @override
  String get personRoleFather => 'الأب';

  @override
  String get personRoleSister => 'الأخت';

  @override
  String get personRoleBrother => 'الأخ';

  @override
  String get personRoleGrandmother => 'الجدة';

  @override
  String get personRoleGrandfather => 'الجد';

  @override
  String get storyMemoryPeople => 'من يشارك في المغامرة؟';

  @override
  String get storyMemoryName => 'الاسم (اختياري)';

  @override
  String get storyMemoryOthers => 'شخص آخر';

  @override
  String get storyMemoryAddPerson => 'إضافة شخص';

  @override
  String storyMemoryRemovePerson(String role) {
    return 'إزالة $role';
  }

  @override
  String get storyPersonAddPhoto => 'إضافة صورة';

  @override
  String storyPersonAddPhotoOf(String name) {
    return 'إضافة صورة لـ $name';
  }

  @override
  String storyPersonEdit(String name) {
    return 'تعديل $name';
  }

  @override
  String storyPeopleFull(int count, String name) {
    return 'يمكن أن يشارك $count أشخاص. تم حفظ $name لقصة أخرى.';
  }

  @override
  String get personRoleFriend => 'صديق';

  @override
  String storyMemoryPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryPreviewTitle => 'تفاصيل تُرسل مع القصة';

  @override
  String storyMemoryPreviewEvent(String event) {
    return 'الحدث: $event';
  }

  @override
  String storyMemoryPreviewObject(String object) {
    return 'الشيء المفضّل: $object';
  }

  @override
  String storyMemoryPreviewPerson(String name, String role) {
    return '$name، $role';
  }

  @override
  String get birthdayBookTitle => 'كتاب عيد ميلاد';

  @override
  String get birthdayBookIntro =>
      'قصة تحتفل بعيد الميلاد. يُرسل العمر والمحطات فقط. أما الإهداء فيبقى على هذا الجهاز.';

  @override
  String get birthdayAgeLabel => 'العمر الذي نحتفل به';

  @override
  String birthdayAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age سنوات',
      two: 'سنتان',
      one: 'سنة',
    );
    return '$_temp0';
  }

  @override
  String get birthdayYounger => 'أصغر بسنة';

  @override
  String get birthdayOlder => 'أكبر بسنة';

  @override
  String get birthdayHighlightsTitle => 'أجمل محطات العام (حتى 5)';

  @override
  String get birthdayHighlightLabel => 'محطة';

  @override
  String get birthdayHighlightHint => 'تعلّم ركوب الدراجة';

  @override
  String get birthdayHighlightRemove => 'احذف هذه المحطة';

  @override
  String get birthdayHighlightAdd => 'أضف محطة';

  @override
  String get birthdayFromBooks => 'من الكتب السابقة';

  @override
  String get birthdayDedicationLabel => 'الإهداء (اختياري)';

  @override
  String get birthdayDedicationHint => 'عيد ميلاد سعيد من كلنا';

  @override
  String get birthdayPreviewTitle => 'تفاصيل عيد الميلاد المرسلة مع القصة';

  @override
  String birthdayPreviewAge(int age) {
    return 'نحتفل بعمر $age';
  }

  @override
  String birthdayPreviewHighlight(String text) {
    return 'محطة: $text';
  }

  @override
  String birthdayPreviewDedication(String text) {
    return 'الإهداء، يبقى على هذا الجهاز: $text';
  }

  @override
  String get lookAndLanguage => 'الشكل واللغة';

  @override
  String get storyLanguageEnglish => 'English';

  @override
  String get storyLanguageArabic => 'العربية';

  @override
  String get storyLanguageSwedish => 'Svenska';

  @override
  String get storyLanguageSomali => 'Soomaali';

  @override
  String get writeTheStory => 'اكتب القصة';

  @override
  String get demoGeneratorLabel => 'تجريبي';

  @override
  String get localAiGeneratorLabel => 'ذكاء اصطناعي محلي';

  @override
  String get profileSelectionRequired => 'اختر الطفل الذي سيكون بطل القصة.';

  @override
  String get theme => 'موضوع المغامرة';

  @override
  String get themeHint => 'مثال: حديقة على القمر';

  @override
  String get moral => 'الدرس أو القيمة';

  @override
  String get pictureBookStyle => 'كتاب مصور';

  @override
  String get watercolorStyle => 'ألوان مائية';

  @override
  String get threeDStyle => 'ثلاثي الأبعاد ملون';

  @override
  String get classicWatercolorStyle => 'ألوان مائية كلاسيكية';

  @override
  String get paperCutoutStyle => 'قصاصات ورقية';

  @override
  String get coloredPencilStyle => 'أقلام ملونة';

  @override
  String get cozy3dStyle => 'ثلاثي الأبعاد دافئ';

  @override
  String get scandinavianStyle => 'طراز اسكندنافي';

  @override
  String get arabicStorybookStyle => 'حكاية عربية مصورة';

  @override
  String get demoModeNotice =>
      'ينشئ الوضع التجريبي قصة نموذجية مميزة بوضوح دون كمبيوتر ودون ذكاء اصطناعي. غيّر مولّد القصص إلى الذكاء الاصطناعي المحلي في الإعدادات للكتابة على كمبيوتر العائلة.';

  @override
  String get themeRequired => 'صف موضوع المغامرة.';

  @override
  String get moralRequired => 'أضف درسًا أو قيمة.';

  @override
  String get generatingTitle => 'نبني المغامرة';

  @override
  String get generatingBody => 'نكتب الصفحات ونجهز الكتاب المحلي الخاص…';

  @override
  String get storyCreated => 'القصة جاهزة';

  @override
  String get libraryTitle => 'الرف';

  @override
  String get librarySubtitle => 'محفوظة على هذا الجهاز فقط';

  @override
  String get libraryStoredWithPc => 'متزامنة مع حاسوب العائلة';

  @override
  String get searchStoryTitles => 'ابحث في العناوين';

  @override
  String get clearStorySearch => 'مسح البحث';

  @override
  String get emptyLibraryTitle => 'رف الكتب بانتظارك';

  @override
  String get emptyLibraryBody => 'أنشئ المغامرة الأولى وستظهر هنا.';

  @override
  String get openStory => 'فتح القصة';

  @override
  String get delete => 'حذف';

  @override
  String get deleteStoryTitle => 'حذف هذه القصة؟';

  @override
  String get deleteStoryBody => 'ستُحذف القصة نهائيًا من هذا الجهاز.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirmDelete => 'حذف نهائي';

  @override
  String get readStory => 'قراءة القصة';

  @override
  String get previousPage => 'السابق';

  @override
  String get nextPage => 'التالي';

  @override
  String pageProgress(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get readToMe => 'اقرأ لي';

  @override
  String get playNarration => 'تشغيل السرد';

  @override
  String get pauseNarration => 'إيقاف السرد مؤقتًا';

  @override
  String get resumeNarration => 'متابعة السرد';

  @override
  String get stopNarration => 'إيقاف السرد';

  @override
  String get narrationUnavailable => 'لا يوجد صوت متوافق مثبت لهذه اللغة.';

  @override
  String get narrationRecordTitle => 'سجّل صوتك';

  @override
  String get narrationRecordIntro =>
      'اقرأ كل صفحة بصوت عالٍ. تبقى التسجيلات على هذا الجهاز ولا تُرفع ولا تُطبع في ملف PDF ولا تُحفظ في ملف القصة.';

  @override
  String narrationRecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سُجّلت $count صفحة',
      many: 'سُجّلت $count صفحة',
      few: 'سُجّلت $count صفحات',
      two: 'سُجّلت صفحتان',
      one: 'سُجّلت صفحة واحدة',
      zero: 'لم تُسجَّل أي صفحة بعد',
    );
    return '$_temp0';
  }

  @override
  String narrationRecordingNow(int seconds) {
    return 'جارٍ التسجيل... $seconds ث';
  }

  @override
  String get narrationRecordReview =>
      'استمع ثم احتفظ بالتسجيل أو أعد المحاولة.';

  @override
  String get narrationRecordOutdated => 'تغيّرت كلمات الصفحة. سجّلها من جديد.';

  @override
  String get narrationRecordSaved => 'تم التسجيل. صوتك يقرأ هذه الصفحة.';

  @override
  String get narrationRecordNone =>
      'لا يوجد تسجيل. صوت الجهاز يقرأ هذه الصفحة.';

  @override
  String get narrationRecordStart => 'سجّل';

  @override
  String get narrationRecordReplace => 'سجّل مرة أخرى';

  @override
  String get narrationRecordStop => 'إيقاف';

  @override
  String get narrationRecordKeep => 'احتفظ';

  @override
  String get narrationRecordListen => 'استمع';

  @override
  String get narrationRecordRetry => 'حاول مرة أخرى';

  @override
  String get narrationRecordDelete => 'احذف التسجيل';

  @override
  String get narrationRecordDenied =>
      'الميكروفون محظور. اسمح به من إعدادات المتصفح ثم حاول مرة أخرى.';

  @override
  String get narrationRecordNoMic =>
      'لم يتم العثور على ميكروفون في هذا الجهاز.';

  @override
  String get narrationRecordUnsupported =>
      'لا يستطيع هذا المتصفح التسجيل هنا. افتح التطبيق في Safari أو Chrome أو Firefox عبر رابط آمن.';

  @override
  String get narrationRecordFailed => 'لم ينجح التسجيل. حاول مرة أخرى.';

  @override
  String get narrationRecordInterrupted =>
      'توقف التسجيل لأن التطبيق لم يعد ظاهرًا على الشاشة. سجّل هذه الصفحة مرة أخرى.';

  @override
  String get narrationRecordSaveFailed => 'تعذّر حفظ التسجيل على هذا الجهاز.';

  @override
  String get narrationRecordEntry => 'سجّل صوتك';

  @override
  String get settingsTitle => 'الإعدادات والخصوصية';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get privacyTitle => 'محلي وخاص';

  @override
  String get privacyBody =>
      'تبقى بيانات الملفات والصور والقصص في التخزين المحلي لهذا الجهاز ما لم تُصدّر نسخة احتياطية مشفرة يدوياً. لا تُستخدم تحليلات أو خدمة سحابية مدفوعة.';

  @override
  String get deleteAllData => 'حذف جميع البيانات المحلية';

  @override
  String get deleteAllTitle => 'حذف كل شيء؟';

  @override
  String get deleteAllBody =>
      'سيتم حذف جميع الملفات وأفراد العائلة والصور والقصص نهائيًا من هذا الجهاز.';

  @override
  String get allDataDeleted => 'تم حذف جميع البيانات المحلية';

  @override
  String get aboutTitle => 'عن Iam - hero';

  @override
  String get aboutBody =>
      'كتاب قصص عائلي خاص. تُكتب القصص بنموذج Ollama محلي وتُرسم الصور بواسطة ComfyUI، وكلاهما على كمبيوترك.';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get swedish => 'السويدية';

  @override
  String get somali => 'الصومالية';

  @override
  String get somethingWentWrong => 'حدث خطأ ما.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get demoBadge => 'تجريبي';

  @override
  String yearsOld(int age) {
    return 'العمر $age سنوات';
  }

  @override
  String storyByHero(String name) {
    return 'مغامرة من بطولة $name';
  }

  @override
  String get myKingdom => 'مملكتي';

  @override
  String get kingdomTitle => 'مملكتي';

  @override
  String get kingdomSubtitle => 'اختر مظهرك وشاهد شاراتك.';

  @override
  String get activeHero => 'البطل الحالي';

  @override
  String get chooseHero => 'اختر طفلاً';

  @override
  String get editHeroProfile => 'تعديل الاسم والملف';

  @override
  String get addAnotherHero => 'إضافة بطل آخر';

  @override
  String get parentSecurityTitle => 'حماية الوالدين';

  @override
  String get parentSecurityBody =>
      'يحمي رمز PIN محلي اختياري الملفات ومملكتي والإعدادات والحذف. وهو لا يغني عن حماية الجهاز.';

  @override
  String get parentPin => 'رمز PIN للوالدين';

  @override
  String get parentPinConfigured => 'رمز PIN للوالدين مفعّل على هذا الجهاز.';

  @override
  String get parentPinNotConfigured =>
      'لم يتم تعيين رمز PIN. أدوات الوالدين مفتوحة حالياً.';

  @override
  String get setParentPin => 'تعيين رمز PIN';

  @override
  String get newStoryReadFirst => 'اقرأ كتابًا أولًا';

  @override
  String get newStoryReadFirstTitle => 'حان وقت قراءة كتاب!';

  @override
  String get newStoryReadFirstBody =>
      'هناك كتب تنتظرك. اقرأ واحدًا ثم اصنع قصة جديدة.';

  @override
  String get newStoryGrownUp => 'عند أحد الكبار قصة لمراجعتها';

  @override
  String get newStoryGrownUpBody =>
      'قصة جديدة تنتظر أحد الكبار ليراجعها. اطلب منه ذلك ثم عد.';

  @override
  String get unreadLimitTitle => 'كتب للقراءة قبل قصة جديدة';

  @override
  String get unreadLimitBody =>
      'الطفل الذي لديه هذا العدد من الكتب غير المقروءة يقرأ كتابًا قبل صنع قصة جديدة.';

  @override
  String unreadLimitValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كتاب غير مقروء',
      many: '$count كتابًا غير مقروء',
      few: '$count كتب غير مقروءة',
      two: 'كتابان غير مقروءين',
      one: 'كتاب واحد غير مقروء',
      zero: 'متوقف',
    );
    return '$_temp0';
  }

  @override
  String get unreadLimitChooseTitle => 'كتب غير مقروءة قبل التوقف';

  @override
  String get unreadLimitNoPinTitle => 'عيّن رمز PIN للوالدين أولًا';

  @override
  String get unreadLimitNoPinBody =>
      'يجب أن يغيّر هذا أحد الوالدين فقط. أنشئ رمز PIN للوالدين في هذه الصفحة ثم عد.';

  @override
  String get changeParentPin => 'تغيير الرمز';

  @override
  String get removeParentPin => 'إزالة الرمز';

  @override
  String get lockParentArea => 'القفل الآن';

  @override
  String get parentAreaLocked => 'قسم الوالدين مقفل';

  @override
  String get enterParentPin => 'أدخل رمز PIN المحلي للمتابعة.';

  @override
  String get incorrectParentPin => 'رمز PIN غير صحيح.';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get newParentPin => 'رمز PIN جديد';

  @override
  String get confirmParentPin => 'تأكيد رمز PIN';

  @override
  String get parentPinRequirements => 'استخدم من 4 إلى 8 أرقام.';

  @override
  String get parentPinMismatch => 'رمزا PIN غير متطابقين.';

  @override
  String get saveParentPin => 'حفظ الرمز';

  @override
  String get parentPinSaved => 'تم حفظ رمز PIN للوالدين';

  @override
  String get parentPinRemoved => 'تمت إزالة رمز PIN للوالدين';

  @override
  String get removeParentPinTitle => 'هل تريد إزالة رمز PIN؟';

  @override
  String get removeParentPinBody =>
      'ستبقى أدوات الوالدين مفتوحة على هذا الجهاز حتى تعيين رمز جديد.';

  @override
  String parentPinLockedSeconds(int seconds) {
    return 'محاولات كثيرة. أعد المحاولة بعد $seconds ثانية.';
  }

  @override
  String parentPinLockedMinutes(int minutes) {
    return 'محاولات كثيرة. أعد المحاولة بعد $minutes دقيقة.';
  }

  @override
  String get changeParentPinTitle => 'تغيير رمز الوالدين';

  @override
  String get currentParentPin => 'الرمز الحالي';

  @override
  String get parentPinChanged => 'تم تغيير رمز الوالدين';

  @override
  String get forgotParentPinBody =>
      'لا توجد طريقة لاستعادة الرمز. إذا نُسي الرمز فالخيار الوحيد هو حذف كل بيانات التطبيق، ثم تعيد نسخة احتياطية مشفّرة محتوى العائلة لأن النسخة الاحتياطية لا تحتوي الرمز أبدًا.';

  @override
  String get encryptedBackupTitle => 'نسخة احتياطية مشفرة';

  @override
  String get encryptedBackupBody =>
      'احفظ ملفاً محمياً بكلمة مرور واستعده على جهاز آخر. لا تُحفظ كلمة مرور النسخة، فاحتفظ بها بأمان.';

  @override
  String get exportEncryptedBackup => 'تصدير نسخة';

  @override
  String get restoreEncryptedBackup => 'استعادة نسخة';

  @override
  String get createBackupPasswordTitle => 'إنشاء كلمة مرور للنسخة';

  @override
  String get enterBackupPasswordTitle => 'أدخل كلمة مرور النسخة';

  @override
  String get backupPassword => 'كلمة مرور النسخة';

  @override
  String get confirmBackupPassword => 'تأكيد كلمة مرور النسخة';

  @override
  String get backupPasswordRequirements =>
      'استخدم 8 محارف على الأقل. لا يمكن استعادة كلمة المرور هذه.';

  @override
  String get backupPasswordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get backupReadyTitle => 'النسخة المشفرة جاهزة';

  @override
  String get backupReadyBody => 'اختر تنزيل النسخة لحفظ الملف المشفر.';

  @override
  String get downloadBackup => 'تنزيل النسخة';

  @override
  String get saveBackupDialogTitle => 'حفظ نسخة Iam - hero المشفرة';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية المشفرة';

  @override
  String restoreFileName(String name) {
    return 'الملف المحدد: $name';
  }

  @override
  String get confirmRestoreTitle => 'استبدال بيانات العائلة المحلية؟';

  @override
  String confirmRestoreBody(int profiles, int stories) {
    return 'تحتوي النسخة على $profiles ملفات و$stories قصص. ستستبدل الاستعادة الملفات والقصص والبطل النشط ولغة التطبيق على هذا الجهاز.';
  }

  @override
  String get restoreNow => 'استعادة الآن';

  @override
  String get backupRestored => 'تمت استعادة النسخة المشفرة';

  @override
  String get backupWrongPassword => 'كلمة المرور خاطئة أو تم تعديل النسخة.';

  @override
  String get backupInvalid => 'هذا الملف ليس نسخة Iam - hero مدعومة.';

  @override
  String get backupTooLarge => 'النسخة كبيرة جداً ولا يمكن فتحها بأمان.';

  @override
  String get backupFileReadFailed => 'تعذرت قراءة النسخة المحددة.';

  @override
  String get backupFailed => 'تعذر إكمال إجراء النسخة الاحتياطية.';

  @override
  String get backupNewerVersion =>
      'أُنشئت هذه النسخة الاحتياطية بإصدار أحدث من التطبيق.';

  @override
  String get backupChoiceTitle => 'ماذا تريد أن تحفظ في النسخة الاحتياطية؟';

  @override
  String backupWithPicturesOption(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: 'صورة واحدة',
    );
    return 'مع الصور ($_temp0): حوالي $size';
  }

  @override
  String backupWithoutPicturesOption(String size) {
    return 'بدون صور: حوالي $size';
  }

  @override
  String backupPicturesTooBig(String size) {
    return 'مع الصور سيبلغ الحجم حوالي $size، وهذا أكبر من أن يُحفظ في ملف واحد. احفظها بدون صور، أو شارك الكتب واحداً واحداً.';
  }

  @override
  String get backupWithPicturesButton => 'مع الصور';

  @override
  String get backupWithoutPicturesButton => 'بدون صور';

  @override
  String confirmRestorePictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تحتوي النسخة أيضاً على $count صور.',
      one: 'تحتوي النسخة أيضاً على صورة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get fileStorageFull =>
      'لا توجد مساحة كافية على هذا الجهاز للصور. لم يتغير شيء.';

  @override
  String get storyPreferencesTitle => 'تفضيلات القصة والأمان';

  @override
  String storyPreferencesBody(String name) {
    return 'اختر ما يلهم قصص $name وما يجب على الذكاء الاصطناعي تجنبه.';
  }

  @override
  String get editStoryPreferences => 'تعديل تفضيلات القصة';

  @override
  String get defaultStoryLanguage => 'لغة القصة الافتراضية';

  @override
  String defaultStoryLanguageValue(String language) {
    return 'اللغة الافتراضية: $language';
  }

  @override
  String get favoriteThings => 'الأشياء المفضلة';

  @override
  String get favoriteThingsHint => 'مثال: القطارات والقطط والنجوم';

  @override
  String favoriteThingsValue(String value) {
    return 'الأشياء المفضلة: $value';
  }

  @override
  String get recurringWorld => 'العالم المتكرر';

  @override
  String get recurringWorldHint => 'مثال: مملكة السحابة الذهبية';

  @override
  String recurringWorldValue(String value) {
    return 'العالم المتكرر: $value';
  }

  @override
  String get safetyControls => 'مواضيع يجب تجنبها';

  @override
  String get safetyControlsHint =>
      'ستُمرر هذه الاستثناءات إلى طلبات القصص مستقبلاً.';

  @override
  String safetyRulesValue(int count) {
    return 'استثناءات الأمان: $count';
  }

  @override
  String get avoidFrighteningContent => 'محتوى مخيف';

  @override
  String get avoidViolence => 'العنف أو الإصابة';

  @override
  String get avoidBullying => 'التنمر أو الاستبعاد';

  @override
  String get avoidGriefAndLoss => 'الحزن أو الفقد';

  @override
  String get savePreferences => 'حفظ التفضيلات';

  @override
  String storyPreferencesSaved(String name) {
    return 'تم حفظ تفضيلات قصص $name';
  }

  @override
  String savedPreferencesInUse(String name, int count) {
    return 'تُستخدم تفضيلات $name المحفوظة و$count من استثناءات الأمان.';
  }

  @override
  String get reviewStoriesTitle => 'مراجعة الوالدين للقصص';

  @override
  String get reviewStoriesBody =>
      'تبقى المسودات المولدة خارج مكتبة الطفل حتى تقرأها وتوافق عليها.';

  @override
  String get reviewStoryTitle => 'مراجعة هذه القصة';

  @override
  String get reviewStoryBody =>
      'راجع الطلب وكل صفحة قبل إظهار القصة في المكتبة.';

  @override
  String reviewDraftCount(int count) {
    return 'مراجعة المسودات ($count)';
  }

  @override
  String get approveStory => 'الموافقة على القصة';

  @override
  String get storyApproved => 'تمت الموافقة على القصة وإضافتها إلى المكتبة';

  @override
  String get deleteDraft => 'حذف المسودة';

  @override
  String get deleteDraftTitle => 'حذف هذه المسودة؟';

  @override
  String get deleteDraftBody => 'ستُحذف هذه المسودة المولدة نهائياً من الجهاز.';

  @override
  String reviewHero(String value) {
    return 'البطل: $value';
  }

  @override
  String reviewTheme(String value) {
    return 'الموضوع: $value';
  }

  @override
  String reviewMoral(String value) {
    return 'القيمة: $value';
  }

  @override
  String reviewPageNumber(int number) {
    return 'الصفحة $number';
  }

  @override
  String get reviewEdit => 'تعديل الكلمات';

  @override
  String get reviewTitleLabel => 'العنوان';

  @override
  String get reviewLessonLabel => 'الدرس للطفل';

  @override
  String get reviewLessonHelper =>
      'يظهر للطفل بعد الصفحة الأخيرة. اتركه فارغًا حتى لا يظهر شيء.';

  @override
  String get reviewQuestionLabel => 'سؤال نتحدث عنه';

  @override
  String get readerLessonTitle => 'ماذا تعلّمنا';

  @override
  String get readerLessonQuestion => 'هيا نتحدث';

  @override
  String get reviewSaveChanges => 'حفظ التغييرات';

  @override
  String get reviewDiscardChanges => 'تجاهل التغييرات';

  @override
  String get reviewFieldRequired => 'لا يمكن ترك هذا فارغًا.';

  @override
  String get reviewChangesSaved => 'تم حفظ التغييرات';

  @override
  String get reviewPreview => 'معاينة';

  @override
  String get reviewPreviewBanner => 'معاينة فقط. لا تُحسب كقراءة.';

  @override
  String get reviewVersions => 'النسخ السابقة';

  @override
  String get reviewNoVersions => 'لا توجد نسخ سابقة بعد.';

  @override
  String get reviewRestore => 'استعادة';

  @override
  String get reviewVersionRestored => 'تمت استعادة النسخة السابقة';

  @override
  String get reviewPictureMayNotFit => 'قد لا تطابق الصورة هذه الكلمات.';

  @override
  String reviewPicturesMayNotFit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة قد تحتاج إلى صور جديدة.',
      many: '$count صفحة قد تحتاج إلى صور جديدة.',
      few: '$count صفحات قد تحتاج إلى صور جديدة.',
      two: 'صفحتان قد تحتاجان إلى صورة جديدة.',
      one: 'صفحة واحدة قد تحتاج إلى صورة جديدة.',
      zero: 'لا توجد صفحات تحتاج إلى صورة جديدة.',
    );
    return '$_temp0';
  }

  @override
  String get rewriteButton => 'إعادة كتابة صفحة';

  @override
  String get rewriteTitle => 'إعادة كتابة صفحة';

  @override
  String get rewriteChoosePage => 'أي صفحة تريد إعادة كتابتها؟';

  @override
  String rewriteEndingPage(int number) {
    return 'الصفحة $number، النهاية';
  }

  @override
  String get rewriteShorter => 'أقصر';

  @override
  String get rewriteSimpler => 'أبسط';

  @override
  String get rewriteFunnier => 'أطرف';

  @override
  String get rewriteOwn => 'كلماتي أنا';

  @override
  String get rewriteOwnLabel => 'ما الذي يجب أن يتغير؟';

  @override
  String get rewriteGo => 'أعد كتابة هذه الصفحة';

  @override
  String get rewriteOtherPage => 'اختر صفحة أخرى';

  @override
  String get rewriteWorking => 'تتم كتابة الصفحة. قد يستغرق ذلك دقيقة.';

  @override
  String get rewriteCurrent => 'الآن';

  @override
  String get rewriteNew => 'الجديد';

  @override
  String get rewriteKeepNew => 'احتفظ بالكلمات الجديدة';

  @override
  String get rewriteKeepCurrent => 'احتفظ بالكلمات الحالية';

  @override
  String get rewriteSaved =>
      'تم تغيير الصفحة. النسخة السابقة موجودة في النسخ السابقة.';

  @override
  String get rewriteQuota =>
      'انتهى حد الكتابة المجاني حاليًا. لم يتغير شيء. حاول لاحقًا.';

  @override
  String get rewriteFailed => 'تعذرت إعادة كتابة الصفحة. لم يتغير شيء.';

  @override
  String get rewriteStopped => 'تم الإيقاف. لم يتغير شيء.';

  @override
  String get translateStoryAction => 'لغتان';

  @override
  String get translateIntro =>
      'أضف القصة بلغة ثانية واطبع اللغتين في الصفحة نفسها. تقرأ كل صفحة قبل أن تصبح جاهزة للطباعة.';

  @override
  String get translateLanguageLabel => 'اللغة الثانية';

  @override
  String translateTitleLabel(String language) {
    return 'العنوان ($language)';
  }

  @override
  String translatePageLabel(int number, String language) {
    return 'الصفحة $number ($language)';
  }

  @override
  String translateOriginal(String language) {
    return 'الأصل ($language)';
  }

  @override
  String get translateAsk => 'ترجمها لي';

  @override
  String get translateReplaceQuestion =>
      'هل تستبدل الكلمات في الخانات بترجمة جديدة؟';

  @override
  String get translateReplace => 'استبدال';

  @override
  String get translateWorking => 'جارٍ ترجمة الكتاب. قد يستغرق ذلك دقيقة.';

  @override
  String get translateDraftNote =>
      'هذه مسودة. اقرأ كل صفحة وصحّح أي كلمة قبل أن تضع علامة المراجعة.';

  @override
  String translateMissingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة فارغة. املأها قبل الطباعة.',
      many: '$count صفحة فارغة. املأها قبل الطباعة.',
      few: '$count صفحات فارغة. املأها قبل الطباعة.',
      two: 'صفحتان فارغتان. املأهما قبل الطباعة.',
      one: 'صفحة واحدة فارغة. املأها قبل الطباعة.',
    );
    return '$_temp0';
  }

  @override
  String get translateTitleMissing => 'العنوان فارغ. املأه قبل الطباعة.';

  @override
  String get translateSave => 'احفظ الكلمات';

  @override
  String get translateSaved =>
      'تم الحفظ. لا تزال بحاجة إلى مراجعة قبل أن تُطبع.';

  @override
  String get translateUnsaved => 'هناك تغييرات غير محفوظة. احفظ الكلمات أولاً.';

  @override
  String get translateReview => 'قرأت كل صفحة. ضع علامة المراجعة.';

  @override
  String get translateReviewedSaved => 'تمت المراجعة. يمكن طباعتها الآن.';

  @override
  String get translateReviewedState => 'تمت المراجعة. يمكن طباعتها.';

  @override
  String get translateNeedsReview => 'لم تتم المراجعة. لا يمكن طباعتها بعد.';

  @override
  String get translateOriginalChanged =>
      'تغيّرت القصة بعد المراجعة. اقرأها مرة أخرى وراجعها من جديد.';

  @override
  String get translateRemove => 'احذف هذه الترجمة';

  @override
  String get translateRemoveQuestion =>
      'هل تريد إزالة هذه الترجمة؟ ستُحذف كلماتها.';

  @override
  String get translateQuota =>
      'استُنفدت حصة الكتابة المجانية الآن. لم يتغير شيء. حاول لاحقاً.';

  @override
  String get translateFailed => 'تعذّرت ترجمة الكتاب. لم يتغير شيء.';

  @override
  String get translateStopped => 'تم الإيقاف. لم يتغير شيء.';

  @override
  String get pdfOptionsTwoLanguagesHeading => 'لغتان';

  @override
  String get pdfOptionsTwoLanguagesNote =>
      'يُطبع الكتاب بلغتين على ورق A4، والنصّان تحت الصورة.';

  @override
  String pdfOptionsOneLanguage(String language) {
    return '$language فقط';
  }

  @override
  String pdfOptionsTwoLanguages(String first, String second) {
    return '$first و$second';
  }

  @override
  String reviewVersionSaved(String when) {
    return 'حُفظت $when';
  }

  @override
  String get noDrafts => 'لا توجد قصص بانتظار المراجعة.';

  @override
  String get moreStoryActions => 'إجراءات أخرى للقصة';

  @override
  String storyPageCount(int count) {
    return '$count صفحات';
  }

  @override
  String get addFavorite => 'إضافة إلى المفضلة';

  @override
  String get removeFavorite => 'إزالة من المفضلة';

  @override
  String get manageCollections => 'إدارة المجموعات';

  @override
  String seriesBookLabel(int number) {
    return 'الكتاب $number';
  }

  @override
  String get continueStory => 'أكمل هذه القصة';

  @override
  String get moreOfThisStory => 'المزيد من هذه القصة';

  @override
  String moreOfThisStoryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كتاب في هذه القصة',
      many: '$count كتابًا في هذه القصة',
      few: '$count كتب في هذه القصة',
      two: 'كتابان في هذه القصة',
      one: 'كتاب واحد في هذه القصة',
    );
    return '$_temp0';
  }

  @override
  String seriesContinuityTitle(int number, String title) {
    return 'الكتاب $number بعد «$title»';
  }

  @override
  String get seriesContinuityIntro =>
      'تُرسل هذه الأجزاء من الكتاب السابق إلى كاتب القصة. أوقف أو عدّل ما لا تريده.';

  @override
  String get seriesPeopleHeading => 'من يعود';

  @override
  String get seriesPlacesHeading => 'أين تجري الأحداث';

  @override
  String get seriesEventsHeading => 'ما حدث من قبل';

  @override
  String get seriesEventField => 'شيء حدث';

  @override
  String collectionsHint(int max) {
    return 'أدخل حتى $max أسماء مجموعات، وافصل بينها بفواصل أو أسطر جديدة.';
  }

  @override
  String get collectionNames => 'أسماء المجموعات';

  @override
  String get collectionNamesHint => 'وقت النوم، مغامرات الفضاء';

  @override
  String get saveCollections => 'حفظ المجموعات';

  @override
  String tooManyCollections(int max) {
    return 'استخدم $max مجموعات كحد أقصى.';
  }

  @override
  String collectionNameTooLong(int max) {
    return 'يجب ألا يتجاوز اسم المجموعة $max محرفاً.';
  }

  @override
  String get showLess => 'عرض أقل';

  @override
  String allStoriesCount(int count) {
    return 'الكل $count';
  }

  @override
  String get favoriteStories => 'المفضلة';

  @override
  String get notReadStories => 'لم تُقرأ بعد';

  @override
  String get finishedStories => 'انتهيت منها';

  @override
  String get noStoriesInFilter => 'لا توجد قصص تطابق هذا المرشح بعد.';

  @override
  String get noStoriesMatchSearch => 'لا يوجد عنوان في هذا الرف يطابق البحث.';

  @override
  String get generationCenterTitle => 'مركز التوليد المحلي';

  @override
  String get generationCenterBody =>
      'اعرف ما يعمل دون اتصال الآن وأعد بأمان محاولة الطلبات المحفوظة قبل التوليد.';

  @override
  String get openGenerationCenter => 'فتح مركز التوليد';

  @override
  String get generationQueueTitle => 'قائمة انتظار التوليد المحفوظة';

  @override
  String get generationQueueEmpty => 'لا توجد طلبات قصص منتظرة أو فاشلة.';

  @override
  String get demoGeneratorStatus => 'مولّد العرض دون اتصال';

  @override
  String get readyOffline => 'جاهز دون اتصال';

  @override
  String get ollamaStatus => 'نموذج القصص Ollama';

  @override
  String get comfyUiStatus => 'رسومات ComfyUI';

  @override
  String get notConnectedYet => 'غير متصل بعد';

  @override
  String get pcRequirementStatus =>
      'يعمل العرض التجريبي والكمبيوتر مطفأ. تحتاج قصص الذكاء الاصطناعي المحلي إلى تشغيل الكمبيوتر وجسره ونموذجه؛ وتبقى الكتب المحفوظة متاحة دائماً دون اتصال.';

  @override
  String get generationQueued => 'في الانتظار ومحفوظ';

  @override
  String get generationRunning => 'يتم التوليد الآن';

  @override
  String get generationFailed => 'فشلت المحاولة — يمكن إعادتها بأمان';

  @override
  String get retryGeneration => 'إعادة محاولة التوليد';

  @override
  String get cancelGenerationTitle => 'إزالة هذا الطلب؟';

  @override
  String get cancelGenerationBody =>
      'سيُزال الطلب المنتظر. لن تتأثر القصص المحفوظة.';

  @override
  String get removeFromQueue => 'إزالة من القائمة';

  @override
  String get exportPdf => 'حفظ PDF';

  @override
  String get exportPdfDialogTitle => 'حفظ القصة بصيغة PDF';

  @override
  String get exportingPdf => 'جارٍ إنشاء ملف PDF…';

  @override
  String get pdfSaved => 'تم حفظ ملف PDF';

  @override
  String get pdfSaveCancelled => 'تم إلغاء حفظ ملف PDF';

  @override
  String get pdfExportFailed => 'تعذر حفظ ملف PDF';

  @override
  String get exportPdfOptionsTitle => 'خيارات ملف PDF';

  @override
  String includePhotoOnCover(String name) {
    return 'أضف صورة $name على الغلاف';
  }

  @override
  String get exportPdfPhotoNotice =>
      'ملف PDF المحفوظ غير مشفّر ويخرج من التطبيق.';

  @override
  String get pdfPreviewTitle => 'تحقّق من الكتاب';

  @override
  String pdfPreviewMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة بلا صورة',
      many: '$count صفحة بلا صورة',
      few: '$count صفحات بلا صورة',
      two: 'صفحتان بلا صورة',
      one: 'صفحة واحدة بلا صورة',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingPages(String pages) {
    return 'الصفحات: $pages';
  }

  @override
  String get pdfPreviewTextOnlyNote =>
      'يمكنك حفظ الكتاب على أي حال، وستكون هذه الصفحات بلا صورة.';

  @override
  String get pdfPreviewSaveTextOnly => 'احفظ على أي حال';

  @override
  String get pdfPreviewUnavailable =>
      'تعذّر عرض المعاينة، لكن ملف PDF جاهز للحفظ.';

  @override
  String pdfForHero(String name) {
    return 'إلى $name';
  }

  @override
  String pdfBelongsTo(String name) {
    return 'هذا الكتاب يخص $name';
  }

  @override
  String pdfMadeOn(String date) {
    return 'صُنع في $date';
  }

  @override
  String pdfPageBadge(int number, int total) {
    return 'صفحة $number من $total';
  }

  @override
  String get pdfMoralHeading => 'قلب هذه القصة';

  @override
  String get pdfTheEnd => 'النهاية';

  @override
  String get pdfColoringBook => 'كتاب تلوين';

  @override
  String get pdfColoringDrawHere => 'ارسم صورتك هنا!';

  @override
  String get coloringBookTooltip => 'اصنع كتاب تلوين';

  @override
  String get coloringBookDialogTitle => 'كتاب تلوين';

  @override
  String get coloringBookExplain =>
      'تتحول كل صورة إلى خطوط سوداء على ورق أبيض، جاهزة للألوان.';

  @override
  String get coloringBookCaptions => 'اطبع كلمات القصة تحت كل صورة';

  @override
  String get coloringBookMake => 'اصنعه';

  @override
  String coloringBookWorking(int done, int total) {
    return 'جارٍ رسم الصفحة $done من $total…';
  }

  @override
  String get coloringBookFailed => 'تعذّر صنع كتاب التلوين';

  @override
  String get pdfVolumeContents => 'المحتويات';

  @override
  String pdfVolumeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قصة',
      many: '$count قصة',
      few: '$count قصص',
      two: 'قصتان',
      one: 'قصة واحدة',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingInBook(String title, String pages) {
    return '$title: الصفحات $pages';
  }

  @override
  String get familyBookAction => 'اصنع كتاب العائلة';

  @override
  String get familyBookDialogTitle => 'كتاب العائلة';

  @override
  String get familyBookExplain =>
      'اجمع الكتب المعتمدة لأي طفل في ملف PDF واحد للطباعة أو الحفظ.';

  @override
  String get familyBookChosenHeading => 'في الكتاب، بالترتيب';

  @override
  String get familyBookAvailableHeading => 'كتب معتمدة يمكن إضافتها';

  @override
  String get familyBookNoBooks =>
      'لا توجد كتب معتمدة بعد. لا تُضاف المسودات أبدًا.';

  @override
  String familyBookChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اختير $count كتابًا',
      many: 'اختير $count كتابًا',
      few: 'اختيرت $count كتب',
      two: 'اختير كتابان',
      one: 'اختير كتاب واحد',
      zero: 'اختر كتابًا واحدًا على الأقل',
    );
    return '$_temp0';
  }

  @override
  String get familyBookTitleLabel => 'عنوان كتاب العائلة';

  @override
  String get familyBookDefaultTitle => 'كتاب عائلتنا';

  @override
  String get familyBookDedicationLabel => 'إهداء (اختياري)';

  @override
  String get familyBookPhotos => 'اطبع صورة كل طفل على أول صفحة من قصته';

  @override
  String familyBookLimit(int max) {
    return 'يتسع كتاب العائلة لما يصل إلى $max كتبًا، حتى يبقى الملف صغيرًا بما يكفي لهذا الجهاز.';
  }

  @override
  String familyBookTooLong(int max) {
    return 'الكتب معًا طويلة جدًا. يتسع كتاب العائلة لما يصل إلى $max صفحة قصة.';
  }

  @override
  String get familyBookMoveUp => 'انقل للأعلى';

  @override
  String get familyBookMoveDown => 'انقل للأسفل';

  @override
  String get familyBookRemove => 'أخرجه من الكتاب';

  @override
  String get familyBookAdd => 'أضفه إلى الكتاب';

  @override
  String get familyBookMake => 'اصنع الكتاب';

  @override
  String familyBookWorking(int current, int total) {
    return 'إضافة الكتاب $current من $total…';
  }

  @override
  String get familyBookFailed => 'تعذّر صنع كتاب العائلة';

  @override
  String get familyBookTooBig =>
      'سيكون الكتاب النهائي طويلًا جدًا. اختر كتبًا أقل.';

  @override
  String get pdfQuestionsHeading => 'لنتحدث عن القصة';

  @override
  String get pdfQuestionFavourite => 'ما هو الجزء المفضل لديك في القصة؟';

  @override
  String get pdfQuestionKind =>
      'من كان لطيفاً أو شجاعاً في هذه القصة، وماذا فعل؟';

  @override
  String pdfQuestionFeeling(String name) {
    return 'كيف تظن أن $name شعر في النهاية؟';
  }

  @override
  String get pdfQuestionYou => 'ماذا كنت ستفعل لو كنت في القصة؟';

  @override
  String get pdfActivityHeading => 'صفحتي من القصة';

  @override
  String get pdfActivityDraw => 'ارسم الجزء المفضل لديك';

  @override
  String get pdfActivityWord => 'كلمتي المفضلة من القصة';

  @override
  String get pdfActivityRemember => 'شيء واحد سأتذكره';

  @override
  String get pdfCertificateHeading => 'شهادة قراءة';

  @override
  String pdfCertificateBody(String title) {
    return 'قرأ \"$title\" من الصفحة الأولى إلى الأخيرة. أحسنت!';
  }

  @override
  String get pdfCertificateDate => 'التاريخ';

  @override
  String get pdfCertificateSigned => 'التوقيع';

  @override
  String get pdfOptionsCoverHeading => 'الغلاف';

  @override
  String pdfOptionsShowHeroOnCover(String name) {
    return 'اكتب \"إلى $name\" على الغلاف';
  }

  @override
  String get pdfOptionsDedicationLabel => 'رسالة لصفحة الإهداء';

  @override
  String get pdfOptionsDedicationHint => 'مثلاً: مع حبي، جدّتك';

  @override
  String get pdfOptionsShowDate => 'أظهر التاريخ';

  @override
  String get pdfOptionsPagesHeading => 'صفحات إضافية';

  @override
  String get pdfOptionsQuestions => 'أسئلة للحديث عنها';

  @override
  String get pdfOptionsActivity => 'صفحة نشاط';

  @override
  String get pdfOptionsCertificate => 'شهادة قراءة';

  @override
  String get pdfOptionsOnlyThisBook =>
      'هذه الخيارات لملف PDF هذا فقط. القصة لا تتغير.';

  @override
  String get pdfOptionsLayoutHeading => 'تخطيط الصفحات';

  @override
  String get pdfLayoutClassic => 'كلاسيكي';

  @override
  String get pdfLayoutFullArt => 'صورة كاملة';

  @override
  String get pdfLayoutSpread => 'صفحتان أفقيتان';

  @override
  String get pdfLayoutBedtime => 'وقت النوم';

  @override
  String get pdfLayoutLowInk => 'حبر قليل';

  @override
  String get pdfOptionsMoreHeading => 'خيارات طباعة إضافية';

  @override
  String get pdfOptionsPaperHeading => 'الورق';

  @override
  String get pdfPaperA4 => 'A4';

  @override
  String get pdfPaperA5 => 'A5';

  @override
  String get pdfPaperSquare => 'مربع';

  @override
  String get pdfOptionsTextSizeHeading => 'حجم النص';

  @override
  String get pdfTextSizeSmall => 'صغير';

  @override
  String get pdfTextSizeMedium => 'متوسط';

  @override
  String get pdfTextSizeLarge => 'كبير';

  @override
  String get pdfOptionsBooklet => 'كتيّب مطوي';

  @override
  String get pdfOptionsBookletHint =>
      'لطباعة كتيّب: اطبع على الوجهين، واقلب من الحافة القصيرة، ثم اطوِ الورقة من المنتصف. تتشارك صفحتان الورقة الواحدة، لذا تحتاج صفحات A5 إلى ورق A4.';

  @override
  String get pdfOptionsBookletNotWithSpread =>
      'غير متاح مع تخطيط الصفحتين الأفقيتين.';

  @override
  String get pdfOptionsFileHeading => 'الملف';

  @override
  String get pdfFileBest => 'الأفضل للطباعة';

  @override
  String get pdfFileSmaller => 'ملف أصغر';

  @override
  String get narrationSettings => 'إعدادات القراءة الصوتية';

  @override
  String get narrationSpeed => 'سرعة القراءة';

  @override
  String get slowSpeed => 'بطيئة';

  @override
  String get normalSpeed => 'عادية';

  @override
  String get fastSpeed => 'سريعة';

  @override
  String get narrationScope => 'القراءة بصوت عالٍ';

  @override
  String get currentPage => 'الصفحة الحالية';

  @override
  String get remainingStory => 'من هذه الصفحة حتى النهاية';

  @override
  String get applyNarrationSettings => 'تطبيق';

  @override
  String get sleepTimer => 'مؤقّت النوم';

  @override
  String get sleepTimerOff => 'متوقّف';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String sleepTimerRemaining(int minutes) {
    return 'سيتوقّف السرد بعد $minutes دقيقة تقريبًا.';
  }

  @override
  String get readTogetherTitle => 'القراءة معًا';

  @override
  String get takeTurnsLabel => 'بالتناوب';

  @override
  String get takeTurnsHint => 'الصوت يقرأ صفحة ثم تقرأ أنت الصفحة التالية.';

  @override
  String get autoTurnLabel => 'قلب الصفحات تلقائيًا';

  @override
  String get autoTurnHint =>
      'بعد قراءة الصفحة بصوت عالٍ ينتقل الكتاب إلى الصفحة التالية.';

  @override
  String get ambienceTitle => 'صوت خلفي هادئ';

  @override
  String get ambienceOff => 'متوقّف';

  @override
  String get ambienceRain => 'مطر';

  @override
  String get ambienceWaves => 'أمواج';

  @override
  String get ambienceSoft => 'موسيقى هادئة';

  @override
  String get yourTurnTitle => 'دورك';

  @override
  String get yourTurnGoOn => 'تابع';

  @override
  String get yourTurnAnnouncement =>
      'دورك لقراءة هذه الصفحة. اضغط تابع عندما تنتهي.';

  @override
  String get kingdomStyleTitle => 'مظهري';

  @override
  String kingdomStyleBody(String name) {
    return 'اختر المظهر والرمز المفضل لـ $name. المظهر يغيّر التطبيق كله، وإكمال القصص يفتح مظاهر جديدة.';
  }

  @override
  String kingdomStyleSaved(String name) {
    return 'تم حفظ طراز المملكة لـ $name';
  }

  @override
  String get kingdomCastle => 'القلعة';

  @override
  String get castleClassicTowers => 'أبراج كلاسيكية';

  @override
  String get castleRoundDomes => 'قباب مستديرة';

  @override
  String get castleCrystalSpires => 'أبراج بلّورية';

  @override
  String get castleForestTreehouse => 'بيت الشجرة في الغابة';

  @override
  String get kingdomAvatarFrame => 'إطار الصورة';

  @override
  String get avatarFrameNone => 'دائرة بسيطة';

  @override
  String get avatarFrameStars => 'نجوم';

  @override
  String get avatarFrameHearts => 'قلوب';

  @override
  String get avatarFrameLaurel => 'إكليل غار';

  @override
  String get kingdomBackdrop => 'المظهر';

  @override
  String get backdropNightSky => 'سماء الليل';

  @override
  String get backdropMeadow => 'مرج أخضر';

  @override
  String get backdropOcean => 'المحيط';

  @override
  String get backdropSunset => 'غروب الشمس';

  @override
  String get backdropCandy => 'الحلوى';

  @override
  String get backdropDesert => 'الصحراء';

  @override
  String get backdropSnow => 'الثلج';

  @override
  String get backdropJungle => 'غابة الديناصورات';

  @override
  String get backdropVolcano => 'البركان';

  @override
  String get backdropSpace => 'الفضاء';

  @override
  String get backdropCastle => 'القلعة الملكية';

  @override
  String get backdropRainbow => 'قوس قزح';

  @override
  String themeStoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قصة أخرى',
      many: '$count قصة أخرى',
      few: '$count قصص أخرى',
      two: 'قصتين أخريين',
      one: 'قصة واحدة أخرى',
    );
    return '$_temp0';
  }

  @override
  String themeLocked(String stories, String theme) {
    return 'اقرأ $stories لتفوز بمظهر $theme';
  }

  @override
  String themeWon(String theme) {
    return 'مظهر جديد فزت به: $theme';
  }

  @override
  String get kingdomSymbol => 'الرمز المفضّل';

  @override
  String get symbolStar => 'نجمة';

  @override
  String get symbolRocket => 'صاروخ';

  @override
  String get symbolCrown => 'تاج';

  @override
  String get symbolButterfly => 'فراشة';

  @override
  String get symbolDragon => 'تنّين';

  @override
  String get symbolFlower => 'زهرة';

  @override
  String get symbolFootball => 'كرة قدم';

  @override
  String get symbolMusic => 'موسيقى';

  @override
  String get symbolBook => 'كتاب';

  @override
  String get symbolPaw => 'مخلب';

  @override
  String get symbolRainbow => 'قوس قزح';

  @override
  String get symbolSparkles => 'بريق';

  @override
  String get readingComfortTitle => 'راحة القراءة';

  @override
  String readingComfortBody(String name) {
    return 'اختر كيف تظهر صفحات القصة أثناء قراءة $name.';
  }

  @override
  String get readerTextSize => 'حجم النص';

  @override
  String get textSizeSmall => 'صغير';

  @override
  String get textSizeMedium => 'متوسط';

  @override
  String get textSizeLarge => 'كبير';

  @override
  String get textSizeExtraLarge => 'كبير جداً';

  @override
  String get easyReadingFont => 'خط سهل القراءة';

  @override
  String get easyReadingFontHint =>
      'يستخدم أشكال حروف مصممة لتمرين القراءة في القصص الإنجليزية والسويدية والصومالية. تحتفظ القصص العربية بحروفها المعتادة.';

  @override
  String readingComfortSaved(String name) {
    return 'تم حفظ راحة القراءة لـ $name';
  }

  @override
  String get bedtimeMode => 'وضع وقت النوم';

  @override
  String get turnOffBedtimeMode => 'إيقاف وضع وقت النوم';

  @override
  String get hideReaderControls => 'إخفاء الأزرار';

  @override
  String get showReaderControls => 'إظهار الأزرار';

  @override
  String get zoomPicture => 'تكبير الصورة';

  @override
  String get choosePage => 'اختيار صفحة';

  @override
  String bedtimeSleepTimerApplied(int minutes) {
    return 'ضبط وضع وقت النوم مؤقت نوم مدته $minutes دقيقة.';
  }

  @override
  String get readingBadgesTitle => 'أوسمة القراءة';

  @override
  String readingBadgesBody(String name) {
    return 'أوسمة يحصل عليها $name بإكمال القصص. بلا سلاسل ولا أهداف يومية.';
  }

  @override
  String storiesFinished(int count) {
    return 'القصص المكتملة: $count';
  }

  @override
  String get badgeFirstStory => 'أول قصة';

  @override
  String get badgeFiveStories => 'خمس قصص';

  @override
  String get badgeTenStories => 'عشر قصص';

  @override
  String get badgeTwentyFiveStories => 'خمس وعشرون قصة';

  @override
  String badgeEarned(String badge) {
    return 'وسام جديد: $badge';
  }

  @override
  String nextBadgeProgress(int count, String badge) {
    return 'بقي $count للوصول إلى $badge.';
  }

  @override
  String get allBadgesEarned => 'تم الحصول على كل الأوسمة. قراءة رائعة!';

  @override
  String get sceneryTitle => 'المناظر';

  @override
  String get sceneryNone => 'بلا منظر';

  @override
  String get sceneryHills => 'وادي الديناصور';

  @override
  String get sceneryClouds => 'قلعة الغيوم';

  @override
  String get sceneryLanterns => 'حديقة الفانوس';

  @override
  String get sceneryAurora => 'سماء الصاروخ';

  @override
  String sceneryNext(String scenery) {
    return 'التالي لتفوز به: $scenery';
  }

  @override
  String sceneryLocked(String scenery) {
    return '$scenery، لم تُكسب بعد';
  }

  @override
  String get storyFinishedTitle => 'انتهت القصة!';

  @override
  String sceneryWon(String scenery) {
    return 'منظر جديد فزت به: $scenery';
  }

  @override
  String storiesToNextTrophy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count قصة للجائزة التالية!',
      many: 'بقيت $count قصة للجائزة التالية!',
      few: 'بقيت $count قصص للجائزة التالية!',
      two: 'بقيت قصتان للجائزة التالية!',
      one: 'بقيت قصة واحدة للجائزة التالية!',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryFile => 'حفظ ملف القصة';

  @override
  String get storyFileNotice =>
      'ملف القصة مشفر بكلمة المرور هذه. صور الكتاب مضمَّنة، أما صورة الطفل وصورة البطل فلا تُضمَّن أبداً.';

  @override
  String get createStoryPasswordTitle => 'إنشاء كلمة مرور لملف القصة';

  @override
  String get enterStoryPasswordTitle => 'أدخل كلمة مرور ملف القصة';

  @override
  String get storyFilePassword => 'كلمة مرور ملف القصة';

  @override
  String get confirmStoryFilePassword => 'تأكيد كلمة مرور ملف القصة';

  @override
  String get storyFilePasswordMismatch => 'كلمتا مرور ملف القصة غير متطابقتين.';

  @override
  String get saveStoryFileDialogTitle => 'حفظ قصة Iam - hero المشفرة';

  @override
  String get storyFileSaved => 'تم حفظ ملف القصة المشفر';

  @override
  String get storyFileSaveCancelled => 'تم إلغاء حفظ ملف القصة';

  @override
  String get importStoryFile => 'استيراد ملف قصة';

  @override
  String get importStoryTitle => 'استيراد هذه القصة؟';

  @override
  String importStoryPages(int count) {
    return 'الصفحات: $count';
  }

  @override
  String importStoryHero(String name) {
    return 'البطل في الملف: $name';
  }

  @override
  String get importStoryChooseProfile => 'أضف القصة إلى';

  @override
  String get importStoryAction => 'استيراد القصة';

  @override
  String storyImported(String title) {
    return 'تم استيراد القصة: $title';
  }

  @override
  String get storyAlreadyOnDevice => 'هذه القصة موجودة على هذا الجهاز بالفعل.';

  @override
  String get importStoryNeedsProfile => 'أضف ملف بطل قبل استيراد قصة.';

  @override
  String get storyFileWrongPassword =>
      'كلمة المرور خاطئة أو تم تعديل ملف القصة.';

  @override
  String get storyFileInvalid => 'هذا الملف ليس ملف قصة Iam - hero مدعوماً.';

  @override
  String get storyFileTooLarge => 'ملف القصة كبير جداً ولا يمكن فتحه بأمان.';

  @override
  String get storyFileReadFailed => 'تعذرت قراءة ملف القصة المحدد.';

  @override
  String get storyFileFailed => 'تعذر إكمال إجراء ملف القصة.';

  @override
  String get storyFileNewerVersion =>
      'أُنشئ ملف القصة هذا بإصدار أحدث من التطبيق.';

  @override
  String get aiConnectionTitle => 'اتصال الذكاء الاصطناعي';

  @override
  String get aiConnectionBody =>
      'اختر ما إذا كانت القصص الجديدة تأتي من النموذج التجريبي دون اتصال أم من الذكاء الاصطناعي العامل على كمبيوتر العائلة.';

  @override
  String get aiConnectionParentNotice =>
      'هذه الإعدادات للوالدين فقط. لا يرى الأطفال عنوان الكمبيوتر ولا الاقتران أبداً.';

  @override
  String get storyGeneratorMode => 'مولّد القصص';

  @override
  String get demoGeneratorMode => 'تجريبي · نموذج دون اتصال';

  @override
  String get localAiGeneratorMode => 'ذكاء اصطناعي محلي على الكمبيوتر';

  @override
  String get storyGeneratorModeSaved => 'تم تحديث مولّد القصص';

  @override
  String get bridgeAddress => 'عنوان جسر الكمبيوتر';

  @override
  String get bridgeAddressHint => 'http://127.0.0.1:8765';

  @override
  String get bridgeAddressInvalid =>
      'أدخل عنواناً كاملاً، مثل http://192.168.1.20:8765.';

  @override
  String get saveBridgeAddress => 'حفظ العنوان';

  @override
  String get bridgeAddressSaved => 'تم حفظ عنوان جسر الكمبيوتر';

  @override
  String get testBridgeConnection => 'اختبار الاتصال';

  @override
  String bridgeReachable(String version) {
    return 'استجاب جسر الكمبيوتر. الإصدار $version.';
  }

  @override
  String get bridgeStatusReady => 'جاهز';

  @override
  String get bridgeStatusUnavailable => 'غير متاح';

  @override
  String get bridgeLibraryStatus => 'مكتبة القصص على الكمبيوتر';

  @override
  String get pairWithPc => 'الاقتران بالكمبيوتر';

  @override
  String get pairDeviceTitle => 'اقتران هذا الجهاز';

  @override
  String get pairDeviceBody =>
      'انظر إلى شاشة الكمبيوتر: تعرض رمزاً من ٦ أرقام لمدة دقيقتين. اكتب الرمز هنا مع اسم لهذا الجهاز.';

  @override
  String get pairingCode => 'الرمز المكوّن من ٦ أرقام على الكمبيوتر';

  @override
  String get pairingCodeInvalid => 'أدخل الأرقام الستة الظاهرة على الكمبيوتر.';

  @override
  String get pairedDeviceNameLabel => 'اسم هذا الجهاز';

  @override
  String get pairedDeviceNameHint => 'لوح العائلة';

  @override
  String pairedDeviceNameInvalid(int max) {
    return 'أدخل اسماً لا يتجاوز $max حرفاً.';
  }

  @override
  String get confirmPairing => 'اقتران الجهاز';

  @override
  String get devicePaired => 'تم اقتران الجهاز بالكمبيوتر';

  @override
  String devicePairedAs(String name) {
    return 'مقترن بالكمبيوتر باسم $name';
  }

  @override
  String get deviceNotPaired => 'هذا الجهاز غير مقترن بالكمبيوتر بعد.';

  @override
  String get forgetPairedDevice => 'نسيان هذا الجهاز';

  @override
  String get forgetPairedDeviceTitle => 'هل تريد نسيان هذا الاقتران؟';

  @override
  String get forgetPairedDeviceBody =>
      'سيتوقف هذا الجهاز عن استخدام الكمبيوتر حتى يُقترن من جديد. احذفه من الكمبيوتر أيضاً إن لم ترغب ببقائه في قائمته.';

  @override
  String get pairedDeviceForgotten => 'تمت إزالة الاقتران من هذا الجهاز';

  @override
  String get pairedDevicesTitle => 'الأجهزة المقترنة بالكمبيوتر';

  @override
  String get pairedDevicesBody =>
      'كل جهاز مذكور هنا يصل إلى الكمبيوتر. إن أزلت جهازاً فعليه الاقتران من جديد.';

  @override
  String get pairedDevicesEmpty => 'لا يعرض الكمبيوتر أي جهاز مقترن.';

  @override
  String pairedDeviceThisDevice(String name) {
    return '$name · هذا الجهاز';
  }

  @override
  String pairedDeviceSince(String date) {
    return 'اقترن في $date';
  }

  @override
  String pairedDeviceLastSeen(String date) {
    return 'آخر ظهور $date';
  }

  @override
  String get pairedDeviceNeverSeen => 'لم يُستخدم منذ الاقتران';

  @override
  String get removePairedDevice => 'إزالة';

  @override
  String removePairedDeviceTitle(String name) {
    return 'هل تزيل $name؟';
  }

  @override
  String get removePairedDeviceBody =>
      'سيفقد ذلك الجهاز الوصول إلى الكمبيوتر فوراً. يمكنه الاقتران من جديد برمز جديد.';

  @override
  String pairedDeviceRemoved(String name) {
    return 'لم يعد $name قادراً على الوصول إلى الكمبيوتر';
  }

  @override
  String get openAiConnectionSettings => 'فتح إعدادات اتصال الذكاء الاصطناعي';

  @override
  String get localAiModeNotice =>
      'يكتب القصص الذكاء الاصطناعي على كمبيوتر العائلة. يجب أن يكون الكمبيوتر وجسره ونموذجه قيد التشغيل.';

  @override
  String get localAiSubmitting => 'جارٍ إرسال الطلب إلى الكمبيوتر…';

  @override
  String get localAiQueued => 'في انتظار أن يبدأ الكمبيوتر.';

  @override
  String localAiQueuedPosition(int position) {
    return 'في انتظار الكمبيوتر · الترتيب $position في الطابور.';
  }

  @override
  String get localAiWriting => 'الكمبيوتر يكتب القصة…';

  @override
  String get localAiChecking => 'جارٍ فحص الصفحات المكتملة…';

  @override
  String get bridgeUnreachable =>
      'لم يستجب الكمبيوتر. تأكد من تشغيل الجسر ومن صحة العنوان.';

  @override
  String get bridgeBlockedByBrowser =>
      'لم يسمح المتصفح لهذه الصفحة بالاتصال بالكمبيوتر. على الكمبيوتر نفسه، أو على جهاز يعمل عليه Tailscale، افتح إعدادات الموقع في المتصفح لهذه الصفحة، واضبط \"الوصول إلى الشبكة المحلية\" على السماح، ثم أعد تحميل الصفحة. إن استمر الفشل، تأكد من تشغيل الجسر ومن صحة العنوان.';

  @override
  String get bridgeTimedOut => 'استغرق الكمبيوتر وقتاً طويلاً للرد.';

  @override
  String get bridgeNotPaired =>
      'اقرن هذا الجهاز بالكمبيوتر قبل إنشاء قصة عليه.';

  @override
  String get bridgeUnauthorized => 'رفض الكمبيوتر هذا الجهاز. أعد الاقتران.';

  @override
  String get bridgeRateLimited =>
      'طلبات اقتران كثيرة جداً. انتظر دقيقة ثم أعد المحاولة.';

  @override
  String get bridgePairingNotFound =>
      'لم يعد هذا الاقتران قيد الانتظار. ابدأ اقتراناً جديداً.';

  @override
  String get bridgePairingExpired =>
      'انتهت صلاحية الرمز. اطلب رمزاً جديداً من الكمبيوتر.';

  @override
  String get bridgeInvalidPairingCode =>
      'الرمز غير صحيح. خمس محاولات خاطئة تلغي الاقتران.';

  @override
  String get bridgeInvalidRequest => 'رفض الكمبيوتر طلب القصة هذا.';

  @override
  String get bridgeDeviceNotFound => 'لم يعد الكمبيوتر يعرف ذلك الجهاز.';

  @override
  String get bridgeCannotRemoveThisDevice =>
      'استخدم «نسيان هذا الجهاز» لإلغاء اقتران هذا الجهاز.';

  @override
  String get bridgeJobNotFound => 'لم يعد الكمبيوتر يعرف طلب القصة هذا.';

  @override
  String get bridgeGenerationFailed =>
      'تعذر على الكمبيوتر إكمال القصة. لم يُحفظ أي شيء.';

  @override
  String get bridgeGenerationCancelled =>
      'تم إلغاء إنشاء القصة. لم يُحفظ أي شيء.';

  @override
  String get bridgeInvalidResponse =>
      'رد الكمبيوتر بشيء لا يستطيع التطبيق قراءته.';

  @override
  String get bridgeProblem => 'أبلغ جسر الكمبيوتر عن مشكلة.';

  @override
  String get bridgeStoryNotFound => 'لم تبقَ هذه القصة على الكمبيوتر.';

  @override
  String get librarySyncTitle => 'مكتبة القصص دون اتصال';

  @override
  String get librarySyncBody =>
      'أنزِل قصص العائلة من الكمبيوتر إلى هذا الجهاز لتُقرأ حتى عندما يكون الكمبيوتر مغلقاً.';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get librarySyncRunning => 'جارٍ المزامنة مع الكمبيوتر…';

  @override
  String get librarySyncNever => 'لم يزامن هذا الجهاز مع الكمبيوتر بعد.';

  @override
  String librarySyncLastRun(String moment) {
    return 'آخر مزامنة: $moment';
  }

  @override
  String librarySyncResult(int added, int updated, int removed) {
    return '$added جديدة · $updated محدَّثة · $removed محذوفة';
  }

  @override
  String get librarySyncUpToDate => 'هذا الجهاز مطابق للكمبيوتر بالفعل.';

  @override
  String get librarySyncPendingProfilesTitle => 'في انتظار ملف بطل';

  @override
  String librarySyncPendingProfile(int count, String name) {
    return '$count قصص لـ $name تبقى على الكمبيوتر: لا يوجد ملف لهذا الطفل على هذا الجهاز.';
  }

  @override
  String get librarySyncPendingProfilesBody =>
      'ملف الطفل يخص الجهاز الذي أُنشئ عليه. استعِد نسخة ذلك الجهاز الاحتياطية هنا، أو أنشئ قصصاً لهذا الطفل من هذا الجهاز، وستُزامن قصصه أيضاً.';

  @override
  String get removedStoriesTitle => 'قصص أُزيلت من هذا الجهاز';

  @override
  String removedStoriesBody(int count) {
    return 'أُزيلت $count قصص من هذا الجهاز فقط. ما زالت على الكمبيوتر، ولن تنزلها المزامنة حتى تطلبها.';
  }

  @override
  String get redownloadRemovedStories => 'أنزلها من جديد';

  @override
  String get redownloadRemovedStoriesDone => 'ستعيد المزامنة القادمة تلك القصص';

  @override
  String get deleteBridgeStoryTitle => 'من أين تُحذف هذه القصة؟';

  @override
  String get deleteBridgeStoryBody =>
      'هذه القصة موجودة أيضاً في مكتبة كمبيوتر العائلة، لذلك هناك خياران مختلفان.';

  @override
  String get removeStoryFromDevice => 'إزالة من هذا الجهاز';

  @override
  String get removeStoryFromDeviceDetail =>
      'تحذف النسخة الموجودة هنا. تبقى القصة على الكمبيوتر، ولن ينزلها هذا الجهاز حتى تطلبها.';

  @override
  String get deleteStoryEverywhere => 'الحذف من كل مكان';

  @override
  String get deleteStoryEverywhereDetail =>
      'تحذف القصة من الكمبيوتر ومن كل أجهزة العائلة. لا يمكن التراجع، ويجب أن يكون الكمبيوتر متاحاً.';

  @override
  String get storyRemovedFromDevice => 'أُزيلت القصة من هذا الجهاز';

  @override
  String get storyDeletedEverywhere =>
      'حُذفت القصة من الكمبيوتر ومن كل الأجهزة';

  @override
  String get storyAlreadyDeletedEverywhere =>
      'كانت هذه القصة محذوفة للعائلة كلها من قبل';

  @override
  String get close => 'إغلاق';

  @override
  String get illustrateStory => 'رسم صور لهذه القصة';

  @override
  String get illustrateStoryTitle => 'هل تريد رسم صور لهذه القصة؟';

  @override
  String get illustrateStoryBody =>
      'يرسم كمبيوتر العائلة صورة لكل صفحة. يستغرق ذلك بضع دقائق للصفحة، لذلك اترك الكمبيوتر مشتغلاً حتى ينتهي. يمكنك التوقف في أي وقت، والصور الجاهزة تبقى محفوظة.';

  @override
  String get startIllustrating => 'ابدأ رسم الصور';

  @override
  String get stopIllustrating => 'إيقاف';

  @override
  String get illustrationsSendingPhoto =>
      'جارٍ إرسال صورة البطل إلى الكمبيوتر…';

  @override
  String get illustrationsSubmitting =>
      'جارٍ الطلب من الكمبيوتر أن يبدأ الرسم…';

  @override
  String get illustrationsDrawingAny => 'الكمبيوتر يرسم الصور…';

  @override
  String illustrationsDrawing(int done, int total) {
    return 'جارٍ رسم الصورة $done من $total…';
  }

  @override
  String get illustrationsDownloading =>
      'جارٍ إنزال الصور الجاهزة إلى هذا الجهاز…';

  @override
  String illustrationsReady(int count) {
    return '$count صور جاهزة.';
  }

  @override
  String illustrationsPartlyReady(int done, int total) {
    return '$done من $total صور جاهزة. لم يستطع الكمبيوتر رسم الباقي.';
  }

  @override
  String get illustrationsNoneDrawn => 'لم يستطع الكمبيوتر رسم أي صورة.';

  @override
  String get illustrationsAlreadyDone => 'كل صفحة لديها صورتها بالفعل.';

  @override
  String get illustrationsStopped =>
      'توقف الرسم. الصور التي اكتملت تبقى محفوظة.';

  @override
  String illustrationsNotFetched(int count) {
    return '$count صور لم يتمكن هذا الجهاز من إنزالها.';
  }

  @override
  String get referencePhotoSkipped =>
      'لم يتم استخدام صورة البطل، لذلك الوجوه في الصور ليست وجهه.';

  @override
  String librarySyncPictures(int count) {
    return '$count صور جديدة';
  }

  @override
  String get bridgeProfileNotFound => 'لا يعرف الكمبيوتر هذا الطفل بعد.';

  @override
  String get bridgePhotoTooLarge => 'هذه الصورة كبيرة جداً على الكمبيوتر.';

  @override
  String get bridgeUnsupportedImage =>
      'لا يقبل الكمبيوتر إلا صورة JPEG أو PNG.';

  @override
  String get bridgeIllustrationNotFound => 'لم تبقَ هذه الصورة على الكمبيوتر.';

  @override
  String get bridgeIllustrationNotReady => 'لم تُرسم هذه الصورة بعد.';

  @override
  String get heroSheetTitle => 'كيف يُرسم البطل';

  @override
  String get heroSheetIntro =>
      'يقرأ الكمبيوتر صورة هذا الطفل مرة واحدة ثم يرسم البطل نفسه في كل قصة. وأنت تحدّد ما يرتديه البطل وما يحمله دائماً.';

  @override
  String get heroSheetReadFromPhoto => 'مقروء من الصورة';

  @override
  String get heroSheetHair => 'الشعر';

  @override
  String get heroSheetSkinTone => 'لون البشرة';

  @override
  String get heroSheetEyeColor => 'العينان';

  @override
  String get heroSheetNotReadYet => 'لم يقرأ الكمبيوتر هذه الصورة بعد.';

  @override
  String get heroSheetOutfit => 'يرتدي دائماً';

  @override
  String get heroSheetProp => 'يحمل دائماً';

  @override
  String get heroSheetWardrobeHelper =>
      'عبارة قصيرة بالإنجليزية، لأن نموذج الرسم يقرأ الإنجليزية.';

  @override
  String get heroSheetReadAgain => 'اقرأ الصورة من جديد';

  @override
  String get heroSheetRereadDone => 'قرأ الكمبيوتر الصورة من جديد.';

  @override
  String get heroSheetRereadPending =>
      'الكمبيوتر مشغول، وسيقرأ الصورة من جديد بعد قليل.';

  @override
  String get heroSheetRereadFailed =>
      'لم يتمكن الكمبيوتر من قراءة الصورة من جديد.';

  @override
  String get heroSheetSaveFailed => 'لم يُحفظ ما يرتديه البطل على الكمبيوتر.';

  @override
  String get heroSheetUnavailable =>
      'لم يردّ الكمبيوتر، لذلك لا يظهر شكل البطل.';

  @override
  String get settingsSubtitle => 'كل ما يقرره أحد الوالدين لهذا الجهاز.';

  @override
  String get settingsFamilyTitle => 'العائلة';

  @override
  String get settingsFamilyBody => 'الأبطال على هذا الجهاز، ولغة التطبيق.';

  @override
  String get familyPeopleTitle => 'أشخاص في القصص';

  @override
  String familyPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشخاص',
      one: 'شخص واحد',
      zero: 'لا أحد محفوظ بعد',
    );
    return '$_temp0';
  }

  @override
  String get familyPeopleBody =>
      'الأم والأب والأخوات والإخوة والأجداد والأصدقاء الذين يمكنهم الظهور في قصة. تبقى الصور على هذا الجهاز.';

  @override
  String get familyPeopleEmptyTitle => 'لا أحد محفوظ بعد';

  @override
  String get familyPeopleEmptyBody => 'أضف الأشخاص الذين يمكن أن تضمّهم القصة.';

  @override
  String get addFamilyMember => 'أضف شخصًا';

  @override
  String get editFamilyMember => 'تعديل الشخص';

  @override
  String get familyMemberName => 'الاسم';

  @override
  String get familyMemberNameRequired => 'اكتب اسمًا.';

  @override
  String get familyMemberRole => 'من هذا؟';

  @override
  String get familyRoleMother => 'الأم';

  @override
  String get familyRoleFather => 'الأب';

  @override
  String get familyRoleSister => 'الأخت';

  @override
  String get familyRoleBrother => 'الأخ';

  @override
  String get familyRoleGrandmother => 'الجدة';

  @override
  String get familyRoleGrandfather => 'الجد';

  @override
  String get familyRoleFriend => 'صديق';

  @override
  String get familyRoleOther => 'شخص آخر';

  @override
  String get familyMemberLooks => 'كيف يبدو؟ (اختياري)';

  @override
  String get familyMemberLooksHint => 'الشعر، النظارات، وشاح';

  @override
  String get familyMemberPhotoNote =>
      'تبقى الصورة على هذا الجهاز، ولا تُرسل لرسم قصة إلا بعد موافقتك في كل مرة.';

  @override
  String get familyMemberSave => 'حفظ';

  @override
  String familyMemberDeleteTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get familyMemberDeleteBody => 'ستُزال صورته من هذا الجهاز.';

  @override
  String familyMemberLimit(int count) {
    return 'يمكنك حفظ $count أشخاص على الأكثر.';
  }

  @override
  String get familyMemberSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get settingsReadingTitle => 'القراءة';

  @override
  String get settingsReadingBody =>
      'شكل صفحات القصة، وطريقة قراءتها بصوت عالٍ.';

  @override
  String get settingsPcTitle => 'الكمبيوتر';

  @override
  String get settingsPcBody =>
      'مكان كتابة القصص، والأجهزة التي يثق بها الكمبيوتر، والمكتبة دون اتصال.';

  @override
  String get settingsSafetyTitle => 'الأمان';

  @override
  String get settingsSafetyBody =>
      'رمز PIN للوالدين، ولغة القصص وأفكارها والمواضيع التي يجب تجنبها لكل طفل.';

  @override
  String get settingsDataTitle => 'بياناتك';

  @override
  String get settingsDataBody =>
      'النسخ الاحتياطية، وما يبقى على هذا الجهاز، وحذفه كله.';

  @override
  String get settingsAboutSummary => 'ما هذا التطبيق ومن يكتب قصصه';

  @override
  String get appsTitle => 'التطبيقات';

  @override
  String get appsSummary => 'Iam - hero لأجهزة أندرويد وآيفون';

  @override
  String get appsBody => 'ضع Iam - hero على هاتف أو جهاز لوحي.';

  @override
  String get appsAndroidTitle => 'أندرويد';

  @override
  String get appsAndroidDownload => 'تنزيل لأندرويد (APK)';

  @override
  String get appsAndroidOpen =>
      'اضغط الزر على هاتفك، ثم افتح الملف الذي تم تنزيله.';

  @override
  String get appsAndroidAllow =>
      'إذا سألك أندرويد، فاسمح للمتصفح بتثبيت التطبيقات، ثم اضغط تثبيت.';

  @override
  String get appsAndroidUpdate =>
      'للتحديث، نزّل الملف مجددًا وثبّت الإصدار الجديد فوق القديم. تبقى كتبك محفوظة.';

  @override
  String get appsIphoneTitle => 'آيفون وآيباد';

  @override
  String get appsIphoneHome =>
      'الطريقة السهلة: افتح الموقع في Safari، واضغط مشاركة، ثم إضافة إلى الشاشة الرئيسية. لا حاجة إلى أي ملف.';

  @override
  String get appsIphoneDownload => 'تنزيل لآيفون (IPA)';

  @override
  String get appsIphoneSideload =>
      'لاستخدام ملف التطبيق بدلًا من ذلك، نزّله على كمبيوتر وثبّته ببرنامج Sideloadly (sideloadly.io) وحساب Apple الخاص بعائلتك. الملف غير موقّع، لذلك لا يمكن فتحه مباشرة على الآيفون.';

  @override
  String get appsIphoneRenew =>
      'مع حساب Apple المجاني، يجب تجديد التطبيق من الكمبيوتر كل 7 أيام.';

  @override
  String get appsThisDevice => 'لهذا الجهاز';

  @override
  String get appsGoodToKnow => 'معلومات مفيدة';

  @override
  String appsBooksStay(String page) {
    return 'تبقى الكتب حيث صُنعت. لكل تطبيق ولكل متصفح رفّ خاص به، حتى على الهاتف نفسه. لنقل الكتب، احفظ ملف نسخة احتياطية من الإعدادات > $page واستعده في المكان الآخر.';
  }

  @override
  String get appsPasswordOnce =>
      'في التطبيق، يُدخل أحد الوالدين كلمة مرور العائلة مرة واحدة.';

  @override
  String get appsUpdateHere =>
      'لمعرفة إن كان هناك تحديث، افتح هذه الصفحة على الموقع وقارن رقم الإصدار.';

  @override
  String appsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get appsVersionNone => 'بُني هذا الإصدار يدويًا وليس له رقم.';

  @override
  String appsLinkFailed(String link) {
    return 'تعذر فتح الرابط: $link';
  }

  @override
  String get cloudPasswordTitle => 'كلمة مرور العائلة';

  @override
  String get cloudPasswordBody =>
      'أدخل كلمة المرور التي تستخدمها على الموقع. تُحفظ فقط في التخزين المحمي على هذا الجهاز، وتُرسل فقط إلى موقع عائلتك، ولا تدخل أبدًا في أي نسخة احتياطية.';

  @override
  String get cloudPasswordShow => 'إظهار كلمة المرور';

  @override
  String get cloudPasswordHide => 'إخفاء كلمة المرور';

  @override
  String get cloudPasswordCheck => 'تحقق واحفظ';

  @override
  String get cloudPasswordSaved => 'كلمة المرور صحيحة. يمكنك صنع القصص الآن.';

  @override
  String get cloudPasswordWrong =>
      'لم تُقبل كلمة المرور. انتبه إلى الأحرف الكبيرة وحاول مجددًا.';

  @override
  String get cloudPasswordUnreachable =>
      'لم يستجب الموقع. تحقق من الاتصال بالإنترنت ثم حاول مجددًا.';

  @override
  String get cloudPasswordNotKept =>
      'تعذر على هذا الجهاز حفظ كلمة المرور. حاول مجددًا.';

  @override
  String get cloudPasswordForget => 'إزالة كلمة المرور من هذا الجهاز';

  @override
  String get cloudPasswordEnter => 'أدخل كلمة مرور العائلة';

  @override
  String get cloudPasswordNeeded =>
      'قبل أن يصنع هذا الجهاز القصص، يُدخل أحد الوالدين كلمة مرور العائلة مرة واحدة.';

  @override
  String get cloudPasswordChanged =>
      'تغيّرت كلمة مرور العائلة. أدخل الجديدة للمتابعة.';

  @override
  String get cloudPasswordWebsite =>
      'يحتاج إلى هذا تطبيقا أندرويد وآيفون فقط. على الموقع، يطلب المتصفح كلمة المرور.';

  @override
  String get cloudAccessReady => 'أُدخلت على هذا الجهاز';

  @override
  String get cloudAccessMissing => 'لم تُدخل بعد';

  @override
  String get cloudAccessRefused => 'لم تعد مقبولة';

  @override
  String get cloudNoAddressTitle => 'لا يستطيع هذا التطبيق صنع القصص';

  @override
  String get cloudNoAddressBody =>
      'بُنيت هذه النسخة من التطبيق دون عنوان موقع عائلتك، لذلك لا تستطيع صنع قصص جديدة. كل ما عدا ذلك يعمل.';

  @override
  String get cloudSignedOut =>
      'كلمة مرور العائلة غير موجودة أو تغيّرت. أدخلها ثم تابع. الصفحات المكتملة محفوظة.';

  @override
  String get settingsNoHeroes => 'لا توجد ملفات أبطال على هذا الجهاز بعد';

  @override
  String settingsReadingTextSizeValue(String size) {
    return 'حجم النص: $size';
  }

  @override
  String get settingsReadingMixed => 'مختلط';

  @override
  String get settingsReadingEasyOn => 'خط القراءة السهلة مفعّل';

  @override
  String get settingsReadingEasyOff => 'خط القراءة السهلة متوقف';

  @override
  String get settingsReadingEasySome => 'خط القراءة السهلة لبعض الأبطال';

  @override
  String get settingsPcDemo => 'قصص تجريبية';

  @override
  String get settingsPcNotPaired => 'الكمبيوتر · غير مقترن بعد';

  @override
  String get settingsPcPaired => 'مقترن بالكمبيوتر';

  @override
  String get settingsPcNeverSynced => 'لم تتم المزامنة بعد';

  @override
  String settingsPcSyncedAt(String moment) {
    return 'تمت المزامنة $moment';
  }

  @override
  String get settingsSafetyPinOn => 'رمز PIN للوالدين مفعّل';

  @override
  String get settingsSafetyPinOff => 'لا يوجد رمز PIN للوالدين';

  @override
  String settingsDataSummary(int count) {
    return 'القصص على هذا الجهاز: $count';
  }

  @override
  String get settingsNarrationTitle => 'القراءة بصوت عالٍ';

  @override
  String get settingsNarrationBody =>
      'تُختار سرعة القراءة ومقدارها ومؤقّت النوم داخل القارئ في كل مرة تُقرأ فيها قصة بصوت عالٍ. لا يُحفظ أي من ذلك على هذا الجهاز.';

  @override
  String get settingsDangerZone => 'لا يمكن التراجع';

  @override
  String get nameSpellingsTitle => 'الاسم في كل لغة';

  @override
  String nameSpellingsBody(String name) {
    return 'كيف يُكتب اسم $name في كل لغة من لغات القصص. اترك الخانة فارغة لاستخدام الاسم كما كتبته تمامًا.';
  }

  @override
  String get nameSpellingsHint => 'الاسم نفسه بحروف تلك اللغة';

  @override
  String get suggestNameSpellings => 'اسأل الكمبيوتر';

  @override
  String get nameSpellingsSuggesting => 'نسأل الكمبيوتر كيف يُكتب الاسم…';

  @override
  String get nameSpellingsSuggested =>
      'ملأ الكمبيوتر هذه الخانات. راجعها قبل الحفظ.';

  @override
  String get nameSpellingsSuggestFailed =>
      'لم يستطع الكمبيوتر اقتراح الكتابة. يمكنك كتابتها بنفسك.';

  @override
  String get nameSpellingsNeedName => 'اكتب الاسم أولًا.';

  @override
  String get nameSpellingsNeedPc => 'اربط كمبيوتر العائلة ليملأها لك.';

  @override
  String get nameSpellingTooLong => 'هذا أطول من أن يكون اسمًا.';

  @override
  String cloudConsentTitle(String name) {
    return 'استخدام صورة $name؟';
  }

  @override
  String get cloudNotice =>
      'يتلقى Cloudflare AI صورة مصغرة ولقطة قريبة للوجه ووصفًا قصيرًا لشكل البطل والعمر والجنس وأفكار القصة والتفضيلات والمواضيع المستبعدة. يبقى اسم البطل على هذا الجهاز، أما أسماء أفراد العائلة الذين تختارهم للقصة وأوصافهم فتُرسل. تجنب التفاصيل الخاصة. تُحفظ الكتب على هذا الجهاز.';

  @override
  String get cloudWordsTitle => 'إرسال كلمات هذه القصة؟';

  @override
  String get cloudWordsNotice =>
      'تُرسل إلى Cloudflare AI كلمات القصة وعمر القارئ وقواعد المحتوى فقط. لا تُرسل أي صورة، ويُستبدل اسم البطل أولًا.';

  @override
  String get cloudAccept => 'السماح لهذا الكتاب';

  @override
  String get cloudConsentPeople =>
      'تُرسل أيضًا صور هؤلاء الأشخاص ليظهروا في الرسومات كما هم. ألغِ تحديد أي شخص لرسمه من الوصف فقط.';

  @override
  String get cloudQuota =>
      'بلغت حد الاستخدام. أعد محاولة الطلب المحفوظ لاحقًا.';

  @override
  String get cloudFailed =>
      'تعذر إكمال الكتاب. تحقق من اتصالك وأعد محاولة الطلب المحفوظ.';

  @override
  String get cloudStorageFull =>
      'لا توجد مساحة كافية على هذا الجهاز للصور. الصفحات المكتملة محفوظة. أفرغ بعض المساحة ثم تابع.';

  @override
  String generationPicturesDrawn(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total صورة',
      many: '$total صورة',
      few: '$total صور',
      two: 'صورتين',
      one: 'صورة واحدة',
    );
    return 'تم رسم $done من $_temp0';
  }

  @override
  String get keepWithoutPictures => 'احتفظ بالكتاب بدون الصور الناقصة';

  @override
  String get liveStageWriting => 'تُكتب القصة';

  @override
  String get liveStageHero => 'يُجهَّز البطل';

  @override
  String get liveStageFinishing => 'يُجمَع الكتاب';

  @override
  String get liveKeepOpen =>
      'أبقِ التطبيق مفتوحًا أثناء صنع الكتاب. إغلاقه يوقف العمل. افتح التطبيق مجددًا واضغط السهم على هذا الكتاب لإكمال ما توقف.';

  @override
  String get liveDraftNotice =>
      'صور مسودة لم تُعتمد بعد. لا يراها هنا إلا الوالد.';

  @override
  String liveEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      many: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return 'متبقٍ نحو $_temp0';
  }

  @override
  String get liveBookInProgress => 'يُصنع كتاب الآن';

  @override
  String get liveSeeProgress => 'شاهد مدى التقدم';

  @override
  String cloudQuotaDaily(String time) {
    return 'انتهى حد الذكاء الاصطناعي المجاني لليوم. يبدأ من جديد في $time. الصفحات المكتملة محفوظة.';
  }

  @override
  String get cloudQuotaShort =>
      'الذكاء الاصطناعي مشغول لحظة. انتظر بضع دقائق ثم تابع.';

  @override
  String get storyFlavors => 'طابع القصة';

  @override
  String get islamicFlavor => 'إسلامية';

  @override
  String get funnyFlavor => 'مضحكة';

  @override
  String get learningFlavor => 'تعليمية';

  @override
  String get bedtimeFlavor => 'قبل النوم';

  @override
  String get surpriseBook => 'فاجئني';

  @override
  String get ramadanWorld => 'رمضان';

  @override
  String get spaceWorld => 'الفضاء';

  @override
  String get oceanWorld => 'البحر';

  @override
  String get dinoWorld => 'الديناصورات';

  @override
  String get castleWorld => 'القلعة';

  @override
  String get dreamWorld => 'الأحلام';

  @override
  String get ramadanIdea => 'ليالي رمضان في مصر';

  @override
  String get spaceIdea => 'رحلة صاروخية إلى زحل';

  @override
  String get oceanIdea => 'مدينة مخفية تحت البحر';

  @override
  String get dinoIdea => 'مغامرة مع ديناصور صغير';

  @override
  String get castleIdea => 'قلعة فوق السحاب';

  @override
  String get dreamIdea => 'ثعلب نعسان على القمر';

  @override
  String get surpriseIdea01 => 'نجمة صغيرة فقدت لمعانها';

  @override
  String get surpriseIdea02 => 'نزهة على مذنّب لطيف';

  @override
  String get surpriseIdea03 => 'روبوت يريد أن يتعلم الرقص';

  @override
  String get surpriseIdea04 => 'سلحفاة تحمل منارة على ظهرها';

  @override
  String get surpriseIdea05 => 'سباق أحصنة البحر بين المرجان';

  @override
  String get surpriseIdea06 => 'رسالة في زجاجة من صديق بعيد';

  @override
  String get surpriseIdea07 => 'تنّين صغير يخاف من النار';

  @override
  String get surpriseIdea08 => 'ديناصور صغير يجد بيضة ضخمة';

  @override
  String get surpriseIdea09 => 'ديناصور يحب الرسم';

  @override
  String get surpriseIdea10 => 'فارس يخاف من الظلام';

  @override
  String get surpriseIdea11 => 'قلعة في كل غرفة منها فصل مختلف';

  @override
  String get surpriseIdea12 => 'سحابة تريد أن تلمس الجبال';

  @override
  String get surpriseIdea13 => 'فانوس النوم يزور الحيوانات النعسانة';

  @override
  String get surpriseIdea14 => 'قطة تبحر في قارب من وسائد';

  @override
  String get surpriseIdea15 => 'زحليقة قوس قزح إلى غابة الأحلام';

  @override
  String get surpriseIdea16 => 'موكب فوانيس في المدينة القديمة';

  @override
  String get surpriseIdea17 => 'حديقة صغيرة نمت في ليلة واحدة';

  @override
  String get surpriseIdea18 => 'حلزون صغير شجاع في رحلة كبيرة';

  @override
  String get surpriseIdea19 => 'خريطة كنز رسمها دبّ لطيف';

  @override
  String get surpriseIdea20 => 'يوم ماطر يتحول إلى احتفال';

  @override
  String get surpriseIdea21 => 'مخبز يحكي فيه الخبز النكات';

  @override
  String get surpriseIdea22 => 'قطار يعبر الفصول الأربعة';

  @override
  String get surpriseIdea23 => 'صديقان يبنيان قاربًا من الصناديق';

  @override
  String get surpriseIdea24 => 'طائرة ورقية ضائعة تجد طريقها إلى البيت';

  @override
  String get kindLesson => 'اللطف';

  @override
  String get shareLesson => 'المشاركة';

  @override
  String get braveLesson => 'الشجاعة';

  @override
  String get patientLesson => 'الصبر';

  @override
  String get gratefulLesson => 'الشكر';

  @override
  String get yourBook => 'كتابك';

  @override
  String get heroReuse =>
      'تُستخدم صورة البطل لكتابة القصة وإنشاء شخصية مرسومة تُحفظ على هذا الجهاز وتُستخدم في كل رسمة، ويُرسل معها في كل صورة وجه البطل مقرّبًا ووصف قصير لشكله. عند تغيير الصورة تتجدد الشخصية في القصة التالية.';

  @override
  String get nameSpellingsBodyUnnamed =>
      'كيف يُكتب اسم هذا الطفل في كل لغة من لغات القصص. اترك الخانة فارغة لاستخدام الاسم كما كتبته تمامًا.';

  @override
  String storyStep(int step, int count) {
    return 'الخطوة $step من $count';
  }

  @override
  String get celebrationTitle => 'يا للروعة!';

  @override
  String get importStoryFileBody => 'أضف قصة شاركتها معك عائلة أخرى.';

  @override
  String get iconCredits =>
      'أيقونات التنقل: Solar من 480 Design، برخصة CC BY 4.0. الصور ثلاثية الأبعاد: Fluent Emoji من Microsoft، برخصة MIT.';

  @override
  String get picturesTitle => 'الصور';

  @override
  String picturesDrawMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ارسم الصور الناقصة ($count)',
      many: 'ارسم الصور الناقصة ($count)',
      few: 'ارسم الصور الناقصة ($count)',
      two: 'ارسم الصورتين الناقصتين',
      one: 'ارسم الصورة الناقصة',
    );
    return '$_temp0';
  }

  @override
  String picturesDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رُسمت $count صورة.',
      many: 'رُسمت $count صورة.',
      few: 'رُسمت $count صور.',
      two: 'رُسمت صورتان.',
      one: 'رُسمت صورة واحدة.',
      zero: 'لم تُرسم أي صورة.',
    );
    return '$_temp0';
  }

  @override
  String get picturesAnother => 'ارسم نسخة أخرى';

  @override
  String get picturesDrawing => 'جارٍ رسم الصورة. قد يستغرق ذلك دقيقة.';

  @override
  String get picturesAbsent => 'لا توجد صورة بعد';

  @override
  String get picturesCoverTitle => 'الغلاف';

  @override
  String get picturesCoverDraw => 'ارسم غلافًا';

  @override
  String get picturesCoverAnother => 'ارسم غلافًا آخر';

  @override
  String get picturesCoverAbsent => 'لا يوجد غلاف بعد. يعرض الرف أول صورة.';

  @override
  String get picturesCurrent => 'الحالية';

  @override
  String get picturesNew => 'الجديدة';

  @override
  String get picturesKeepNew => 'احتفظ بالجديدة';

  @override
  String get picturesKeepCurrent => 'احتفظ بالتي عندي';

  @override
  String get picturesSaved => 'تم حفظ الصورة.';

  @override
  String get picturesQuota =>
      'انتهى حد الرسم المجاني حاليًا. لم يتغير شيء. حاول لاحقًا.';

  @override
  String get picturesNoRoom =>
      'لا توجد مساحة كافية على هذا الجهاز للصورة. بقيت الصورة الحالية.';

  @override
  String get picturesFailed => 'تعذّر رسم الصورة. بقيت الصورة الحالية.';

  @override
  String get faceFramerTitle => 'تحديد الوجه';

  @override
  String get faceFramerHint => 'اسحب وقرّب حتى يملأ الوجه المربع.';

  @override
  String get faceTipOnePerson => 'شخص واحد فقط في الصورة.';

  @override
  String get faceTipFacing => 'ينظر إلى الكاميرا وفي إضاءة جيدة.';

  @override
  String get faceTipNoCovering => 'بلا قبعة أو نظارة شمسية.';

  @override
  String get faceFramerUse => 'استخدم هذا الإطار';

  @override
  String get frameFaceButton => 'حدّد الوجه';

  @override
  String get heroLookTitle => 'شكل البطل';

  @override
  String get heroLookOpen => 'راجع البطل';

  @override
  String get heroLookSaveFirst => 'احفظ الملف أولًا ثم راجع البطل.';

  @override
  String get heroLookPhoto => 'الصورة';

  @override
  String get heroLookHero => 'البطل';

  @override
  String get heroLookNoHero =>
      'لم يُرسم بطل بعد. أول كتاب يرسمه، أو ارسمه الآن.';

  @override
  String get heroLookWordsLabel => 'ما يظهر: الشعر والعينان والبشرة والنظارة';

  @override
  String get heroLookReadPhoto => 'اقرأ من الصورة';

  @override
  String get heroLookSaveWords => 'احفظ الكلمات';

  @override
  String get heroLookWordsSaved => 'حُفظت الكلمات. سيستخدمها البطل التالي.';

  @override
  String get heroLookDescribed => 'راجع الكلمات وصحّحها عند الحاجة ثم احفظ.';

  @override
  String get heroLookDraw => 'ارسم البطل';

  @override
  String get heroLookAnother => 'نسخة أخرى';

  @override
  String get heroLookDrawing => 'جارٍ رسم البطل. قد يستغرق دقيقة.';

  @override
  String get heroLookKept =>
      'تم الحفظ. تستخدم كل الكتب هذا البطل حتى تتغير الصورة أو الكلمات.';

  @override
  String get picturesStopped => 'تم الإيقاف. لم يتغير شيء.';
}
