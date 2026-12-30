// ignore_for_file: text_direction_code_point_in_literal, text_direction_code_point_in_comment
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Subtrack'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @totalMonthlySpend.
  ///
  /// In en, this message translates to:
  /// **'TOTAL MONTHLY SPEND'**
  String get totalMonthlySpend;

  /// No description provided for @totalYearlySpend.
  ///
  /// In en, this message translates to:
  /// **'TOTAL YEARLY SPEND'**
  String get totalYearlySpend;

  /// No description provided for @approxTotalsHint.
  ///
  /// In en, this message translates to:
  /// **'Includes amounts converted with your manual exchange rates'**
  String get approxTotalsHint;

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by Category'**
  String get spendingByCategory;

  /// No description provided for @upcomingRenewals.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Renewals'**
  String get upcomingRenewals;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @categoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get categoryEntertainment;

  /// No description provided for @categoryMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryMusic;

  /// No description provided for @categorySoftware.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get categorySoftware;

  /// No description provided for @categoryCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud Storage'**
  String get categoryCloud;

  /// No description provided for @categoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get categoryUtilities;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health & Fitness'**
  String get categoryHealth;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @activeSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Active Subscriptions'**
  String get activeSubscriptions;

  /// No description provided for @searchCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Search currencies...'**
  String get searchCurrencies;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search subscriptions...'**
  String get searchHint;

  /// No description provided for @subscriptionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No subscriptions} =1{1 Total} other{{count} Total}}'**
  String subscriptionCount(int count);

  /// No description provided for @emptyListTitle.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet'**
  String get emptyListTitle;

  /// No description provided for @emptyListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first subscription and never miss a renewal again.'**
  String get emptyListSubtitle;

  /// No description provided for @addSubscriptionCta.
  ///
  /// In en, this message translates to:
  /// **'Add subscription'**
  String get addSubscriptionCta;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches your search'**
  String get searchNoResults;

  /// No description provided for @filterAndSort.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get filterAndSort;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get filterPaused;

  /// No description provided for @filterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get filterArchived;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortByName;

  /// No description provided for @sortByPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get sortByPrice;

  /// No description provided for @sortByRenewal.
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get sortByRenewal;

  /// No description provided for @nextOn.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextOn(String date);

  /// No description provided for @cycleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get cycleWeekly;

  /// No description provided for @cycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get cycleMonthly;

  /// No description provided for @cycleQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get cycleQuarterly;

  /// No description provided for @cycleYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get cycleYearly;

  /// No description provided for @cycleCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get cycleCustom;

  /// No description provided for @cycleEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'Every {days} days'**
  String cycleEveryNDays(int days);

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get perMonth;

  /// No description provided for @perYear.
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get perYear;

  /// No description provided for @addSubscription.
  ///
  /// In en, this message translates to:
  /// **'Add Subscription'**
  String get addSubscription;

  /// No description provided for @editSubscription.
  ///
  /// In en, this message translates to:
  /// **'Edit Subscription'**
  String get editSubscription;

  /// No description provided for @serviceName.
  ///
  /// In en, this message translates to:
  /// **'Service Name'**
  String get serviceName;

  /// No description provided for @serviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Netflix, Spotify'**
  String get serviceNameHint;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @billingCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing Cycle'**
  String get billingCycle;

  /// No description provided for @firstBillingDate.
  ///
  /// In en, this message translates to:
  /// **'First Billing Date'**
  String get firstBillingDate;

  /// No description provided for @customDays.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (days)'**
  String get customDays;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @paymentMethodHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Visa •••• 4242'**
  String get paymentMethodHint;

  /// No description provided for @textTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String textTooLong(int max);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Add any details or links...'**
  String get notesHint;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorIndicator.
  ///
  /// In en, this message translates to:
  /// **'Color Indicator'**
  String get colorIndicator;

  /// No description provided for @iconSection.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get iconSection;

  /// No description provided for @emojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get emojiLabel;

  /// No description provided for @photoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoLabel;

  /// No description provided for @removeLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLabel;

  /// No description provided for @pickEmojiTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick an emoji'**
  String get pickEmojiTitle;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That image is too large (max 12 MB)'**
  String get imageTooLarge;

  /// No description provided for @saveSubscription.
  ///
  /// In en, this message translates to:
  /// **'Save Subscription'**
  String get saveSubscription;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a service name'**
  String get nameRequired;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get amountInvalid;

  /// No description provided for @customDaysInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter days between 1 and 999'**
  String get customDaysInvalid;

  /// No description provided for @dateRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick the first billing date'**
  String get dateRequired;

  /// No description provided for @freeLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Free plan is limited to {limit} active subscriptions'**
  String freeLimitReached(int limit);

  /// No description provided for @priceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price History'**
  String get priceHistory;

  /// No description provided for @lastNMonths.
  ///
  /// In en, this message translates to:
  /// **'Last {months} months'**
  String lastNMonths(int months);

  /// No description provided for @subscriptionDetails.
  ///
  /// In en, this message translates to:
  /// **'Subscription Details'**
  String get subscriptionDetails;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @nextBilling.
  ///
  /// In en, this message translates to:
  /// **'Next Billing'**
  String get nextBilling;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @reminderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Reminder Notifications'**
  String get reminderNotifications;

  /// No description provided for @reminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before billing} other{{days} days before billing}}'**
  String reminderDaysBefore(int days);

  /// No description provided for @sameDayReminder.
  ///
  /// In en, this message translates to:
  /// **'On billing day'**
  String get sameDayReminder;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Subscription'**
  String get editAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete subscription?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its full history will be removed. This cannot be undone.'**
  String deleteConfirmBody(String name);

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeAction;

  /// No description provided for @archiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveAction;

  /// No description provided for @unarchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get unarchiveAction;

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get markPaid;

  /// No description provided for @markSkipped.
  ///
  /// In en, this message translates to:
  /// **'Mark skipped'**
  String get markSkipped;

  /// No description provided for @renewalRecorded.
  ///
  /// In en, this message translates to:
  /// **'Renewal recorded'**
  String get renewalRecorded;

  /// No description provided for @historySection.
  ///
  /// In en, this message translates to:
  /// **'Renewal History'**
  String get historySection;

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// No description provided for @skippedLabel.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skippedLabel;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No renewals recorded yet'**
  String get noHistoryYet;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Renewal Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarNoRenewals.
  ///
  /// In en, this message translates to:
  /// **'No renewals on this day'**
  String get calendarNoRenewals;

  /// No description provided for @spendingInsights.
  ///
  /// In en, this message translates to:
  /// **'Spending Insights'**
  String get spendingInsights;

  /// No description provided for @averageMonthlySpend.
  ///
  /// In en, this message translates to:
  /// **'Average Monthly Spend'**
  String get averageMonthlySpend;

  /// No description provided for @perMonthShort.
  ///
  /// In en, this message translates to:
  /// **'/ mo'**
  String get perMonthShort;

  /// No description provided for @vsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent} from last month'**
  String vsLastMonth(String percent);

  /// No description provided for @spendingTrends.
  ///
  /// In en, this message translates to:
  /// **'Spending Trends'**
  String get spendingTrends;

  /// No description provided for @categoryAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Category Analysis'**
  String get categoryAnalysis;

  /// No description provided for @savingsOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Savings Opportunity'**
  String get savingsOpportunity;

  /// No description provided for @savingsBody.
  ///
  /// In en, this message translates to:
  /// **'You have {count} overlapping services in {category}. Consolidating could save you {amount}/mo.'**
  String savingsBody(int count, String category, String amount);

  /// No description provided for @reviewSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Review Subscriptions'**
  String get reviewSubscriptions;

  /// No description provided for @forecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String forecastTitle(int days);

  /// No description provided for @forecastBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No renewals due} =1{1 renewal due} other{{count} renewals due}}'**
  String forecastBody(int count);

  /// No description provided for @advancedInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced insights'**
  String get advancedInsightsTitle;

  /// No description provided for @advancedInsightsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock spending trends over time, category breakdowns with percentages, and a finder for overlapping services you can cut.'**
  String get advancedInsightsLockedBody;

  /// No description provided for @unlockPremiumCta.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get unlockPremiumCta;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'APPEARANCE'**
  String get appearanceSection;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @financeSection.
  ///
  /// In en, this message translates to:
  /// **'FINANCE'**
  String get financeSection;

  /// No description provided for @defaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Default Currency'**
  String get defaultCurrency;

  /// No description provided for @currencyChangeWarning.
  ///
  /// In en, this message translates to:
  /// **'Changing currency clears manual exchange rates and turns off your current budget.'**
  String get currencyChangeWarning;

  /// No description provided for @privateReminder.
  ///
  /// In en, this message translates to:
  /// **'Open Subtrack for details.'**
  String get privateReminder;

  /// No description provided for @exchangeRates.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rates'**
  String get exchangeRates;

  /// No description provided for @exchangeRatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'All your subscriptions are in {currency}. A subscription in another currency will show here so you can set its rate.'**
  String exchangeRatesEmpty(String currency);

  /// No description provided for @exchangeRatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manual rates for combining currencies'**
  String get exchangeRatesSubtitle;

  /// No description provided for @exchangeRateHint.
  ///
  /// In en, this message translates to:
  /// **'1 {code} ='**
  String exchangeRateHint(String code);

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @budgetOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get budgetOff;

  /// No description provided for @budgetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Get warned when your monthly subscriptions go over this amount.'**
  String get budgetDialogBody;

  /// No description provided for @budgetTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get budgetTurnOff;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left this month'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over budget by {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'NOTIFICATIONS'**
  String get notificationsSection;

  /// No description provided for @defaultReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Default reminder time'**
  String get defaultReminderTime;

  /// No description provided for @reminderTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Reminder time of day'**
  String get reminderTimeOfDay;

  /// No description provided for @customReminderCta.
  ///
  /// In en, this message translates to:
  /// **'Custom days'**
  String get customReminderCta;

  /// No description provided for @customReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom reminder'**
  String get customReminderTitle;

  /// No description provided for @customReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Days before billing (1-{max})'**
  String customReminderLabel(int max);

  /// No description provided for @monthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary'**
  String get monthlySummary;

  /// No description provided for @monthlySummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A monthly estimate based on your active subscriptions'**
  String get monthlySummarySubtitle;

  /// No description provided for @notifSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated monthly cost'**
  String get notifSummaryTitle;

  /// No description provided for @notifSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Your subscriptions cost about {amount} a month.'**
  String notifSummaryBody(String amount);

  /// No description provided for @notifPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled — reminders won\'t fire'**
  String get notifPermissionOff;

  /// No description provided for @notifPermissionCta.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get notifPermissionCta;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'DATA'**
  String get dataSection;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share as JSON, CSV or PDF'**
  String get exportDataSubtitle;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON backup'**
  String get exportJson;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @importDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup file'**
  String get importDataSubtitle;

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Importing replaces your subscriptions and settings. A different display currency clears manual exchange rates.'**
  String get importConfirmBody;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get importDone;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Export shared'**
  String get exportDone;

  /// No description provided for @importInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid Subtrack backup'**
  String get importInvalid;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get languageSection;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @langSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get langSystem;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get langArabic;

  /// No description provided for @premiumSection.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get premiumSection;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Subtrack Premium'**
  String get premiumTitle;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium active — thank you!'**
  String get premiumActive;

  /// No description provided for @premiumPitch.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. No subscription.'**
  String get premiumPitch;

  /// No description provided for @premiumFeatUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited subscriptions'**
  String get premiumFeatUnlimited;

  /// No description provided for @premiumFeatBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget & alerts'**
  String get premiumFeatBudget;

  /// No description provided for @premiumFeatInsights.
  ///
  /// In en, this message translates to:
  /// **'Advanced spending insights'**
  String get premiumFeatInsights;

  /// No description provided for @premiumFeatReminders.
  ///
  /// In en, this message translates to:
  /// **'Custom reminder days & time'**
  String get premiumFeatReminders;

  /// No description provided for @premiumFeatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV & PDF export'**
  String get premiumFeatCsv;

  /// No description provided for @premiumFeatIcons.
  ///
  /// In en, this message translates to:
  /// **'Custom icons'**
  String get premiumFeatIcons;

  /// No description provided for @buyPremiumFor.
  ///
  /// In en, this message translates to:
  /// **'Upgrade for {price}'**
  String buyPremiumFor(String price);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again.'**
  String get purchaseFailed;

  /// No description provided for @restoreNothing.
  ///
  /// In en, this message translates to:
  /// **'No previous purchase found on this Google account.'**
  String get restoreNothing;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach Google Play. Try again later.'**
  String get restoreFailed;

  /// No description provided for @purchaseWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still pending. Premium unlocks once Google Play confirms it.'**
  String get purchaseWaiting;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Purchase pending...'**
  String get purchasePending;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play is not available on this device'**
  String get storeUnavailable;

  /// No description provided for @premiumLocked.
  ///
  /// In en, this message translates to:
  /// **'Premium feature'**
  String get premiumLocked;

  /// No description provided for @partnersSection.
  ///
  /// In en, this message translates to:
  /// **'Cost Splitting'**
  String get partnersSection;

  /// No description provided for @partnersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Friends who share this subscription'**
  String get partnersSubtitle;

  /// No description provided for @addPartner.
  ///
  /// In en, this message translates to:
  /// **'Add partner'**
  String get addPartner;

  /// No description provided for @partnerName.
  ///
  /// In en, this message translates to:
  /// **'Partner name'**
  String get partnerName;

  /// No description provided for @partnerShare.
  ///
  /// In en, this message translates to:
  /// **'Their share per cycle'**
  String get partnerShare;

  /// No description provided for @partnerNotPaid.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get partnerNotPaid;

  /// No description provided for @partnerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a partner name'**
  String get partnerNameRequired;

  /// No description provided for @partnerOwesYou.
  ///
  /// In en, this message translates to:
  /// **'Partners owe you {amount}'**
  String partnerOwesYou(String amount);

  /// No description provided for @partnerUnpaidCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unpaid share} other{{count} unpaid shares}}'**
  String partnerUnpaidCount(int count);

  /// No description provided for @partnerOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {name}'**
  String partnerOptions(String name);

  /// No description provided for @partnerStatus.
  ///
  /// In en, this message translates to:
  /// **'{name}: {status}'**
  String partnerStatus(String name, String status);

  /// No description provided for @removePartner.
  ///
  /// In en, this message translates to:
  /// **'Remove partner'**
  String get removePartner;

  /// No description provided for @totalPaidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Total paid so far'**
  String get totalPaidSoFar;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export the file'**
  String get exportFailed;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF report'**
  String get exportPdf;

  /// No description provided for @pdfPremiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly summary you can print or share'**
  String get pdfPremiumSubtitle;

  /// No description provided for @pdfReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Report'**
  String get pdfReportTitle;

  /// No description provided for @pdfGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Generated on {date}'**
  String pdfGeneratedOn(String date);

  /// No description provided for @pdfMonthlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Monthly total'**
  String get pdfMonthlyTotal;

  /// No description provided for @pdfYearlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Yearly total'**
  String get pdfYearlyTotal;

  /// No description provided for @pdfActiveCount.
  ///
  /// In en, this message translates to:
  /// **'Active subscriptions'**
  String get pdfActiveCount;

  /// No description provided for @pdfByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get pdfByCategory;

  /// No description provided for @pdfSubsTable.
  ///
  /// In en, this message translates to:
  /// **'Your subscriptions'**
  String get pdfSubsTable;

  /// No description provided for @pdfColService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get pdfColService;

  /// No description provided for @pdfColPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get pdfColPrice;

  /// No description provided for @pdfColCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get pdfColCycle;

  /// No description provided for @pdfColNext.
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get pdfColNext;

  /// No description provided for @pdfNext30.
  ///
  /// In en, this message translates to:
  /// **'Charges in the next 30 days'**
  String get pdfNext30;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get aboutSection;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get aboutContact;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedToClipboard;

  /// No description provided for @onb1Title.
  ///
  /// In en, this message translates to:
  /// **'All subscriptions.\nOne place.'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In en, this message translates to:
  /// **'Track what you pay for Netflix, Spotify, iCloud and everything else — with one clear monthly total.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In en, this message translates to:
  /// **'Never miss\na renewal.'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder before every charge. Subtrack works fully offline — reminders fire even without internet.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In en, this message translates to:
  /// **'Your data\nstays yours.'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In en, this message translates to:
  /// **'No account. No cloud. No tracking. The app doesn\'t even have internet access.'**
  String get onb3Body;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @notifTitleToday.
  ///
  /// In en, this message translates to:
  /// **'{name} renews today'**
  String notifTitleToday(String name);

  /// No description provided for @notifTitleUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{name} renews soon'**
  String notifTitleUpcoming(String name);

  /// No description provided for @notifBodyToday.
  ///
  /// In en, this message translates to:
  /// **'{price} will be charged today.'**
  String notifBodyToday(String price);

  /// No description provided for @notifBodyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'{price} in {days, plural, =1{1 day} other{{days} days}} — {date}.'**
  String notifBodyUpcoming(String price, int days, String date);

  /// No description provided for @trialSwitch.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get trialSwitch;

  /// No description provided for @trialSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track the trial and get warned before the first charge'**
  String get trialSwitchSubtitle;

  /// No description provided for @trialEndDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Trial ends (first charge)'**
  String get trialEndDateLabel;

  /// No description provided for @trialBadge.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get trialBadge;

  /// No description provided for @notifTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: trial ending!'**
  String notifTrialTitle(String name);

  /// No description provided for @notifTrialBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be charged {price} on {date}. Cancel now if you don\'t want to continue.'**
  String notifTrialBody(String price, String date);

  /// No description provided for @priceIncreaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Price increase'**
  String get priceIncreaseTitle;

  /// No description provided for @priceIncreaseBody.
  ///
  /// In en, this message translates to:
  /// **'{name} went up by {monthly}/month — that\'s {yearly} more per year.'**
  String priceIncreaseBody(String name, String monthly, String yearly);

  /// No description provided for @savedSinceTitle.
  ///
  /// In en, this message translates to:
  /// **'Money you\'ve saved'**
  String get savedSinceTitle;

  /// No description provided for @savedCaption.
  ///
  /// In en, this message translates to:
  /// **'since pausing or cancelling subscriptions'**
  String get savedCaption;

  /// No description provided for @savedSinceDate.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String savedSinceDate(String date);

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'SECURITY'**
  String get securitySection;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require a PIN to open the app'**
  String get appLockSubtitle;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Subtrack'**
  String get unlockReason;

  /// No description provided for @appLockUnsupported.
  ///
  /// In en, this message translates to:
  /// **'No fingerprint or face is set up on this device'**
  String get appLockUnsupported;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @changePinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update your 4-digit PIN'**
  String get changePinSubtitle;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock'**
  String get biometricUnlock;

  /// No description provided for @biometricUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face as a shortcut for the PIN'**
  String get biometricUnlockSubtitle;

  /// No description provided for @pinCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a PIN'**
  String get pinCreateTitle;

  /// No description provided for @pinCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ll use this to open the app'**
  String get pinCreateSubtitle;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get pinConfirmTitle;

  /// No description provided for @pinConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter it again'**
  String get pinConfirmSubtitle;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinEnterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your 4-digit PIN'**
  String get pinEnterSubtitle;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN, try again'**
  String get pinWrong;

  /// No description provided for @pinTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Try again in {time}.'**
  String pinTooManyAttempts(String time);

  /// No description provided for @pinUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get pinUseBiometric;

  /// No description provided for @pinDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pinDeleteDigit;

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String pinDigitsEntered(int count, int total);

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs didn\'t match, try again'**
  String get pinMismatch;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed'**
  String get pinChanged;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChanges;

  /// No description provided for @editPartner.
  ///
  /// In en, this message translates to:
  /// **'Edit partner'**
  String get editPartner;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your data. Please try again.'**
  String get loadFailed;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericError;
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
