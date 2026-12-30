// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Subtrack';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navInsights => 'Insights';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navSettings => 'Settings';

  @override
  String get totalMonthlySpend => 'TOTAL MONTHLY SPEND';

  @override
  String get totalYearlySpend => 'TOTAL YEARLY SPEND';

  @override
  String get approxTotalsHint =>
      'Includes amounts converted with your manual exchange rates';

  @override
  String get spendingByCategory => 'Spending by Category';

  @override
  String get upcomingRenewals => 'Upcoming Renewals';

  @override
  String get seeAll => 'See all';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryMusic => 'Music';

  @override
  String get categorySoftware => 'Software';

  @override
  String get categoryCloud => 'Cloud Storage';

  @override
  String get categoryUtilities => 'Utilities';

  @override
  String get categoryHealth => 'Health & Fitness';

  @override
  String get categoryOther => 'Other';

  @override
  String get activeSubscriptions => 'Active Subscriptions';

  @override
  String get searchCurrencies => 'Search currencies...';

  @override
  String get searchHint => 'Search subscriptions...';

  @override
  String subscriptionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Total',
      one: '1 Total',
      zero: 'No subscriptions',
    );
    return '$_temp0';
  }

  @override
  String get emptyListTitle => 'No subscriptions yet';

  @override
  String get emptyListSubtitle =>
      'Add your first subscription and never miss a renewal again.';

  @override
  String get addSubscriptionCta => 'Add subscription';

  @override
  String get searchNoResults => 'Nothing matches your search';

  @override
  String get filterAndSort => 'Filter and sort';

  @override
  String get filterAll => 'All';

  @override
  String get filterActive => 'Active';

  @override
  String get filterPaused => 'Paused';

  @override
  String get filterArchived => 'Archived';

  @override
  String get sortByName => 'Name';

  @override
  String get sortByPrice => 'Price';

  @override
  String get sortByRenewal => 'Next renewal';

  @override
  String nextOn(String date) {
    return 'Next: $date';
  }

  @override
  String get cycleWeekly => 'Weekly';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleQuarterly => 'Quarterly';

  @override
  String get cycleYearly => 'Yearly';

  @override
  String get cycleCustom => 'Custom';

  @override
  String cycleEveryNDays(int days) {
    return 'Every $days days';
  }

  @override
  String get perMonth => '/ month';

  @override
  String get perYear => '/ year';

  @override
  String get addSubscription => 'Add Subscription';

  @override
  String get editSubscription => 'Edit Subscription';

  @override
  String get serviceName => 'Service Name';

  @override
  String get serviceNameHint => 'e.g., Netflix, Spotify';

  @override
  String get amount => 'Amount';

  @override
  String get currency => 'Currency';

  @override
  String get category => 'Category';

  @override
  String get billingCycle => 'Billing Cycle';

  @override
  String get firstBillingDate => 'First Billing Date';

  @override
  String get customDays => 'Repeat every (days)';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get paymentMethodHint => 'e.g., Visa •••• 4242';

  @override
  String textTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get notes => 'Notes (Optional)';

  @override
  String get notesHint => 'Add any details or links...';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorIndicator => 'Color Indicator';

  @override
  String get iconSection => 'Icon';

  @override
  String get emojiLabel => 'Emoji';

  @override
  String get photoLabel => 'Photo';

  @override
  String get removeLabel => 'Remove';

  @override
  String get pickEmojiTitle => 'Pick an emoji';

  @override
  String get imageTooLarge => 'That image is too large (max 12 MB)';

  @override
  String get saveSubscription => 'Save Subscription';

  @override
  String get nameRequired => 'Enter a service name';

  @override
  String get amountInvalid => 'Enter a valid amount';

  @override
  String get customDaysInvalid => 'Enter days between 1 and 999';

  @override
  String get dateRequired => 'Pick the first billing date';

  @override
  String freeLimitReached(int limit) {
    return 'Free plan is limited to $limit active subscriptions';
  }

  @override
  String get priceHistory => 'Price History';

  @override
  String lastNMonths(int months) {
    return 'Last $months months';
  }

  @override
  String get subscriptionDetails => 'Subscription Details';

  @override
  String get details => 'Details';

  @override
  String get nextBilling => 'Next Billing';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusArchived => 'Archived';

  @override
  String get reminderNotifications => 'Reminder Notifications';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before billing',
      one: '1 day before billing',
    );
    return '$_temp0';
  }

  @override
  String get sameDayReminder => 'On billing day';

  @override
  String get editAction => 'Edit Subscription';

  @override
  String get deleteAction => 'Delete';

  @override
  String get deleteConfirmTitle => 'Delete subscription?';

  @override
  String deleteConfirmBody(String name) {
    return '\"$name\" and its full history will be removed. This cannot be undone.';
  }

  @override
  String get pauseAction => 'Pause';

  @override
  String get resumeAction => 'Resume';

  @override
  String get archiveAction => 'Archive';

  @override
  String get unarchiveAction => 'Unarchive';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get markSkipped => 'Mark skipped';

  @override
  String get renewalRecorded => 'Renewal recorded';

  @override
  String get historySection => 'Renewal History';

  @override
  String get paidLabel => 'Paid';

  @override
  String get skippedLabel => 'Skipped';

  @override
  String get noHistoryYet => 'No renewals recorded yet';

  @override
  String get calendarTitle => 'Renewal Calendar';

  @override
  String get calendarNoRenewals => 'No renewals on this day';

  @override
  String get spendingInsights => 'Spending Insights';

  @override
  String get averageMonthlySpend => 'Average Monthly Spend';

  @override
  String get perMonthShort => '/ mo';

  @override
  String vsLastMonth(String percent) {
    return '$percent from last month';
  }

  @override
  String get spendingTrends => 'Spending Trends';

  @override
  String get categoryAnalysis => 'Category Analysis';

  @override
  String get savingsOpportunity => 'Savings Opportunity';

  @override
  String savingsBody(int count, String category, String amount) {
    return 'You have $count overlapping services in $category. Consolidating could save you $amount/mo.';
  }

  @override
  String get reviewSubscriptions => 'Review Subscriptions';

  @override
  String forecastTitle(int days) {
    return 'Next $days days';
  }

  @override
  String forecastBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count renewals due',
      one: '1 renewal due',
      zero: 'No renewals due',
    );
    return '$_temp0';
  }

  @override
  String get advancedInsightsTitle => 'Advanced insights';

  @override
  String get advancedInsightsLockedBody =>
      'Unlock spending trends over time, category breakdowns with percentages, and a finder for overlapping services you can cut.';

  @override
  String get unlockPremiumCta => 'Unlock with Premium';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'APPEARANCE';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get financeSection => 'FINANCE';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get currencyChangeWarning =>
      'Changing currency clears manual exchange rates and turns off your current budget.';

  @override
  String get privateReminder => 'Open Subtrack for details.';

  @override
  String get exchangeRates => 'Exchange Rates';

  @override
  String exchangeRatesEmpty(String currency) {
    return 'All your subscriptions are in $currency. A subscription in another currency will show here so you can set its rate.';
  }

  @override
  String get exchangeRatesSubtitle => 'Manual rates for combining currencies';

  @override
  String exchangeRateHint(String code) {
    return '1 $code =';
  }

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get budgetOff => 'Off';

  @override
  String get budgetDialogBody =>
      'Get warned when your monthly subscriptions go over this amount.';

  @override
  String get budgetTurnOff => 'Turn off';

  @override
  String budgetRemaining(String amount) {
    return '$amount left this month';
  }

  @override
  String budgetOverBy(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String get notificationsSection => 'NOTIFICATIONS';

  @override
  String get defaultReminderTime => 'Default reminder time';

  @override
  String get reminderTimeOfDay => 'Reminder time of day';

  @override
  String get customReminderCta => 'Custom days';

  @override
  String get customReminderTitle => 'Custom reminder';

  @override
  String customReminderLabel(int max) {
    return 'Days before billing (1-$max)';
  }

  @override
  String get monthlySummary => 'Monthly summary';

  @override
  String get monthlySummarySubtitle =>
      'A monthly estimate based on your active subscriptions';

  @override
  String get notifSummaryTitle => 'Estimated monthly cost';

  @override
  String notifSummaryBody(String amount) {
    return 'Your subscriptions cost about $amount a month.';
  }

  @override
  String get notifPermissionOff =>
      'Notifications are disabled — reminders won\'t fire';

  @override
  String get notifPermissionCta => 'Enable';

  @override
  String get dataSection => 'DATA';

  @override
  String get exportData => 'Export Data';

  @override
  String get exportDataSubtitle => 'Share as JSON, CSV or PDF';

  @override
  String get exportJson => 'Export JSON backup';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get importData => 'Import Data';

  @override
  String get importDataSubtitle => 'Restore from backup file';

  @override
  String get importConfirmTitle => 'Replace all data?';

  @override
  String get importConfirmBody =>
      'Importing replaces your subscriptions and settings. A different display currency clears manual exchange rates.';

  @override
  String get importDone => 'Backup restored';

  @override
  String get exportDone => 'Export shared';

  @override
  String get importInvalid => 'This file is not a valid Subtrack backup';

  @override
  String get languageSection => 'LANGUAGE';

  @override
  String get appLanguage => 'App Language';

  @override
  String get langSystem => 'System default';

  @override
  String get langEnglish => 'English';

  @override
  String get langArabic => 'العربية';

  @override
  String get premiumSection => 'PREMIUM';

  @override
  String get premiumTitle => 'Subtrack Premium';

  @override
  String get premiumActive => 'Premium active — thank you!';

  @override
  String get premiumPitch => 'One-time purchase. No subscription.';

  @override
  String get premiumFeatUnlimited => 'Unlimited subscriptions';

  @override
  String get premiumFeatBudget => 'Monthly budget & alerts';

  @override
  String get premiumFeatInsights => 'Advanced spending insights';

  @override
  String get premiumFeatReminders => 'Custom reminder days & time';

  @override
  String get premiumFeatCsv => 'CSV & PDF export';

  @override
  String get premiumFeatIcons => 'Custom icons';

  @override
  String buyPremiumFor(String price) {
    return 'Upgrade for $price';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get purchaseFailed => 'The purchase did not go through. Try again.';

  @override
  String get restoreNothing =>
      'No previous purchase found on this Google account.';

  @override
  String get restoreFailed => 'Could not reach Google Play. Try again later.';

  @override
  String get purchaseWaiting =>
      'Your payment is still pending. Premium unlocks once Google Play confirms it.';

  @override
  String get purchasePending => 'Purchase pending...';

  @override
  String get storeUnavailable => 'Google Play is not available on this device';

  @override
  String get premiumLocked => 'Premium feature';

  @override
  String get partnersSection => 'Cost Splitting';

  @override
  String get partnersSubtitle => 'Friends who share this subscription';

  @override
  String get addPartner => 'Add partner';

  @override
  String get partnerName => 'Partner name';

  @override
  String get partnerShare => 'Their share per cycle';

  @override
  String get partnerNotPaid => 'Not paid yet';

  @override
  String get partnerNameRequired => 'Enter a partner name';

  @override
  String partnerOwesYou(String amount) {
    return 'Partners owe you $amount';
  }

  @override
  String partnerUnpaidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unpaid shares',
      one: '1 unpaid share',
    );
    return '$_temp0';
  }

  @override
  String partnerOptions(String name) {
    return 'Options for $name';
  }

  @override
  String partnerStatus(String name, String status) {
    return '$name: $status';
  }

  @override
  String get removePartner => 'Remove partner';

  @override
  String get totalPaidSoFar => 'Total paid so far';

  @override
  String get exportFailed => 'Could not export the file';

  @override
  String get exportPdf => 'Export PDF report';

  @override
  String get pdfPremiumSubtitle => 'Monthly summary you can print or share';

  @override
  String get pdfReportTitle => 'Monthly Report';

  @override
  String pdfGeneratedOn(String date) {
    return 'Generated on $date';
  }

  @override
  String get pdfMonthlyTotal => 'Monthly total';

  @override
  String get pdfYearlyTotal => 'Yearly total';

  @override
  String get pdfActiveCount => 'Active subscriptions';

  @override
  String get pdfByCategory => 'Spending by category';

  @override
  String get pdfSubsTable => 'Your subscriptions';

  @override
  String get pdfColService => 'Service';

  @override
  String get pdfColPrice => 'Price';

  @override
  String get pdfColCycle => 'Cycle';

  @override
  String get pdfColNext => 'Next renewal';

  @override
  String get pdfNext30 => 'Charges in the next 30 days';

  @override
  String get aboutSection => 'ABOUT';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutContact => 'Contact';

  @override
  String get copiedToClipboard => 'Copied';

  @override
  String get onb1Title => 'All subscriptions.\nOne place.';

  @override
  String get onb1Body =>
      'Track what you pay for Netflix, Spotify, iCloud and everything else — with one clear monthly total.';

  @override
  String get onb2Title => 'Never miss\na renewal.';

  @override
  String get onb2Body =>
      'Get a reminder before every charge. Subtrack works fully offline — reminders fire even without internet.';

  @override
  String get onb3Title => 'Your data\nstays yours.';

  @override
  String get onb3Body =>
      'No account. No cloud. No tracking. The app doesn\'t even have internet access.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get Started';

  @override
  String notifTitleToday(String name) {
    return '$name renews today';
  }

  @override
  String notifTitleUpcoming(String name) {
    return '$name renews soon';
  }

  @override
  String notifBodyToday(String price) {
    return '$price will be charged today.';
  }

  @override
  String notifBodyUpcoming(String price, int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$price in $_temp0 — $date.';
  }

  @override
  String get trialSwitch => 'Free trial';

  @override
  String get trialSwitchSubtitle =>
      'Track the trial and get warned before the first charge';

  @override
  String get trialEndDateLabel => 'Trial ends (first charge)';

  @override
  String get trialBadge => 'Trial';

  @override
  String notifTrialTitle(String name) {
    return '$name: trial ending!';
  }

  @override
  String notifTrialBody(String price, String date) {
    return 'You\'ll be charged $price on $date. Cancel now if you don\'t want to continue.';
  }

  @override
  String get priceIncreaseTitle => 'Price increase';

  @override
  String priceIncreaseBody(String name, String monthly, String yearly) {
    return '$name went up by $monthly/month — that\'s $yearly more per year.';
  }

  @override
  String get savedSinceTitle => 'Money you\'ve saved';

  @override
  String get savedCaption => 'since pausing or cancelling subscriptions';

  @override
  String savedSinceDate(String date) {
    return 'since $date';
  }

  @override
  String get securitySection => 'SECURITY';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSubtitle => 'Require a PIN to open the app';

  @override
  String get unlockReason => 'Unlock Subtrack';

  @override
  String get appLockUnsupported =>
      'No fingerprint or face is set up on this device';

  @override
  String get changePin => 'Change PIN';

  @override
  String get changePinSubtitle => 'Update your 4-digit PIN';

  @override
  String get biometricUnlock => 'Fingerprint unlock';

  @override
  String get biometricUnlockSubtitle =>
      'Use fingerprint or face as a shortcut for the PIN';

  @override
  String get pinCreateTitle => 'Create a PIN';

  @override
  String get pinCreateSubtitle => 'You\'ll use this to open the app';

  @override
  String get pinConfirmTitle => 'Confirm your PIN';

  @override
  String get pinConfirmSubtitle => 'Enter it again';

  @override
  String get pinEnterTitle => 'Enter your PIN';

  @override
  String get pinEnterSubtitle => 'Enter your 4-digit PIN';

  @override
  String get pinWrong => 'Wrong PIN, try again';

  @override
  String pinTooManyAttempts(String time) {
    return 'Too many wrong attempts. Try again in $time.';
  }

  @override
  String get pinUseBiometric => 'Unlock with biometrics';

  @override
  String get pinDeleteDigit => 'Delete last digit';

  @override
  String pinDigitsEntered(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String get pinMismatch => 'PINs didn\'t match, try again';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get ok => 'OK';

  @override
  String get retry => 'Retry';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get editPartner => 'Edit partner';

  @override
  String get loadFailed => 'Could not load your data. Please try again.';

  @override
  String get genericError => 'Something went wrong';
}
