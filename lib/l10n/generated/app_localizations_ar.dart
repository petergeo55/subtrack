// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Subtrack';

  @override
  String get navDashboard => 'الرئيسية';

  @override
  String get navInsights => 'التحليلات';

  @override
  String get navSubscriptions => 'الاشتراكات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get totalMonthlySpend => 'إجمالي الإنفاق الشهري';

  @override
  String get totalYearlySpend => 'إجمالي الإنفاق السنوي';

  @override
  String get approxTotalsHint =>
      'يشمل مبالغ محوّلة بأسعار الصرف اليدوية التي أدخلتها';

  @override
  String get spendingByCategory => 'الإنفاق حسب الفئة';

  @override
  String get upcomingRenewals => 'التجديدات القادمة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get dueToday => 'يُستحق اليوم';

  @override
  String get dueTomorrow => 'يُستحق غداً';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقٍ $count يوم',
      many: 'باقٍ $count يوماً',
      few: 'باقٍ $count أيام',
      two: 'باقٍ يومان',
      one: 'باقٍ يوم واحد',
      zero: 'يُستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get categoryEntertainment => 'ترفيه';

  @override
  String get categoryMusic => 'موسيقى';

  @override
  String get categorySoftware => 'برامج';

  @override
  String get categoryCloud => 'تخزين سحابي';

  @override
  String get categoryUtilities => 'خدمات ومرافق';

  @override
  String get categoryHealth => 'صحة ولياقة';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get activeSubscriptions => 'الاشتراكات النشطة';

  @override
  String get searchCurrencies => 'ابحث عن عملة...';

  @override
  String get searchHint => 'ابحث في الاشتراكات...';

  @override
  String subscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشتراك',
      many: '$count اشتراكاً',
      few: '$count اشتراكات',
      two: 'اشتراكان',
      one: 'اشتراك واحد',
      zero: 'لا توجد اشتراكات',
    );
    return '$_temp0';
  }

  @override
  String get emptyListTitle => 'لا توجد اشتراكات بعد';

  @override
  String get emptyListSubtitle =>
      'أضف اشتراكك الأول ولن يفوتك أي تجديد بعد الآن.';

  @override
  String get addSubscriptionCta => 'إضافة اشتراك';

  @override
  String get searchNoResults => 'لا نتائج تطابق بحثك';

  @override
  String get filterAndSort => 'التصفية والترتيب';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterActive => 'نشط';

  @override
  String get filterPaused => 'متوقف مؤقتاً';

  @override
  String get filterArchived => 'مؤرشف';

  @override
  String get sortByName => 'الاسم';

  @override
  String get sortByPrice => 'السعر';

  @override
  String get sortByRenewal => 'التجديد القادم';

  @override
  String nextOn(String date) {
    return 'التالي: $date';
  }

  @override
  String get cycleWeekly => 'أسبوعي';

  @override
  String get cycleMonthly => 'شهري';

  @override
  String get cycleQuarterly => 'ربع سنوي';

  @override
  String get cycleYearly => 'سنوي';

  @override
  String get cycleCustom => 'مخصص';

  @override
  String cycleEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'كل $days يوم',
      many: 'كل $days يوماً',
      few: 'كل $days أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get perMonth => '/ شهرياً';

  @override
  String get perYear => '/ سنوياً';

  @override
  String get addSubscription => 'إضافة اشتراك';

  @override
  String get editSubscription => 'تعديل الاشتراك';

  @override
  String get serviceName => 'اسم الخدمة';

  @override
  String get serviceNameHint => 'مثال: Netflix أو Spotify';

  @override
  String get amount => 'المبلغ';

  @override
  String get currency => 'العملة';

  @override
  String get category => 'الفئة';

  @override
  String get billingCycle => 'دورة الفوترة';

  @override
  String get firstBillingDate => 'تاريخ أول فاتورة';

  @override
  String get customDays => 'التكرار كل (أيام)';

  @override
  String get paymentMethod => 'وسيلة الدفع';

  @override
  String get paymentMethodHint => 'مثال: فيزا •••• 4242';

  @override
  String textTooLong(int max) {
    return 'استخدم $max حرفًا على الأكثر.';
  }

  @override
  String get notes => 'ملاحظات (اختياري)';

  @override
  String get notesHint => 'أضف أي تفاصيل أو روابط...';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorGold => 'ذهبي';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorPurple => 'بنفسجي';

  @override
  String get colorPink => 'وردي';

  @override
  String get colorIndicator => 'لون مميز';

  @override
  String get iconSection => 'الأيقونة';

  @override
  String get emojiLabel => 'إيموجي';

  @override
  String get photoLabel => 'صورة';

  @override
  String get removeLabel => 'إزالة';

  @override
  String get pickEmojiTitle => 'اختر إيموجي';

  @override
  String get imageTooLarge => 'هذه الصورة كبيرة جداً (الحد الأقصى 12 ميجابايت)';

  @override
  String get saveSubscription => 'حفظ الاشتراك';

  @override
  String get nameRequired => 'أدخل اسم الخدمة';

  @override
  String get amountInvalid => 'أدخل مبلغاً صحيحاً';

  @override
  String get customDaysInvalid => 'أدخل عدد أيام بين 1 و999';

  @override
  String get dateRequired => 'اختر تاريخ أول فاتورة';

  @override
  String freeLimitReached(int limit) {
    return 'الخطة المجانية محدودة بـ $limit اشتراكات نشطة';
  }

  @override
  String get priceHistory => 'سجل الأسعار';

  @override
  String lastNMonths(int months) {
    return 'آخر $months شهراً';
  }

  @override
  String get subscriptionDetails => 'تفاصيل الاشتراك';

  @override
  String get details => 'التفاصيل';

  @override
  String get nextBilling => 'الفاتورة القادمة';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusPaused => 'متوقف مؤقتاً';

  @override
  String get statusArchived => 'مؤرشف';

  @override
  String get reminderNotifications => 'إشعارات التذكير';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'قبل الفوترة بـ $days يوم',
      many: 'قبل الفوترة بـ $days يوماً',
      few: 'قبل الفوترة بـ $days أيام',
      two: 'قبل الفوترة بيومين',
      one: 'قبل الفوترة بيوم',
    );
    return '$_temp0';
  }

  @override
  String get sameDayReminder => 'في يوم الفوترة';

  @override
  String get editAction => 'تعديل الاشتراك';

  @override
  String get deleteAction => 'حذف';

  @override
  String get deleteConfirmTitle => 'حذف الاشتراك؟';

  @override
  String deleteConfirmBody(String name) {
    return 'سيتم حذف \"⁨$name⁩\" وسجله بالكامل. لا يمكن التراجع عن هذا.';
  }

  @override
  String get pauseAction => 'إيقاف مؤقت';

  @override
  String get resumeAction => 'استئناف';

  @override
  String get archiveAction => 'أرشفة';

  @override
  String get unarchiveAction => 'إلغاء الأرشفة';

  @override
  String get markPaid => 'تحديد كمدفوع';

  @override
  String get markSkipped => 'تحديد كمتخطى';

  @override
  String get renewalRecorded => 'تم تسجيل التجديد';

  @override
  String get historySection => 'سجل التجديدات';

  @override
  String get paidLabel => 'مدفوع';

  @override
  String get skippedLabel => 'متخطى';

  @override
  String get noHistoryYet => 'لا توجد تجديدات مسجلة بعد';

  @override
  String get calendarTitle => 'تقويم التجديدات';

  @override
  String get calendarNoRenewals => 'لا تجديدات في هذا اليوم';

  @override
  String get spendingInsights => 'تحليلات الإنفاق';

  @override
  String get averageMonthlySpend => 'متوسط الإنفاق الشهري';

  @override
  String get perMonthShort => '/ شهر';

  @override
  String vsLastMonth(String percent) {
    return '$percent عن الشهر الماضي';
  }

  @override
  String get spendingTrends => 'اتجاهات الإنفاق';

  @override
  String get categoryAnalysis => 'تحليل الفئات';

  @override
  String get savingsOpportunity => 'فرصة للتوفير';

  @override
  String savingsBody(int count, String category, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لديك $count خدمة متداخلة في فئة $category. دمجها قد يوفر لك ⁨$amount⁩ شهرياً.',
      few:
          'لديك $count خدمات متداخلة في فئة $category. دمجها قد يوفر لك ⁨$amount⁩ شهرياً.',
      two:
          'لديك خدمتان متداخلتان في فئة $category. دمجهما قد يوفر لك ⁨$amount⁩ شهرياً.',
    );
    return '$_temp0';
  }

  @override
  String get reviewSubscriptions => 'مراجعة الاشتراكات';

  @override
  String forecastTitle(int days) {
    return 'خلال $days يوماً القادمة';
  }

  @override
  String forecastBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تجديد مستحق',
      many: '$count تجديداً مستحقاً',
      few: '$count تجديدات مستحقة',
      two: 'تجديدان مستحقان',
      one: 'تجديد واحد مستحق',
      zero: 'لا تجديدات مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get advancedInsightsTitle => 'تحليلات متقدمة';

  @override
  String get advancedInsightsLockedBody =>
      'افتح اتجاهات الإنفاق عبر الشهور، وتحليل الفئات بالنسب المئوية، وكاشف الخدمات المتداخلة التي يمكنك الاستغناء عنها.';

  @override
  String get unlockPremiumCta => 'افتح مع بريميوم';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get appearanceSection => 'المظهر';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'افتراضي النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get financeSection => 'المالية';

  @override
  String get defaultCurrency => 'العملة الافتراضية';

  @override
  String get currencyChangeWarning =>
      'تغيير العملة يمسح أسعار الصرف اليدوية ويوقف الميزانية الحالية.';

  @override
  String get privateReminder => 'افتح Subtrack للاطلاع على التفاصيل.';

  @override
  String get exchangeRates => 'أسعار الصرف';

  @override
  String exchangeRatesEmpty(String currency) {
    return 'كل اشتراكاتك بعملة $currency. أي اشتراك بعملة أخرى سيظهر هنا لتحدد سعر صرفه.';
  }

  @override
  String get exchangeRatesSubtitle => 'أسعار يدوية لدمج العملات';

  @override
  String exchangeRateHint(String code) {
    return '1 $code =';
  }

  @override
  String get monthlyBudget => 'الميزانية الشهرية';

  @override
  String get budgetOff => 'غير مفعّلة';

  @override
  String get budgetDialogBody =>
      'احصل على تحذير عندما تتجاوز اشتراكاتك الشهرية هذا المبلغ.';

  @override
  String get budgetTurnOff => 'إيقاف';

  @override
  String budgetRemaining(String amount) {
    return 'باقٍ ⁨$amount⁩ هذا الشهر';
  }

  @override
  String budgetOverBy(String amount) {
    return 'تجاوزت الميزانية بـ ⁨$amount⁩';
  }

  @override
  String get notificationsSection => 'الإشعارات';

  @override
  String get defaultReminderTime => 'وقت التذكير الافتراضي';

  @override
  String get reminderTimeOfDay => 'ساعة التذكير';

  @override
  String get customReminderCta => 'أيام مخصصة';

  @override
  String get customReminderTitle => 'تذكير مخصص';

  @override
  String customReminderLabel(int max) {
    return 'عدد الأيام قبل الفوترة (1-$max)';
  }

  @override
  String get monthlySummary => 'الملخص الشهري';

  @override
  String get monthlySummarySubtitle => 'تقدير شهري لتكلفة اشتراكاتك النشطة';

  @override
  String get notifSummaryTitle => 'التكلفة الشهرية التقديرية';

  @override
  String notifSummaryBody(String amount) {
    return 'تبلغ تكلفة اشتراكاتك حوالي ⁨$amount⁩ شهريًا.';
  }

  @override
  String get notifPermissionOff => 'الإشعارات معطّلة — لن تصلك التذكيرات';

  @override
  String get notifPermissionCta => 'تفعيل';

  @override
  String get dataSection => 'البيانات';

  @override
  String get exportData => 'تصدير البيانات';

  @override
  String get exportDataSubtitle => 'مشاركة كـ JSON أو CSV أو PDF';

  @override
  String get exportJson => 'تصدير نسخة احتياطية JSON';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get importData => 'استيراد البيانات';

  @override
  String get importDataSubtitle => 'استعادة من ملف نسخة احتياطية';

  @override
  String get importConfirmTitle => 'استبدال كل البيانات؟';

  @override
  String get importConfirmBody =>
      'يستبدل الاستيراد اشتراكاتك وإعداداتك. إذا تغيّرت عملة العرض، ستُمسح أسعار الصرف اليدوية.';

  @override
  String get importDone => 'تمت استعادة النسخة الاحتياطية';

  @override
  String get exportDone => 'تمت مشاركة الملف';

  @override
  String get importInvalid => 'هذا الملف ليس نسخة احتياطية صالحة من Subtrack';

  @override
  String get languageSection => 'اللغة';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get langSystem => 'افتراضي النظام';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'العربية';

  @override
  String get premiumSection => 'بريميوم';

  @override
  String get premiumTitle => 'Subtrack Premium';

  @override
  String get premiumActive => 'بريميوم مفعّل — شكراً لك!';

  @override
  String get premiumPitch => 'دفعة واحدة فقط. بدون اشتراك.';

  @override
  String get premiumFeatUnlimited => 'اشتراكات غير محدودة';

  @override
  String get premiumFeatBudget => 'ميزانية شهرية وتنبيهات';

  @override
  String get premiumFeatInsights => 'تحليلات إنفاق متقدمة';

  @override
  String get premiumFeatReminders => 'أيام وساعة تذكير مخصصة';

  @override
  String get premiumFeatCsv => 'تصدير CSV و PDF';

  @override
  String get premiumFeatIcons => 'أيقونات مخصصة';

  @override
  String buyPremiumFor(String price) {
    return 'الترقية مقابل ⁨$price⁩';
  }

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get purchaseFailed => 'عملية الشراء لم تتم. حاول مرة أخرى.';

  @override
  String get restoreNothing => 'لا توجد مشتريات سابقة على حساب Google هذا.';

  @override
  String get restoreFailed => 'تعذّر الاتصال بـ Google Play. حاول لاحقًا.';

  @override
  String get purchaseWaiting =>
      'الدفع لا يزال معلّقًا. سيتم تفعيل بريميوم عندما يؤكده Google Play.';

  @override
  String get purchasePending => 'الشراء قيد المعالجة...';

  @override
  String get storeUnavailable => 'Google Play غير متاح على هذا الجهاز';

  @override
  String get premiumLocked => 'ميزة بريميوم';

  @override
  String get partnersSection => 'تقسيم التكلفة';

  @override
  String get partnersSubtitle => 'الأصدقاء المشاركون في هذا الاشتراك';

  @override
  String get addPartner => 'إضافة شريك';

  @override
  String get partnerName => 'اسم الشريك';

  @override
  String get partnerShare => 'نصيبه في كل دورة';

  @override
  String get partnerNotPaid => 'لم يدفع بعد';

  @override
  String get partnerNameRequired => 'أدخل اسم الشريك';

  @override
  String partnerOwesYou(String amount) {
    return 'الشركاء مدينون لك بمبلغ ⁨$amount⁩';
  }

  @override
  String partnerUnpaidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حصة غير مدفوعة',
      few: '$count حصص غير مدفوعة',
      two: 'حصتان غير مدفوعتين',
      one: 'حصة واحدة غير مدفوعة',
    );
    return '$_temp0';
  }

  @override
  String partnerOptions(String name) {
    return 'خيارات ⁨$name⁩';
  }

  @override
  String partnerStatus(String name, String status) {
    return '⁨$name⁩: $status';
  }

  @override
  String get removePartner => 'إزالة الشريك';

  @override
  String get totalPaidSoFar => 'إجمالي ما دفعته';

  @override
  String get exportFailed => 'تعذّر تصدير الملف';

  @override
  String get exportPdf => 'تصدير تقرير PDF';

  @override
  String get pdfPremiumSubtitle => 'ملخص شهري يمكنك طباعته أو مشاركته';

  @override
  String get pdfReportTitle => 'التقرير الشهري';

  @override
  String pdfGeneratedOn(String date) {
    return 'أُنشئ في $date';
  }

  @override
  String get pdfMonthlyTotal => 'الإجمالي الشهري';

  @override
  String get pdfYearlyTotal => 'الإجمالي السنوي';

  @override
  String get pdfActiveCount => 'الاشتراكات النشطة';

  @override
  String get pdfByCategory => 'الإنفاق حسب الفئة';

  @override
  String get pdfSubsTable => 'اشتراكاتك';

  @override
  String get pdfColService => 'الخدمة';

  @override
  String get pdfColPrice => 'السعر';

  @override
  String get pdfColCycle => 'الدورة';

  @override
  String get pdfColNext => 'التجديد القادم';

  @override
  String get pdfNext30 => 'مدفوعات الثلاثين يومًا القادمة';

  @override
  String get aboutSection => 'عن التطبيق';

  @override
  String get aboutVersion => 'الإصدار';

  @override
  String get aboutDeveloper => 'المطوّر';

  @override
  String get aboutContact => 'التواصل';

  @override
  String get copiedToClipboard => 'تم النسخ';

  @override
  String get onb1Title => 'كل الاشتراكات.\nفي مكان واحد.';

  @override
  String get onb1Body =>
      'تتبّع ما تدفعه لـ Netflix وSpotify وiCloud وغيرها — بإجمالي شهري واحد واضح.';

  @override
  String get onb2Title => 'لن يفوتك\nأي تجديد.';

  @override
  String get onb2Body =>
      'احصل على تذكير قبل كل خصم. يعمل Subtrack دون اتصال تماماً — التذكيرات تصل حتى بدون إنترنت.';

  @override
  String get onb3Title => 'بياناتك\nتبقى لك.';

  @override
  String get onb3Body =>
      'بدون حساب. بدون سحابة. بدون تتبع. التطبيق لا يملك حتى صلاحية الإنترنت.';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String notifTitleToday(String name) {
    return '⁨$name⁩ يتجدد اليوم';
  }

  @override
  String notifTitleUpcoming(String name) {
    return '⁨$name⁩ يتجدد قريباً';
  }

  @override
  String notifBodyToday(String price) {
    return 'سيتم خصم ⁨$price⁩ اليوم.';
  }

  @override
  String notifBodyUpcoming(String price, int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم',
      many: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return '⁨$price⁩ خلال $_temp0 — $date.';
  }

  @override
  String get trialSwitch => 'فترة تجريبية مجانية';

  @override
  String get trialSwitchSubtitle => 'تابع التجربة واحصل على تحذير قبل أول خصم';

  @override
  String get trialEndDateLabel => 'نهاية التجربة (أول خصم)';

  @override
  String get trialBadge => 'تجريبي';

  @override
  String notifTrialTitle(String name) {
    return '⁨$name⁩: التجربة على وشك الانتهاء!';
  }

  @override
  String notifTrialBody(String price, String date) {
    return 'سيتم خصم ⁨$price⁩ يوم $date. ألغِ الآن إذا لم ترغب في الاستمرار.';
  }

  @override
  String get priceIncreaseTitle => 'زيادة في السعر';

  @override
  String priceIncreaseBody(String name, String monthly, String yearly) {
    return '⁨$name⁩ زاد ⁨$monthly⁩ شهرياً — أي ⁨$yearly⁩ زيادة في السنة.';
  }

  @override
  String get savedSinceTitle => 'فلوس وفّرتها';

  @override
  String get savedCaption => 'منذ إيقاف أو إلغاء اشتراكاتك';

  @override
  String savedSinceDate(String date) {
    return 'منذ $date';
  }

  @override
  String get securitySection => 'الأمان';

  @override
  String get appLock => 'قفل التطبيق';

  @override
  String get appLockSubtitle => 'يتطلب رقم سري (PIN) عند فتح التطبيق';

  @override
  String get unlockReason => 'افتح Subtrack';

  @override
  String get appLockUnsupported => 'لا توجد بصمة أو وجه مضبوط على هذا الجهاز';

  @override
  String get changePin => 'تغيير الرقم السري';

  @override
  String get changePinSubtitle => 'تحديث الرقم المكوّن من 4 أرقام';

  @override
  String get biometricUnlock => 'الفتح بالبصمة';

  @override
  String get biometricUnlockSubtitle =>
      'استخدم البصمة أو الوجه كطريقة سريعة بدل الرقم السري';

  @override
  String get pinCreateTitle => 'أنشئ رقم سري';

  @override
  String get pinCreateSubtitle => 'ستستخدمه لفتح التطبيق';

  @override
  String get pinConfirmTitle => 'أكّد الرقم السري';

  @override
  String get pinConfirmSubtitle => 'أدخله مرة أخرى';

  @override
  String get pinEnterTitle => 'أدخل الرقم السري';

  @override
  String get pinEnterSubtitle => 'أدخل الرقم المكوّن من 4 أرقام';

  @override
  String get pinWrong => 'رقم غير صحيح، حاول مرة أخرى';

  @override
  String pinTooManyAttempts(String time) {
    return 'محاولات خاطئة كثيرة. حاول مرة أخرى بعد $time.';
  }

  @override
  String get pinUseBiometric => 'الفتح بالبصمة أو الوجه';

  @override
  String get pinDeleteDigit => 'حذف آخر رقم';

  @override
  String pinDigitsEntered(int count, int total) {
    return 'تم إدخال $count من $total أرقام';
  }

  @override
  String get pinMismatch => 'الرقمان غير متطابقان، حاول مرة أخرى';

  @override
  String get pinChanged => 'تم تغيير الرقم السري';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get ok => 'حسناً';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get discardChanges => 'هل تريد تجاهل التغييرات؟';

  @override
  String get editPartner => 'تعديل الشريك';

  @override
  String get loadFailed => 'تعذّر تحميل بياناتك. حاول مرة أخرى.';

  @override
  String get genericError => 'حدث خطأ ما';
}
