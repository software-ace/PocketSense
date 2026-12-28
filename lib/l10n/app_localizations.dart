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
/// import 'l10n/app_localizations.dart';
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
  /// **'Pocket Sense'**
  String get appTitle;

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

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newItem;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in {version}'**
  String whatsNewTitle(String version);

  /// No description provided for @whatsNewFeatures.
  ///
  /// In en, this message translates to:
  /// **'New features'**
  String get whatsNewFeatures;

  /// No description provided for @whatsNewImprovements.
  ///
  /// In en, this message translates to:
  /// **'Enhancements'**
  String get whatsNewImprovements;

  /// No description provided for @whatsNewChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get whatsNewChanges;

  /// No description provided for @whatsNewFixes.
  ///
  /// In en, this message translates to:
  /// **'Fixes'**
  String get whatsNewFixes;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @categoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Category (optional)'**
  String get categoryOptional;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @merchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get merchant;

  /// No description provided for @merchantOptional.
  ///
  /// In en, this message translates to:
  /// **'Merchant (optional)'**
  String get merchantOptional;

  /// No description provided for @merchantSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search or create merchants…'**
  String get merchantSearchHint;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Any extra details…'**
  String get notesHint;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @transactionFallback.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionFallback;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Delete failed: {error}'**
  String deleteFailed(String error);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed: {error}'**
  String saveFailed(String error);

  /// No description provided for @deleteNamedTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteNamedTitle(String name);

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get couldNotLoad;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get navActivity;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get navRecurring;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your data'**
  String get startupErrorTitle;

  /// No description provided for @keyringUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The system keyring is unavailable ({detail}). Pocket Sense keeps its encryption key there. On Linux, make sure a Secret Service provider such as GNOME Keyring or KWallet is running and unlocked.'**
  String keyringUnavailable(String detail);

  /// No description provided for @keystoreUnavailableAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android\'s keystore, which holds Pocket Sense\'s encryption key, didn\'t respond ({detail}). Nothing was deleted. Try again, or restart your phone if it keeps happening.'**
  String keystoreUnavailableAndroid(String detail);

  /// No description provided for @dbKeyLost.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted, but its key is no longer in the system keyring, so it can\'t be opened. You can erase it and start over.'**
  String get dbKeyLost;

  /// No description provided for @eraseAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase all data?'**
  String get eraseAllTitle;

  /// No description provided for @eraseAllBody.
  ///
  /// In en, this message translates to:
  /// **'Everything stored in Pocket Sense on this device is deleted. This cannot be undone. Synced devices keep their data, and stop syncing with this one.'**
  String get eraseAllBody;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @eraseAndStartOver.
  ///
  /// In en, this message translates to:
  /// **'Erase and start over'**
  String get eraseAndStartOver;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catDining.
  ///
  /// In en, this message translates to:
  /// **'Dining Out'**
  String get catDining;

  /// No description provided for @catCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get catCoffee;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get catHousing;

  /// No description provided for @catUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get catUtilities;

  /// No description provided for @catEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catEntertainment;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get catSubscriptions;

  /// No description provided for @catOtherExpense.
  ///
  /// In en, this message translates to:
  /// **'Other Expense'**
  String get catOtherExpense;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get catFreelance;

  /// No description provided for @catOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other Income'**
  String get catOtherIncome;

  /// No description provided for @catLoansPaid.
  ///
  /// In en, this message translates to:
  /// **'Loans Paid'**
  String get catLoansPaid;

  /// No description provided for @catLoansReceived.
  ///
  /// In en, this message translates to:
  /// **'Loans Received'**
  String get catLoansReceived;

  /// No description provided for @statIncomeMonth.
  ///
  /// In en, this message translates to:
  /// **'Income (mo)'**
  String get statIncomeMonth;

  /// No description provided for @statSpentMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent (mo)'**
  String get statSpentMonth;

  /// No description provided for @statNetMonth.
  ///
  /// In en, this message translates to:
  /// **'Net (mo)'**
  String get statNetMonth;

  /// No description provided for @statYearTotal.
  ///
  /// In en, this message translates to:
  /// **'Spent this year'**
  String get statYearTotal;

  /// No description provided for @chartDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Spending (30d)'**
  String get chartDaily;

  /// No description provided for @chartByCategory.
  ///
  /// In en, this message translates to:
  /// **'By Category'**
  String get chartByCategory;

  /// No description provided for @chartByMerchant.
  ///
  /// In en, this message translates to:
  /// **'By Merchant'**
  String get chartByMerchant;

  /// No description provided for @noMerchant.
  ///
  /// In en, this message translates to:
  /// **'No merchant'**
  String get noMerchant;

  /// No description provided for @otherMerchants.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherMerchants;

  /// No description provided for @chartMonthly.
  ///
  /// In en, this message translates to:
  /// **'Income vs Spending (6 months)'**
  String get chartMonthly;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @pickMonth.
  ///
  /// In en, this message translates to:
  /// **'Pick month'**
  String get pickMonth;

  /// No description provided for @chartMonthTotals.
  ///
  /// In en, this message translates to:
  /// **'Monthly Income vs Spending'**
  String get chartMonthTotals;

  /// No description provided for @chartPace.
  ///
  /// In en, this message translates to:
  /// **'This Month vs Last Month'**
  String get chartPace;

  /// No description provided for @chartWeekday.
  ///
  /// In en, this message translates to:
  /// **'By Weekday (12-week daily average)'**
  String get chartWeekday;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get homePage;

  /// No description provided for @homePageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what Home shows, and in what order'**
  String get homePageSubtitle;

  /// No description provided for @homePageHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a row by its handle to move it. Switch off what you don\'t need on Home.'**
  String get homePageHint;

  /// No description provided for @homeTotals.
  ///
  /// In en, this message translates to:
  /// **'Totals (this month and year)'**
  String get homeTotals;

  /// No description provided for @homeLoansOff.
  ///
  /// In en, this message translates to:
  /// **'Switching it off hides Loans; your loans are kept'**
  String get homeLoansOff;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactionsYet;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpensesYet;

  /// No description provided for @addByVoice.
  ///
  /// In en, this message translates to:
  /// **'Add by voice'**
  String get addByVoice;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Search transactions…'**
  String get searchTransactions;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search…'**
  String get search;

  /// No description provided for @noTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to record your first entry.'**
  String get noTransactionsHint;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noMatchingTransactions;

  /// No description provided for @noMatchingTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'Try other words, or clear a filter.'**
  String get noMatchingTransactionsHint;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get deleteTransactionTitle;

  /// No description provided for @addFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add: {error}'**
  String addFailed(String error);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update: {error}'**
  String updateFailed(String error);

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransaction;

  /// No description provided for @newTransaction.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get newTransaction;

  /// No description provided for @checkAndSave.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get checkAndSave;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String dateToday(String date);

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday · {date}'**
  String dateYesterday(String date);

  /// No description provided for @enterPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'{decimals, plural, =0{Enter a whole amount above zero.} =1{Enter an amount above zero, with at most 1 decimal.} other{Enter an amount above zero, with at most {decimals} decimals.}}'**
  String enterPositiveAmount(int decimals);

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get enterAmount;

  /// No description provided for @expressionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid expression.'**
  String get expressionInvalid;

  /// No description provided for @divideByZero.
  ///
  /// In en, this message translates to:
  /// **'Cannot divide by zero.'**
  String get divideByZero;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter a description'**
  String get enterDescription;

  /// No description provided for @enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterName;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @activeBudgets.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No active budgets} =1{1 active budget} other{{count} active budgets}}'**
  String activeBudgets(int count);

  /// No description provided for @newBudget.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get newBudget;

  /// No description provided for @editBudget.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get editBudget;

  /// No description provided for @noBudgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets set'**
  String get noBudgets;

  /// No description provided for @noBudgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Set a weekly or monthly limit on one or more categories to track spending.'**
  String get noBudgetsHint;

  /// No description provided for @deleteBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete budget for \"{category}\"?'**
  String deleteBudgetTitle(String category);

  /// No description provided for @deleteBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove the spending limit. Existing transactions are unaffected.'**
  String get deleteBudgetBody;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week · {range}'**
  String periodThisWeek(String range);

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month · {month}'**
  String periodThisMonth(String month);

  /// No description provided for @overBudgetBy.
  ///
  /// In en, this message translates to:
  /// **'Over budget by {amount}'**
  String overBudgetBy(String amount);

  /// No description provided for @amountRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} remaining'**
  String amountRemaining(String amount);

  /// No description provided for @weeklyLimit.
  ///
  /// In en, this message translates to:
  /// **'Weekly limit'**
  String get weeklyLimit;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @freqBiweekly.
  ///
  /// In en, this message translates to:
  /// **'Bi-weekly'**
  String get freqBiweekly;

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get freqQuarterly;

  /// No description provided for @freqYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get freqYearly;

  /// No description provided for @recurringCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recurring items} =1{1 recurring item} other{{count} recurring items}}'**
  String recurringCount(int count);

  /// No description provided for @newRecurring.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get newRecurring;

  /// No description provided for @noRecurring.
  ///
  /// In en, this message translates to:
  /// **'No recurring items'**
  String get noRecurring;

  /// No description provided for @noRecurringHint.
  ///
  /// In en, this message translates to:
  /// **'Add salary, rent, subscriptions, and bills to see what is coming up.'**
  String get noRecurringHint;

  /// No description provided for @postedAsTransaction.
  ///
  /// In en, this message translates to:
  /// **'Posted \"{name}\" as a transaction'**
  String postedAsTransaction(String name);

  /// No description provided for @postFailed.
  ///
  /// In en, this message translates to:
  /// **'Post failed: {error}'**
  String postFailed(String error);

  /// No description provided for @deleteRecurringBody.
  ///
  /// In en, this message translates to:
  /// **'This recurring item will be removed. This cannot be undone.'**
  String get deleteRecurringBody;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @nextDue.
  ///
  /// In en, this message translates to:
  /// **'Next Due'**
  String get nextDue;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @overdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Overdue by 1 day} other{Overdue by {days} days}}'**
  String overdueDays(int days);

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Due in 1 day} other{Due in {days} days}}'**
  String dueInDays(int days);

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @postAsTransaction.
  ///
  /// In en, this message translates to:
  /// **'Post as transaction'**
  String get postAsTransaction;

  /// No description provided for @postAsTransactionHint.
  ///
  /// In en, this message translates to:
  /// **'Records it in Activity today, in place of its next due date'**
  String get postAsTransactionHint;

  /// No description provided for @recurringSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (recurring)'**
  String recurringSuffix(String name);

  /// No description provided for @newRecurringItem.
  ///
  /// In en, this message translates to:
  /// **'New recurring item'**
  String get newRecurringItem;

  /// No description provided for @editRecurringItem.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring item'**
  String get editRecurringItem;

  /// No description provided for @firstDueDate.
  ///
  /// In en, this message translates to:
  /// **'First due date'**
  String get firstDueDate;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @showingInList.
  ///
  /// In en, this message translates to:
  /// **'Showing in list'**
  String get showingInList;

  /// No description provided for @hiddenFromList.
  ///
  /// In en, this message translates to:
  /// **'Hidden from list'**
  String get hiddenFromList;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @categoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Income and expense categories'**
  String get categoriesSubtitle;

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Transactions tagged with this category will become uncategorized. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.'**
  String get deleteCategoryBody;

  /// No description provided for @categoriesShown.
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} categories'**
  String categoriesShown(int shown, int total);

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get noCategories;

  /// No description provided for @noExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'No expense categories'**
  String get noExpenseCategories;

  /// No description provided for @noIncomeCategories.
  ///
  /// In en, this message translates to:
  /// **'No income categories'**
  String get noIncomeCategories;

  /// No description provided for @noCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Create one to start tagging transactions.'**
  String get noCategoriesHint;

  /// No description provided for @merchants.
  ///
  /// In en, this message translates to:
  /// **'Merchants'**
  String get merchants;

  /// No description provided for @merchantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Names you transact with'**
  String get merchantsSubtitle;

  /// No description provided for @merchantsShown.
  ///
  /// In en, this message translates to:
  /// **'{count} merchants'**
  String merchantsShown(int count);

  /// No description provided for @newMerchant.
  ///
  /// In en, this message translates to:
  /// **'New merchant'**
  String get newMerchant;

  /// No description provided for @editMerchant.
  ///
  /// In en, this message translates to:
  /// **'Edit merchant'**
  String get editMerchant;

  /// No description provided for @noMerchants.
  ///
  /// In en, this message translates to:
  /// **'No merchants yet'**
  String get noMerchants;

  /// No description provided for @noMerchantsHint.
  ///
  /// In en, this message translates to:
  /// **'Create one and it will show up in the transaction form\'s suggestions.'**
  String get noMerchantsHint;

  /// No description provided for @deleteMerchantBody.
  ///
  /// In en, this message translates to:
  /// **'This only removes the merchant from the list. Past transactions keep their name.'**
  String get deleteMerchantBody;

  /// No description provided for @merchantNotFound.
  ///
  /// In en, this message translates to:
  /// **'Merchant not found. Create it?'**
  String get merchantNotFound;

  /// No description provided for @createMerchant.
  ///
  /// In en, this message translates to:
  /// **'Create it'**
  String get createMerchant;

  /// No description provided for @duplicateMerchant.
  ///
  /// In en, this message translates to:
  /// **'This merchant already exists'**
  String get duplicateMerchant;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGeneral;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeName.
  ///
  /// In en, this message translates to:
  /// **'{theme, select, system{System default} light{Light} dark{Dark} black{Black (AMOLED)} other{{theme}}}'**
  String themeName(String theme);

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, JOD{Jordanian dinar} SAR{Saudi riyal} AED{UAE dirham} KWD{Kuwaiti dinar} QAR{Qatari riyal} BHD{Bahraini dinar} OMR{Omani rial} EGP{Egyptian pound} IQD{Iraqi dinar} LBP{Lebanese pound} SYP{Syrian pound} MAD{Moroccan dirham} DZD{Algerian dinar} TND{Tunisian dinar} LYD{Libyan dinar} YER{Yemeni rial} SDG{Sudanese pound} USD{US dollar} EUR{Euro} GBP{British pound} TRY{Turkish lira} INR{Indian rupee} PKR{Pakistani rupee} CAD{Canadian dollar} AUD{Australian dollar} CHF{Swiss franc} JPY{Japanese yen} CNY{Chinese yuan} SEK{Swedish krona} HKD{Hong Kong dollar} IDR{Indonesian rupiah} MRU{Mauritanian ouguiya} DJF{Djiboutian franc} SOS{Somali shilling} KMF{Comorian franc} SGD{Singapore dollar} KRW{South Korean won} NOK{Norwegian krone} NZD{New Zealand dollar} MXN{Mexican peso} TWD{New Taiwan dollar} ZAR{South African rand} BRL{Brazilian real} DKK{Danish krone} PLN{Polish złoty} THB{Thai baht} CZK{Czech koruna} HUF{Hungarian forint} CLP{Chilean peso} PHP{Philippine peso} MYR{Malaysian ringgit} RON{Romanian leu} RUB{Russian ruble} COP{Colombian peso} PEN{Peruvian sol} ARS{Argentine peso} BGN{Bulgarian lev} NGN{Nigerian naira} ISK{Icelandic króna} VND{Vietnamese dong} BDT{Bangladeshi taka} UAH{Ukrainian hryvnia} KES{Kenyan shilling} RSD{Serbian dinar} ALL{Albanian lek} BAM{Bosnia-Herzegovina convertible mark} MKD{Macedonian denar} MDL{Moldovan leu} BYN{Belarusian ruble} LKR{Sri Lankan rupee} NPR{Nepalese rupee} MVR{Maldivian rufiyaa} AFN{Afghan afghani} MMK{Myanmar kyat} KHR{Cambodian riel} LAK{Lao kip} MNT{Mongolian tögrög} BND{Brunei dollar} MOP{Macanese pataca} KZT{Kazakhstani tenge} UZS{Uzbekistani som} KGS{Kyrgyzstani som} TJS{Tajikistani somoni} AZN{Azerbaijani manat} GEL{Georgian lari} AMD{Armenian dram} ETB{Ethiopian birr} UGX{Ugandan shilling} TZS{Tanzanian shilling} RWF{Rwandan franc} GHS{Ghanaian cedi} XOF{West African CFA franc} XAF{Central African CFA franc} ZMW{Zambian kwacha} MUR{Mauritian rupee} DOP{Dominican peso} GTQ{Guatemalan quetzal} CRC{Costa Rican colón} UYU{Uruguayan peso} BOB{Bolivian boliviano} other{{code}}}'**
  String currencyName(String code);

  /// No description provided for @noCurrencyMatches.
  ///
  /// In en, this message translates to:
  /// **'No currency matches'**
  String get noCurrencyMatches;

  /// No description provided for @currencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts aren\'t converted: 12.5 stays 12.5 in the new currency.'**
  String get currencyChangeNote;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @voiceDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading speech model…'**
  String get voiceDownloading;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get voiceListening;

  /// No description provided for @voiceStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get voiceStarting;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice entry'**
  String get voiceTitle;

  /// No description provided for @voiceDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'One-time download, about {mb} MB. After this, voice entry works offline.'**
  String voiceDownloadNote(int mb);

  /// No description provided for @voiceHint.
  ///
  /// In en, this message translates to:
  /// **'Try: \"Spent 3.5 on lunch at Reem\"\n\"Received 500 from Acme yesterday\"'**
  String get voiceHint;

  /// No description provided for @voiceDidntCatch.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that. Tap the mic and try again.'**
  String get voiceDidntCatch;

  /// No description provided for @voiceMicPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is off. Allow it in Settings → Apps → Pocket Sense.'**
  String get voiceMicPermissionOff;

  /// No description provided for @voiceNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition needs a connection on this phone, or an offline English speech pack.'**
  String get voiceNeedsConnection;

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed ({detail}).'**
  String voiceFailed(String detail);

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition isn\'t available on this phone.'**
  String get voiceUnavailable;

  /// No description provided for @voiceModelDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the speech model. Check your connection and try again.'**
  String get voiceModelDownloadFailed;

  /// No description provided for @voiceCouldntStart.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition couldn\'t start ({detail}).'**
  String voiceCouldntStart(String detail);

  /// No description provided for @voiceNeedsParecord.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open the microphone: voice entry needs parecord (from PulseAudio, or PipeWire\'s pulse tools).'**
  String get voiceNeedsParecord;

  /// No description provided for @voiceMicOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the microphone ({detail}).'**
  String voiceMicOpenFailed(String detail);

  /// No description provided for @voiceMicStopped.
  ///
  /// In en, this message translates to:
  /// **'The microphone stopped ({detail}).'**
  String voiceMicStopped(String detail);

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save everything to a file'**
  String get exportDataSubtitle;

  /// No description provided for @encryptBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt this backup?'**
  String get encryptBackupTitle;

  /// No description provided for @encryptBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Recommended. Without a password, anyone who gets the file can read everything in it.'**
  String get encryptBackupBody;

  /// No description provided for @encryptAction.
  ///
  /// In en, this message translates to:
  /// **'Encrypt'**
  String get encryptAction;

  /// No description provided for @dontEncryptAction.
  ///
  /// In en, this message translates to:
  /// **'Don\'t encrypt'**
  String get dontEncryptAction;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get importData;

  /// No description provided for @importDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replace everything with a backup file'**
  String get importDataSubtitle;

  /// No description provided for @importTransactions.
  ///
  /// In en, this message translates to:
  /// **'Import Transactions'**
  String get importTransactions;

  /// No description provided for @importTransactionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add entries from a CSV file'**
  String get importTransactionsSubtitle;

  /// No description provided for @exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get exportTransactions;

  /// No description provided for @exportTransactionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save all entries as a CSV file for a spreadsheet, and transfers between accounts if you choose.'**
  String get exportTransactionsSubtitle;

  /// No description provided for @importCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCsv;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @csvSaved.
  ///
  /// In en, this message translates to:
  /// **'CSV file saved.'**
  String get csvSaved;

  /// No description provided for @csvCantImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing was imported'**
  String get csvCantImportTitle;

  /// No description provided for @csvMissingColumns.
  ///
  /// In en, this message translates to:
  /// **'The first row needs these columns: {columns}.'**
  String csvMissingColumns(String columns);

  /// No description provided for @csvLayoutHint.
  ///
  /// In en, this message translates to:
  /// **'Export a file first to see the layout: columns {columns}, dates like 2026-11-08, type income or expense, amounts like 12.5.'**
  String csvLayoutHint(String columns);

  /// No description provided for @csvNotUtf8.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t UTF-8 text. In Excel, save it as \"CSV UTF-8\".'**
  String get csvNotUtf8;

  /// No description provided for @csvRowsFound.
  ///
  /// In en, this message translates to:
  /// **'rows found'**
  String get csvRowsFound;

  /// No description provided for @csvWillImport.
  ///
  /// In en, this message translates to:
  /// **'will import'**
  String get csvWillImport;

  /// No description provided for @csvDuplicate.
  ///
  /// In en, this message translates to:
  /// **'duplicate'**
  String get csvDuplicate;

  /// No description provided for @csvRejected.
  ///
  /// In en, this message translates to:
  /// **'rejected'**
  String get csvRejected;

  /// No description provided for @csvPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you import. Categories are matched by name; a category you don\'t have leaves the entry uncategorized. Tap a number to see just those rows.'**
  String get csvPreviewNote;

  /// No description provided for @csvColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get csvColDate;

  /// No description provided for @csvColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get csvColAmount;

  /// No description provided for @csvColDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get csvColDetails;

  /// No description provided for @csvColStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get csvColStatus;

  /// No description provided for @csvNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get csvNew;

  /// No description provided for @csvDuplicateTag.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get csvDuplicateTag;

  /// No description provided for @csvRejectedTag.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get csvRejectedTag;

  /// No description provided for @csvProblemDate.
  ///
  /// In en, this message translates to:
  /// **'The date must look like 2026-11-08.'**
  String get csvProblemDate;

  /// No description provided for @csvProblemType.
  ///
  /// In en, this message translates to:
  /// **'The type must be income, expense or transfer.'**
  String get csvProblemType;

  /// No description provided for @csvProblemNoAmount.
  ///
  /// In en, this message translates to:
  /// **'No amount in the amount column.'**
  String get csvProblemNoAmount;

  /// No description provided for @csvProblemAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount must be a number above 0.'**
  String get csvProblemAmount;

  /// No description provided for @csvProblemDecimalComma.
  ///
  /// In en, this message translates to:
  /// **'Use a decimal point: 12.5, not 12,5.'**
  String get csvProblemDecimalComma;

  /// No description provided for @csvLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'File layout'**
  String get csvLayoutTitle;

  /// No description provided for @csvRuleDate.
  ///
  /// In en, this message translates to:
  /// **'date: year-month-day, like 2026-11-08.'**
  String get csvRuleDate;

  /// No description provided for @csvRuleType.
  ///
  /// In en, this message translates to:
  /// **'type: income, expense or transfer.'**
  String get csvRuleType;

  /// No description provided for @csvRuleAmount.
  ///
  /// In en, this message translates to:
  /// **'amount: above 0, with a decimal point (12.75). Commas only separate thousands (1,250). No minus sign: the type says whether it is spending.'**
  String get csvRuleAmount;

  /// No description provided for @csvRuleOptional.
  ///
  /// In en, this message translates to:
  /// **'category, merchant and account can be empty: an empty or unknown account means your default one. Columns can be in any order, and others are ignored.'**
  String get csvRuleOptional;

  /// No description provided for @csvExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get csvExample;

  /// No description provided for @csvNoRowsHere.
  ///
  /// In en, this message translates to:
  /// **'No rows here.'**
  String get csvNoRowsHere;

  /// No description provided for @csvImportN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1 transaction} other{Import {count} transactions}}'**
  String csvImportN(int count);

  /// No description provided for @importCategories.
  ///
  /// In en, this message translates to:
  /// **'Import Categories'**
  String get importCategories;

  /// No description provided for @importMerchants.
  ///
  /// In en, this message translates to:
  /// **'Import Merchants'**
  String get importMerchants;

  /// No description provided for @csvImportCategoriesN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1 category} other{Import {count} categories}}'**
  String csvImportCategoriesN(int count);

  /// No description provided for @csvImportMerchantsN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1 merchant} other{Import {count} merchants}}'**
  String csvImportMerchantsN(int count);

  /// No description provided for @csvPreviewNoteNames.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you import. Names you already have, in any letter case, are skipped. Tap a number to see just those rows.'**
  String get csvPreviewNoteNames;

  /// No description provided for @csvColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csvColName;

  /// No description provided for @csvColType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get csvColType;

  /// No description provided for @csvColColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get csvColColor;

  /// No description provided for @csvProblemName.
  ///
  /// In en, this message translates to:
  /// **'The name is empty.'**
  String get csvProblemName;

  /// No description provided for @csvProblemColor.
  ///
  /// In en, this message translates to:
  /// **'The color must look like #4f46e5.'**
  String get csvProblemColor;

  /// No description provided for @csvRuleName.
  ///
  /// In en, this message translates to:
  /// **'name: the category, one per row.'**
  String get csvRuleName;

  /// No description provided for @csvRuleColor.
  ///
  /// In en, this message translates to:
  /// **'color: optional, like #4f46e5. Without one, the category is gray.'**
  String get csvRuleColor;

  /// No description provided for @csvRuleMerchant.
  ///
  /// In en, this message translates to:
  /// **'name: the merchant, one per row. Names with spaces stay whole.'**
  String get csvRuleMerchant;

  /// No description provided for @csvSumCategoriesAdded.
  ///
  /// In en, this message translates to:
  /// **'Categories added'**
  String get csvSumCategoriesAdded;

  /// No description provided for @csvSumMerchantsAdded.
  ///
  /// In en, this message translates to:
  /// **'Merchants added'**
  String get csvSumMerchantsAdded;

  /// No description provided for @csvSumAlreadyThere.
  ///
  /// In en, this message translates to:
  /// **'Already in your list'**
  String get csvSumAlreadyThere;

  /// No description provided for @csvImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get csvImporting;

  /// No description provided for @csvImportingDetail.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row. Duplicates and rejected rows are skipped.} other{{count} rows. Duplicates and rejected rows are skipped.}}'**
  String csvImportingDetail(int count);

  /// No description provided for @csvImportComplete.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get csvImportComplete;

  /// No description provided for @csvImportCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your entries are saved and encrypted like everything else in Pocket Sense.'**
  String get csvImportCompleteBody;

  /// No description provided for @csvSumAdded.
  ///
  /// In en, this message translates to:
  /// **'Transactions added'**
  String get csvSumAdded;

  /// No description provided for @csvSumDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Skipped as duplicate'**
  String get csvSumDuplicates;

  /// No description provided for @csvSumRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected rows'**
  String get csvSumRejected;

  /// No description provided for @csvSumCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories matched'**
  String get csvSumCategories;

  /// No description provided for @csvSumMerchants.
  ///
  /// In en, this message translates to:
  /// **'New merchants saved'**
  String get csvSumMerchants;

  /// No description provided for @csvSumUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Rows without a category'**
  String get csvSumUncategorized;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get exportDone;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get importConfirmTitle;

  /// No description provided for @importConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything currently in Pocket Sense is replaced by the backup. This cannot be undone.'**
  String get importConfirmBody;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Restored 1 record.} other{Restored {count} records.}}'**
  String importDone(int count);

  /// No description provided for @backupNotJson.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t valid JSON, so nothing was changed.'**
  String get backupNotJson;

  /// No description provided for @backupNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Pocket Sense backup, so nothing was changed.'**
  String get backupNotABackup;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer version of Pocket Sense. Update the app, then try again.'**
  String get backupTooNew;

  /// No description provided for @backupWrongCurrency.
  ///
  /// In en, this message translates to:
  /// **'This backup uses a currency Pocket Sense doesn\'t support ({currency}), so nothing was changed.'**
  String backupWrongCurrency(String currency);

  /// No description provided for @backupBadData.
  ///
  /// In en, this message translates to:
  /// **'The backup contains invalid data, so nothing was changed. ({detail})'**
  String backupBadData(String detail);

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the file: {error}'**
  String backupReadFailed(String error);

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @backupPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypts your backup files'**
  String get backupPasswordSubtitle;

  /// No description provided for @chooseBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup password'**
  String get chooseBackupPassword;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'Backups are encrypted with this password. Pocket Sense remembers it on this device, but you\'ll need it to restore a backup anywhere else. If you forget it, your backups can\'t be opened.'**
  String get backupPasswordWarning;

  /// No description provided for @backupPasswordChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Backups you\'ve already made keep the password they were made with.'**
  String get backupPasswordChangeNote;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @repeatPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPasswordLabel;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters'**
  String passwordTooShort(int min);

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @backupPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup password saved.'**
  String get backupPasswordSaved;

  /// No description provided for @encryptedBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'This backup is encrypted'**
  String get encryptedBackupTitle;

  /// No description provided for @encryptedBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the password it was made with.'**
  String get encryptedBackupBody;

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or the file is damaged. Nothing was changed.'**
  String get backupWrongPassword;

  /// No description provided for @preparingBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypting your backup…'**
  String get preparingBackup;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get autoBackup;

  /// No description provided for @autoBackupOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get autoBackupOff;

  /// No description provided for @autoBackupOn.
  ///
  /// In en, this message translates to:
  /// **'Daily, to {folder}'**
  String autoBackupOn(String folder);

  /// No description provided for @autoBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String autoBackupLast(String date);

  /// No description provided for @autoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Last automatic backup failed: {error}'**
  String autoBackupFailed(String error);

  /// No description provided for @autoBackupFolderUnusable.
  ///
  /// In en, this message translates to:
  /// **'Pocket Sense can\'t write to that folder. On Android, pick one inside Documents or Download.'**
  String get autoBackupFolderUnusable;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN when opening Pocket Sense'**
  String get appLockSubtitle;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face'**
  String get useBiometrics;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @hideAmountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show ••• for every amount until you tap the eye'**
  String get hideAmountsSubtitle;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @privateScreen.
  ///
  /// In en, this message translates to:
  /// **'Private screen'**
  String get privateScreen;

  /// No description provided for @privateScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide Pocket Sense in recent apps, and block screenshots and screen recording'**
  String get privateScreenSubtitle;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get enterCurrentPin;

  /// No description provided for @chooseNewPin.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN (4–6 digits)'**
  String get chooseNewPin;

  /// No description provided for @confirmNewPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get confirmNewPin;

  /// No description provided for @pinsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs don\'t match. Try again.'**
  String get pinsDontMatch;

  /// No description provided for @pinSet.
  ///
  /// In en, this message translates to:
  /// **'App lock is on.'**
  String get pinSet;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed.'**
  String get pinChanged;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =0{Wrong PIN.} =1{Wrong PIN. 1 try left before a wait.} other{Wrong PIN. {remaining} tries left before a wait.}}'**
  String wrongPin(int remaining);

  /// No description provided for @tooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Too many wrong PINs. Try again in 1 second.} other{Too many wrong PINs. Try again in {seconds} seconds.}}'**
  String tooManyAttempts(int seconds);

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @forgotPinBody.
  ///
  /// In en, this message translates to:
  /// **'Your PIN can\'t be recovered. The only way back in is to erase all data on this device and start over. If you have a backup file, you can import it afterwards.'**
  String get forgotPinBody;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pocket Sense'**
  String get biometricReason;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get biometricUnlock;

  /// No description provided for @deleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get deleteDigit;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStep(int step, int total);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pocket Sense'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your finances stay on this device, encrypted. Nothing is uploaded anywhere.'**
  String get welcomeBody;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get startFresh;

  /// No description provided for @startFreshSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Begin with empty data and starter categories'**
  String get startFreshSubtitle;

  /// No description provided for @importBackupOption.
  ///
  /// In en, this message translates to:
  /// **'Import a backup'**
  String get importBackupOption;

  /// No description provided for @importBackupOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore your data from a Pocket Sense backup file'**
  String get importBackupOptionSubtitle;

  /// No description provided for @backupLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can import or export any time in Settings → Backup.'**
  String get backupLaterHint;

  /// No description provided for @secureTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your data'**
  String get secureTitle;

  /// No description provided for @secureBody.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN so only you can open Pocket Sense.'**
  String get secureBody;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get setPin;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @securityLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in Settings → Security.'**
  String get securityLaterHint;

  /// No description provided for @biometricOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or face?'**
  String get biometricOfferTitle;

  /// No description provided for @biometricOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Use your fingerprint or face instead of typing the PIN. The PIN always works too.'**
  String get biometricOfferBody;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @sponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor Pocket Sense'**
  String get sponsor;

  /// No description provided for @sponsorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support its development on GitHub Sponsors'**
  String get sponsorSubtitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'A private, offline personal finance tracker. Your data stays encrypted on your device.'**
  String get aboutDescription;

  /// No description provided for @aboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 software-ace\nFree software under the GNU GPL v3 or later.'**
  String get aboutLegalese;

  /// No description provided for @syncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSection;

  /// No description provided for @syncToggle.
  ///
  /// In en, this message translates to:
  /// **'Sync with your other devices'**
  String get syncToggle;

  /// No description provided for @syncToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keeps Pocket Sense the same on your devices over your own Wi-Fi. Nothing goes through the internet.'**
  String get syncToggleSubtitle;

  /// No description provided for @syncDeviceName.
  ///
  /// In en, this message translates to:
  /// **'This device\'s name'**
  String get syncDeviceName;

  /// No description provided for @syncDeviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your other devices see this device by this name'**
  String get syncDeviceNameHint;

  /// No description provided for @syncPairDevice.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get syncPairDevice;

  /// No description provided for @syncPairDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open this on both devices, on the same Wi-Fi'**
  String get syncPairDeviceSubtitle;

  /// No description provided for @syncVisibleAs.
  ///
  /// In en, this message translates to:
  /// **'Other devices see this one as {name}'**
  String syncVisibleAs(String name);

  /// No description provided for @syncPairHelp.
  ///
  /// In en, this message translates to:
  /// **'Open Settings → Sync → Pair a device on your other device too, then tap it below.'**
  String get syncPairHelp;

  /// No description provided for @syncLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for devices…'**
  String get syncLooking;

  /// No description provided for @syncNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet? Check that:\n• both devices are on the same Wi-Fi (guest networks often block this)\n• this screen is open on both\n• on Linux, the firewall allows port 47823 (TCP and UDP)'**
  String get syncNotFoundHint;

  /// No description provided for @syncPairedTag.
  ///
  /// In en, this message translates to:
  /// **'Paired'**
  String get syncPairedTag;

  /// No description provided for @syncConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get syncConnecting;

  /// No description provided for @syncCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the code'**
  String get syncCodeTitle;

  /// No description provided for @syncCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure {name} shows the same code:'**
  String syncCodeBody(String name);

  /// No description provided for @syncIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to pair'**
  String syncIncomingTitle(String name);

  /// No description provided for @syncCodesMatch.
  ///
  /// In en, this message translates to:
  /// **'Codes match'**
  String get syncCodesMatch;

  /// No description provided for @syncCodesDiffer.
  ///
  /// In en, this message translates to:
  /// **'They don\'t match'**
  String get syncCodesDiffer;

  /// No description provided for @syncWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to confirm…'**
  String syncWaitingFor(String name);

  /// No description provided for @syncPairedWith.
  ///
  /// In en, this message translates to:
  /// **'Paired with {name}'**
  String syncPairedWith(String name);

  /// No description provided for @syncFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Both devices have data'**
  String get syncFirstTitle;

  /// No description provided for @syncFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Combine the two, or replace what\'s on this device with {name}\'s data?'**
  String syncFirstBody(String name);

  /// No description provided for @syncCombine.
  ///
  /// In en, this message translates to:
  /// **'Combine'**
  String get syncCombine;

  /// No description provided for @syncReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace this device\'s'**
  String get syncReplace;

  /// No description provided for @syncReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace this device\'s data?'**
  String get syncReplaceTitle;

  /// No description provided for @syncReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'Everything on this device is erased and replaced with {name}\'s data. This cannot be undone, so you may want to export a backup first.'**
  String syncReplaceBody(String name);

  /// No description provided for @syncReplaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get syncReplaceAction;

  /// No description provided for @syncErrUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach that device. Is Pocket Sense open on it, on the same Wi-Fi?'**
  String get syncErrUnreachable;

  /// No description provided for @syncErrDeclined.
  ///
  /// In en, this message translates to:
  /// **'Pairing was declined, or took too long.'**
  String get syncErrDeclined;

  /// No description provided for @syncErrBusy.
  ///
  /// In en, this message translates to:
  /// **'That device is pairing with another one. Try again in a moment.'**
  String get syncErrBusy;

  /// No description provided for @syncErrVersion.
  ///
  /// In en, this message translates to:
  /// **'Update Pocket Sense on both devices to the same version.'**
  String get syncErrVersion;

  /// No description provided for @syncErrCurrency.
  ///
  /// In en, this message translates to:
  /// **'The other device uses {currency}. Choose the same currency on both, in Settings → General.'**
  String syncErrCurrency(String currency);

  /// No description provided for @syncErrCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing cancelled.'**
  String get syncErrCode;

  /// No description provided for @syncErrFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t pair: {detail}'**
  String syncErrFailed(String detail);

  /// No description provided for @syncStateSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced {when}'**
  String syncStateSynced(String when);

  /// No description provided for @syncStateNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncStateNever;

  /// No description provided for @syncStateSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncStateSyncing;

  /// No description provided for @syncStateUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Not found on this network'**
  String get syncStateUnreachable;

  /// No description provided for @syncStateNeedsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update Pocket Sense on both devices to the same version'**
  String get syncStateNeedsUpdate;

  /// No description provided for @syncStateOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'Uses another currency: choose the same one on both devices'**
  String get syncStateOtherCurrency;

  /// No description provided for @syncStateNotPaired.
  ///
  /// In en, this message translates to:
  /// **'That device no longer pairs with this one. Unpair it here, then pair again.'**
  String get syncStateNotPaired;

  /// No description provided for @syncStateFailed.
  ///
  /// In en, this message translates to:
  /// **'The last sync failed'**
  String get syncStateFailed;

  /// No description provided for @syncLastSeen.
  ///
  /// In en, this message translates to:
  /// **'{state} · last synced {when}'**
  String syncLastSeen(String state, String when);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get syncUnpair;

  /// No description provided for @syncUnpairTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpair {name}?'**
  String syncUnpairTitle(String name);

  /// No description provided for @syncUnpairBody.
  ///
  /// In en, this message translates to:
  /// **'The data stays on both devices. They just stop sharing changes.'**
  String get syncUnpairBody;

  /// No description provided for @syncArrived.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}} from {name}'**
  String syncArrived(int count, String name);

  /// No description provided for @importConfirmSynced.
  ///
  /// In en, this message translates to:
  /// **'Your synced devices get the same data at their next sync.'**
  String get importConfirmSynced;

  /// No description provided for @syncStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start sync: {detail}'**
  String syncStartFailed(String detail);

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @owedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get owedToYou;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @owesYou.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get owesYou;

  /// No description provided for @loanEven.
  ///
  /// In en, this message translates to:
  /// **'Even'**
  String get loanEven;

  /// No description provided for @loansUnsettled.
  ///
  /// In en, this message translates to:
  /// **'Unsettled'**
  String get loansUnsettled;

  /// No description provided for @loansSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get loansSettled;

  /// No description provided for @newLoan.
  ///
  /// In en, this message translates to:
  /// **'New loan'**
  String get newLoan;

  /// No description provided for @editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get editLoan;

  /// No description provided for @loanTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loanTitle;

  /// No description provided for @iLent.
  ///
  /// In en, this message translates to:
  /// **'I lent'**
  String get iLent;

  /// No description provided for @iBorrowed.
  ///
  /// In en, this message translates to:
  /// **'I borrowed'**
  String get iBorrowed;

  /// No description provided for @loanPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get loanPerson;

  /// No description provided for @enterPerson.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterPerson;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get dueDateOptional;

  /// No description provided for @clearDueDate.
  ///
  /// In en, this message translates to:
  /// **'Clear due date'**
  String get clearDueDate;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @overdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue · due {date}'**
  String overdueSince(String date);

  /// No description provided for @lentOn.
  ///
  /// In en, this message translates to:
  /// **'You lent · {date}'**
  String lentOn(String date);

  /// No description provided for @borrowedOn.
  ///
  /// In en, this message translates to:
  /// **'You borrowed · {date}'**
  String borrowedOn(String date);

  /// No description provided for @youLentPerson.
  ///
  /// In en, this message translates to:
  /// **'You lent {name}'**
  String youLentPerson(String name);

  /// No description provided for @youBorrowedFrom.
  ///
  /// In en, this message translates to:
  /// **'You borrowed from {name}'**
  String youBorrowedFrom(String name);

  /// No description provided for @amountRepaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} repaid'**
  String amountRepaid(String amount);

  /// No description provided for @amountLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeft(String amount);

  /// No description provided for @repayments.
  ///
  /// In en, this message translates to:
  /// **'Repayments'**
  String get repayments;

  /// No description provided for @noRepaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No repayments yet'**
  String get noRepaymentsYet;

  /// No description provided for @recordRepayment.
  ///
  /// In en, this message translates to:
  /// **'Record repayment'**
  String get recordRepayment;

  /// No description provided for @settleLoan.
  ///
  /// In en, this message translates to:
  /// **'Settle'**
  String get settleLoan;

  /// No description provided for @settleLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Settle this loan?'**
  String get settleLoanTitle;

  /// No description provided for @settleLentBody.
  ///
  /// In en, this message translates to:
  /// **'This records that {person} paid back the remaining {amount} today, adds it to Activity, and closes the loan.'**
  String settleLentBody(String person, String amount);

  /// No description provided for @settleBorrowedBody.
  ///
  /// In en, this message translates to:
  /// **'This records that you paid {person} the remaining {amount} today, adds it to Activity, and closes the loan.'**
  String settleBorrowedBody(String person, String amount);

  /// No description provided for @repayUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String repayUpTo(String amount);

  /// No description provided for @amountAtMost.
  ///
  /// In en, this message translates to:
  /// **'At most {amount}, what\'s left'**
  String amountAtMost(String amount);

  /// No description provided for @amountAtLeastRepaid.
  ///
  /// In en, this message translates to:
  /// **'At least {amount}, already repaid'**
  String amountAtLeastRepaid(String amount);

  /// No description provided for @deleteLoanTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this loan?'**
  String get deleteLoanTitle;

  /// No description provided for @deleteLoanBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{It has no entries in Activity.} =1{Its entry in Activity is deleted too.} other{Its {count} entries in Activity are deleted too.}}'**
  String deleteLoanBody(int count);

  /// No description provided for @noLoansYet.
  ///
  /// In en, this message translates to:
  /// **'No loans yet'**
  String get noLoansYet;

  /// No description provided for @noLoansHint.
  ///
  /// In en, this message translates to:
  /// **'Money you lend or borrow shows here, with what\'s still owed.'**
  String get noLoansHint;

  /// No description provided for @noSettledLoans.
  ///
  /// In en, this message translates to:
  /// **'No settled loans'**
  String get noSettledLoans;

  /// No description provided for @noOpenLoans.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed either way'**
  String get noOpenLoans;

  /// No description provided for @loanPaymentFor.
  ///
  /// In en, this message translates to:
  /// **'Payment for {person}'**
  String loanPaymentFor(String person);

  /// No description provided for @loanPaymentFrom.
  ///
  /// In en, this message translates to:
  /// **'Payment from {person}'**
  String loanPaymentFrom(String person);

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @reminderSameDayDueTime.
  ///
  /// In en, this message translates to:
  /// **'Same day on due time'**
  String get reminderSameDayDueTime;

  /// No description provided for @reminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day before} other{{days} days before}}'**
  String reminderDaysBefore(int days);

  /// No description provided for @reminderWeekBefore.
  ///
  /// In en, this message translates to:
  /// **'1 week before'**
  String get reminderWeekBefore;

  /// No description provided for @dueTime.
  ///
  /// In en, this message translates to:
  /// **'Due time'**
  String get dueTime;

  /// No description provided for @reminderPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Pocket Sense, so reminders won\'t show. Allow them in Android Settings → Apps → Pocket Sense → Notifications.'**
  String get reminderPermissionOff;

  /// No description provided for @reminderBackgroundNote.
  ///
  /// In en, this message translates to:
  /// **'So reminders arrive, allow Pocket Sense to start on its own (Autostart) and to run without battery limits.'**
  String get reminderBackgroundNote;

  /// No description provided for @reminderOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get reminderOpenSettings;

  /// No description provided for @reminderDesktopNote.
  ///
  /// In en, this message translates to:
  /// **'Reminders show while Pocket Sense is open, and any missed ones when you open it.'**
  String get reminderDesktopNote;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get reminderTitle;

  /// No description provided for @reminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannel;

  /// No description provided for @reminderOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reminderOpen;

  /// No description provided for @reminderCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Transaction'**
  String get reminderCreate;

  /// No description provided for @reminderDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get reminderDismiss;

  /// No description provided for @reminderWhen.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{due today} =1{due tomorrow} other{due in {days} days}}'**
  String reminderWhen(int days);

  /// No description provided for @reminderLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String reminderLate(int days);

  /// No description provided for @reminderRecurring.
  ///
  /// In en, this message translates to:
  /// **'Your {name} is {when}. Check Recurring.'**
  String reminderRecurring(String name, String when);

  /// No description provided for @reminderRecurringAmount.
  ///
  /// In en, this message translates to:
  /// **'Your {name} ({amount}) is {when}. Check Recurring.'**
  String reminderRecurringAmount(String name, String amount, String when);

  /// No description provided for @reminderLoan.
  ///
  /// In en, this message translates to:
  /// **'Your loan with {person} is {when}.'**
  String reminderLoan(String person, String when);

  /// No description provided for @reminderLent.
  ///
  /// In en, this message translates to:
  /// **'{person} owes you {amount}, {when}.'**
  String reminderLent(String person, String amount, String when);

  /// No description provided for @reminderBorrowed.
  ///
  /// In en, this message translates to:
  /// **'You owe {person} {amount}, {when}.'**
  String reminderBorrowed(String person, String amount, String when);

  /// No description provided for @reminderAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts in reminders'**
  String get reminderAmounts;

  /// No description provided for @reminderAmountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show amounts in recurring and loan reminder notifications'**
  String get reminderAmountsSubtitle;

  /// No description provided for @widgetAmounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts on widgets'**
  String get widgetAmounts;

  /// No description provided for @widgetAmountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show balances and spending on home-screen widgets. Anyone who sees your home screen sees them.'**
  String get widgetAmountsSubtitle;

  /// No description provided for @widgetSpentOn.
  ///
  /// In en, this message translates to:
  /// **'Spent on {date}'**
  String widgetSpentOn(String date);

  /// No description provided for @widgetChooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose an account'**
  String get widgetChooseAccount;

  /// No description provided for @widgetAmountsHint.
  ///
  /// In en, this message translates to:
  /// **'Show amounts in Settings → Security'**
  String get widgetAmountsHint;

  /// No description provided for @widgetStyle.
  ///
  /// In en, this message translates to:
  /// **'Widget style'**
  String get widgetStyle;

  /// The Receipt widget style's rubber stamp over hidden amounts.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get widgetStamp;

  /// No description provided for @widgetAmountHidden.
  ///
  /// In en, this message translates to:
  /// **'Amount hidden'**
  String get widgetAmountHidden;

  /// No description provided for @widgetStyleName.
  ///
  /// In en, this message translates to:
  /// **'{style, select, leather{Leather wallet} coins{Coin nap} lcd{Pocket LCD} receipt{Receipt} plain{Plain} other{{style}}}'**
  String widgetStyleName(String style);

  /// No description provided for @widgetChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Account for this widget'**
  String get widgetChooseTitle;

  /// No description provided for @cashAccount.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cashAccount;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @accountsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, rename, close or delete your cash, bank, savings, card and e-wallet accounts'**
  String get accountsSubtitle;

  /// No description provided for @accountClosedName.
  ///
  /// In en, this message translates to:
  /// **'{name} (closed)'**
  String accountClosedName(String name);

  /// No description provided for @accountKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, bank{Bank} savings{Savings} card{Card} ewallet{E-Wallet} other{Cash}}'**
  String accountKind(String kind);

  /// No description provided for @accountEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String accountEntries(int count);

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @editTransfer.
  ///
  /// In en, this message translates to:
  /// **'Edit transfer'**
  String get editTransfer;

  /// No description provided for @transferFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFrom;

  /// No description provided for @transferTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferTo;

  /// No description provided for @transferSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap From and To'**
  String get transferSwap;

  /// No description provided for @transferSame.
  ///
  /// In en, this message translates to:
  /// **'Pick two different accounts.'**
  String get transferSame;

  /// No description provided for @transferAfter.
  ///
  /// In en, this message translates to:
  /// **'After this transfer'**
  String get transferAfter;

  /// No description provided for @transferNotIncome.
  ///
  /// In en, this message translates to:
  /// **'Transfers between your accounts aren\'t income or spending: totals, charts and budgets stay the same.'**
  String get transferNotIncome;

  /// No description provided for @transferBelowZero.
  ///
  /// In en, this message translates to:
  /// **'This takes {name} below zero. You can still go ahead.'**
  String transferBelowZero(String name);

  /// No description provided for @transferToAccount.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String transferToAccount(String name);

  /// No description provided for @transferFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String transferFromAccount(String name);

  /// No description provided for @deleteTransfer.
  ///
  /// In en, this message translates to:
  /// **'Delete transfer'**
  String get deleteTransfer;

  /// No description provided for @manageAccounts.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageAccounts;

  /// No description provided for @accountGone.
  ///
  /// In en, this message translates to:
  /// **'This account was deleted.'**
  String get accountGone;

  /// No description provided for @incomeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'In this month'**
  String get incomeThisMonth;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Out this month'**
  String get spentThisMonth;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @openingBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s in it today; it isn\'t counted as income. For a card you owe, start with a minus: -120.'**
  String get openingBalanceHint;

  /// No description provided for @defaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultBadge;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountName;

  /// No description provided for @accountKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get accountKindLabel;

  /// No description provided for @useForNewEntries.
  ///
  /// In en, this message translates to:
  /// **'Use for new entries'**
  String get useForNewEntries;

  /// No description provided for @useForNewEntriesHint.
  ///
  /// In en, this message translates to:
  /// **'To change it, turn it on for another account'**
  String get useForNewEntriesHint;

  /// No description provided for @closedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Closed · {count}'**
  String closedAccounts(int count);

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get reopen;

  /// No description provided for @closedAccountsNote.
  ///
  /// In en, this message translates to:
  /// **'Closed accounts keep their history, so past charts and totals don\'t change. They\'re hidden from Home, the account pickers and Transfer.'**
  String get closedAccountsNote;

  /// No description provided for @lastAccountNote.
  ///
  /// In en, this message translates to:
  /// **'You need at least one open account, so this one stays.'**
  String get lastAccountNote;

  /// No description provided for @closeAccount.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeAccount;

  /// No description provided for @closeAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps its history. Hides it from Home, pickers and Transfer.'**
  String get closeAccountHint;

  /// No description provided for @closeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {name}?'**
  String closeAccountTitle(String name);

  /// No description provided for @closeAccountMoney.
  ///
  /// In en, this message translates to:
  /// **'{name} still holds {amount}. It moves, as a transfer, to:'**
  String closeAccountMoney(String name, String amount);

  /// No description provided for @closeAccountOwes.
  ///
  /// In en, this message translates to:
  /// **'{name} owes {amount}. Pay it off, as a transfer, from:'**
  String closeAccountOwes(String name, String amount);

  /// No description provided for @closeAccountRecurring.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Its recurring item moves there too.} other{Its {count} recurring items move there too.}}'**
  String closeAccountRecurring(int count);

  /// No description provided for @closeAccountKeeps.
  ///
  /// In en, this message translates to:
  /// **'Its entries stay in your history and charts. You can reopen it in Settings → Accounts.'**
  String get closeAccountKeeps;

  /// No description provided for @closeAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAccountConfirm;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteAccountTitle(String name);

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing in it is deleted: its transfers and opening balance move to:} =1{Nothing in it is deleted: its entry, transfers and opening balance move to:} other{Nothing in it is deleted: its {count} entries, transfers and opening balance move to:}}'**
  String deleteAccountBody(int count);

  /// No description provided for @deleteAccountNoUndo.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone, here or on your paired devices. Just stopped using it? Close it instead.'**
  String get deleteAccountNoUndo;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move and delete'**
  String get deleteAccountConfirm;

  /// No description provided for @becomesDefaultIfDefault.
  ///
  /// In en, this message translates to:
  /// **'If this was your default account, {name} becomes the default.'**
  String becomesDefaultIfDefault(String name);

  /// No description provided for @csvSumUnknownAccounts.
  ///
  /// In en, this message translates to:
  /// **'Rows put in your default account (account not found)'**
  String get csvSumUnknownAccounts;

  /// No description provided for @catCirclePayments.
  ///
  /// In en, this message translates to:
  /// **'Circle Payments'**
  String get catCirclePayments;

  /// No description provided for @catCirclePayouts.
  ///
  /// In en, this message translates to:
  /// **'Circle Payouts'**
  String get catCirclePayouts;

  /// No description provided for @circles.
  ///
  /// In en, this message translates to:
  /// **'Savings circles'**
  String get circles;

  /// No description provided for @circleTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings circle'**
  String get circleTitle;

  /// No description provided for @newCircle.
  ///
  /// In en, this message translates to:
  /// **'New circle'**
  String get newCircle;

  /// No description provided for @editCircle.
  ///
  /// In en, this message translates to:
  /// **'Edit circle'**
  String get editCircle;

  /// No description provided for @circleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get circleName;

  /// No description provided for @enterCircleName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get enterCircleName;

  /// No description provided for @circleContribution.
  ///
  /// In en, this message translates to:
  /// **'Payment each round'**
  String get circleContribution;

  /// No description provided for @circleRounds.
  ///
  /// In en, this message translates to:
  /// **'Number of participants'**
  String get circleRounds;

  /// No description provided for @circleYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn (round)'**
  String get circleYourTurn;

  /// No description provided for @circleFirstPayment.
  ///
  /// In en, this message translates to:
  /// **'First payment'**
  String get circleFirstPayment;

  /// No description provided for @circleRoundsRange.
  ///
  /// In en, this message translates to:
  /// **'From 2 to {max}'**
  String circleRoundsRange(int max);

  /// No description provided for @circleTurnRange.
  ///
  /// In en, this message translates to:
  /// **'From 1 to {rounds}'**
  String circleTurnRange(int rounds);

  /// No description provided for @noCirclesYet.
  ///
  /// In en, this message translates to:
  /// **'No savings circles yet'**
  String get noCirclesYet;

  /// No description provided for @noCirclesHint.
  ///
  /// In en, this message translates to:
  /// **'Track the circles you\'re in: what you pay each round, when your turn comes, and where you stand.'**
  String get noCirclesHint;

  /// No description provided for @noActiveCircles.
  ///
  /// In en, this message translates to:
  /// **'No circles in progress'**
  String get noActiveCircles;

  /// No description provided for @noFinishedCircles.
  ///
  /// In en, this message translates to:
  /// **'No finished circles'**
  String get noFinishedCircles;

  /// No description provided for @circlesActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get circlesActive;

  /// No description provided for @circlesFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get circlesFinished;

  /// No description provided for @circlesOweYou.
  ///
  /// In en, this message translates to:
  /// **'Circles owe you'**
  String get circlesOweYou;

  /// No description provided for @youOweCircles.
  ///
  /// In en, this message translates to:
  /// **'You owe circles'**
  String get youOweCircles;

  /// No description provided for @circleOwesYou.
  ///
  /// In en, this message translates to:
  /// **'The circle owes you'**
  String get circleOwesYou;

  /// No description provided for @youOweCircle.
  ///
  /// In en, this message translates to:
  /// **'You owe the circle'**
  String get youOweCircle;

  /// No description provided for @circleRoundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {rounds}'**
  String circleRoundOf(int round, int rounds);

  /// No description provided for @circleTerms.
  ///
  /// In en, this message translates to:
  /// **'{amount} × {rounds} · {frequency}'**
  String circleTerms(String amount, int rounds, String frequency);

  /// No description provided for @circleTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Your turn: {date}'**
  String circleTurnOn(String date);

  /// No description provided for @circlePayoutOf.
  ///
  /// In en, this message translates to:
  /// **'Payout of {amount}'**
  String circlePayoutOf(String amount);

  /// No description provided for @circleUpToTurn.
  ///
  /// In en, this message translates to:
  /// **'You pay up to your turn'**
  String get circleUpToTurn;

  /// No description provided for @circleAfterTurn.
  ///
  /// In en, this message translates to:
  /// **'You pay after your turn'**
  String get circleAfterTurn;

  /// No description provided for @circlePaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid'**
  String circlePaid(String amount);

  /// No description provided for @circleSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get circleSchedule;

  /// No description provided for @recordCirclePayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordCirclePayment;

  /// No description provided for @recordCirclePayout.
  ///
  /// In en, this message translates to:
  /// **'Record payout'**
  String get recordCirclePayout;

  /// No description provided for @circlePayoutReceived.
  ///
  /// In en, this message translates to:
  /// **'Payout received: {amount}'**
  String circlePayoutReceived(String amount);

  /// No description provided for @deleteCircleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this circle?'**
  String get deleteCircleTitle;

  /// No description provided for @circlePaymentTo.
  ///
  /// In en, this message translates to:
  /// **'Payment to {name}'**
  String circlePaymentTo(String name);

  /// No description provided for @circlePayoutFrom.
  ///
  /// In en, this message translates to:
  /// **'Payout from {name}'**
  String circlePayoutFrom(String name);

  /// No description provided for @reminderCircle.
  ///
  /// In en, this message translates to:
  /// **'Your {name} payment is {when}.'**
  String reminderCircle(String name, String when);

  /// No description provided for @reminderCircleAmount.
  ///
  /// In en, this message translates to:
  /// **'Your {name} payment of {amount} is {when}.'**
  String reminderCircleAmount(String name, String amount, String when);

  /// No description provided for @homeCirclesOff.
  ///
  /// In en, this message translates to:
  /// **'Switching it off hides Savings circles; your circles are kept'**
  String get homeCirclesOff;

  /// No description provided for @vaultCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a passphrase'**
  String get vaultCreateTitle;

  /// No description provided for @vaultCreateBody.
  ///
  /// In en, this message translates to:
  /// **'No system keyring (such as GNOME Keyring or KWallet) is running, so Pocket Sense keeps its encryption keys in a file locked with this passphrase. You\'ll type it each time you open the app. If you forget it, your data can\'t be recovered.'**
  String get vaultCreateBody;

  /// No description provided for @vaultUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your passphrase'**
  String get vaultUnlockTitle;

  /// No description provided for @vaultUnlockBody.
  ///
  /// In en, this message translates to:
  /// **'Pocket Sense keeps its encryption keys in a file locked with your passphrase, because no system keyring was running when you set it up.'**
  String get vaultUnlockBody;

  /// No description provided for @vaultPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get vaultPassphrase;

  /// No description provided for @vaultRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get vaultRepeat;

  /// No description provided for @vaultMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passphrases don\'t match'**
  String get vaultMismatch;

  /// No description provided for @vaultWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase'**
  String get vaultWrong;

  /// No description provided for @vaultForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot passphrase?'**
  String get vaultForgot;

  /// No description provided for @vaultForgotBody.
  ///
  /// In en, this message translates to:
  /// **'Without the passphrase your data can\'t be opened. Erase it and start over with a new passphrase? You can still import a backup afterwards.'**
  String get vaultForgotBody;

  /// No description provided for @circleNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Your next payment reminder in: {time}'**
  String circleNextReminder(String time);

  /// No description provided for @countdownDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String countdownDays(int count);

  /// No description provided for @countdownHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String countdownHours(int count);

  /// No description provided for @countdownMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String countdownMinutes(int count);

  /// No description provided for @countdownSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String countdownSeconds(int count);

  /// No description provided for @countdownSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get countdownSeparator;

  /// No description provided for @nextReminderIn.
  ///
  /// In en, this message translates to:
  /// **'Your next reminder in: {time}'**
  String nextReminderIn(String time);

  /// No description provided for @deleteTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this transfer?'**
  String get deleteTransferTitle;

  /// No description provided for @showOlderEntries.
  ///
  /// In en, this message translates to:
  /// **'Show older entries'**
  String get showOlderEntries;

  /// No description provided for @recurringViewItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get recurringViewItems;

  /// The Recurring screen's month view: recurring items, loan due dates and circle rounds.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get recurringViewCalendar;

  /// What's still to be received in the month on screen, from today on.
  ///
  /// In en, this message translates to:
  /// **'Still coming in'**
  String get stillComingIn;

  /// No description provided for @stillGoingOut.
  ///
  /// In en, this message translates to:
  /// **'Still going out'**
  String get stillGoingOut;

  /// No description provided for @calendarOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get calendarOverdue;

  /// No description provided for @calendarOverdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Overdue · 1 item} other{Overdue · {count} items}}'**
  String calendarOverdueCount(int count);

  /// No description provided for @calendarPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get calendarPaid;

  /// No description provided for @calendarReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get calendarReceived;

  /// No description provided for @calendarNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due this day'**
  String get calendarNothingDue;

  /// Read by screen readers after a calendar day's date.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{nothing due} =1{1 item due} other{{count} items due}}'**
  String calendarDayItems(int count);

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String calendarToday(String date);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// The app's look: the same five styles as the home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'App style'**
  String get appStyle;

  /// No description provided for @themeOnlyPlain.
  ///
  /// In en, this message translates to:
  /// **'Light and dark apply to the Plain style'**
  String get themeOnlyPlain;

  /// No description provided for @styleTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a style'**
  String get styleTitle;

  /// No description provided for @styleBody.
  ///
  /// In en, this message translates to:
  /// **'Tap one to see it on this page.'**
  String get styleBody;

  /// No description provided for @styleLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time in Settings → Appearance.'**
  String get styleLaterHint;

  /// No description provided for @parentCategoryOptional.
  ///
  /// In en, this message translates to:
  /// **'Parent category (optional)'**
  String get parentCategoryOptional;

  /// No description provided for @noParentCategory.
  ///
  /// In en, this message translates to:
  /// **'None: a top-level category'**
  String get noParentCategory;

  /// No description provided for @hasSubcategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'It has subcategories, so it can\'t be one.'**
  String get hasSubcategoriesHint;

  /// No description provided for @subcategoryOf.
  ///
  /// In en, this message translates to:
  /// **'In {name}'**
  String subcategoryOf(String name);

  /// No description provided for @allOfCategory.
  ///
  /// In en, this message translates to:
  /// **'All {name}'**
  String allOfCategory(String name);

  /// No description provided for @deleteSubcategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Its transactions and recurring items move to {parent}. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.'**
  String deleteSubcategoryBody(String parent);

  /// No description provided for @deleteParentCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Its subcategories become top-level categories. Transactions tagged with it will become uncategorized. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.'**
  String get deleteParentCategoryBody;

  /// No description provided for @csvProblemParent.
  ///
  /// In en, this message translates to:
  /// **'The parent must be a main category of the same type: one you have, or one this file adds.'**
  String get csvProblemParent;

  /// No description provided for @csvRuleParent.
  ///
  /// In en, this message translates to:
  /// **'parent: optional, the main category this one goes under, by name, of the same type.'**
  String get csvRuleParent;

  /// No description provided for @catFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get catFuel;

  /// No description provided for @catTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get catTaxi;

  /// No description provided for @catParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get catParking;

  /// No description provided for @catCarMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Car Maintenance'**
  String get catCarMaintenance;

  /// No description provided for @catRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get catRent;

  /// No description provided for @catHomeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Home Maintenance'**
  String get catHomeMaintenance;

  /// No description provided for @catElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get catElectricity;

  /// No description provided for @catWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get catWater;

  /// No description provided for @catInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get catInternet;

  /// No description provided for @catPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get catPhone;

  /// No description provided for @catDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get catDoctor;

  /// No description provided for @catPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get catPharmacy;

  /// No description provided for @catClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get catClothes;

  /// No description provided for @catElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get catElectronics;

  /// No description provided for @catBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get catBonus;

  /// No description provided for @csvIncludeTransfers.
  ///
  /// In en, this message translates to:
  /// **'Include transfers between accounts'**
  String get csvIncludeTransfers;

  /// No description provided for @csvIncludeTransfersHint.
  ///
  /// In en, this message translates to:
  /// **'Each one is a transfer row, from account to to_account, so account balances add up in a spreadsheet.'**
  String get csvIncludeTransfersHint;

  /// No description provided for @csvRuleTransfer.
  ///
  /// In en, this message translates to:
  /// **'A transfer moves money from account to to_account: two different accounts you have. category and merchant are ignored, and description is its note.'**
  String get csvRuleTransfer;

  /// No description provided for @csvProblemAccounts.
  ///
  /// In en, this message translates to:
  /// **'A transfer needs two different accounts you have, in account and to_account.'**
  String get csvProblemAccounts;

  /// No description provided for @csvSumTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers added'**
  String get csvSumTransfers;

  /// No description provided for @budgetNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get budgetNameOptional;

  /// No description provided for @budgetAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get budgetAllCategories;

  /// No description provided for @budgetAllCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Ticks every category you have now. Ones you add later aren\'t included.'**
  String get budgetAllCategoriesHint;

  /// No description provided for @chooseCategories.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one category'**
  String get chooseCategories;

  /// A budget over many categories, labelled by the first two: "Food, Transport +3".
  ///
  /// In en, this message translates to:
  /// **'{names} +{count}'**
  String budgetCategoriesMore(String names, int count);

  /// No description provided for @categoryInBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t change the type'**
  String get categoryInBudgetTitle;

  /// No description provided for @categoryInBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re using {category} in the budget \"{budget}\". Remove it from there first.'**
  String categoryInBudgetBody(String category, String budget);

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// A pie legend's last row, for the slices it has no room for. count is "+6", already kept left to right.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String drillMore(String count);

  /// No description provided for @drillEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String drillEntryCount(int count);

  /// No description provided for @drillCategoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String drillCategoryCount(int count);

  /// No description provided for @drillShareOfSpending.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {month}\'s spending'**
  String drillShareOfSpending(int percent, String month);

  /// No description provided for @drillShareOfIncome.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {month}\'s income'**
  String drillShareOfIncome(int percent, String month);

  /// A chip for the entries filed under a category itself, not under one of its subcategories.
  ///
  /// In en, this message translates to:
  /// **'{category}, no subcategory'**
  String drillNoSubcategory(String category);

  /// No description provided for @drillAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get drillAll;

  /// No description provided for @drillMovedTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {category}'**
  String drillMovedTo(String category);

  /// No description provided for @dateRangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateRangeToday;

  /// No description provided for @dateLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get dateLast7Days;

  /// No description provided for @dateThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dateThisMonth;

  /// No description provided for @dateLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get dateLastMonth;

  /// No description provided for @dateLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get dateLast30Days;

  /// No description provided for @dateThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get dateThisYear;

  /// No description provided for @dateCustomRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range…'**
  String get dateCustomRange;

  /// A day's header in Activity: what was spent that day.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String daySpent(String amount);

  /// A day's header in Activity with the Income filter on: what came in that day.
  ///
  /// In en, this message translates to:
  /// **'Received {amount}'**
  String dayReceived(String amount);

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @autoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add automatically'**
  String get autoAdd;

  /// No description provided for @autoAddHint.
  ///
  /// In en, this message translates to:
  /// **'On each due date, at its time, it\'s added to Activity for you. Dates before you turn this on aren\'t.'**
  String get autoAddHint;

  /// No description provided for @autoAddShort.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get autoAddShort;

  /// No description provided for @filledCategoryMerchant.
  ///
  /// In en, this message translates to:
  /// **'Category and merchant from your last “{name}”'**
  String filledCategoryMerchant(String name);

  /// No description provided for @filledCategory.
  ///
  /// In en, this message translates to:
  /// **'Category from your last “{name}”'**
  String filledCategory(String name);

  /// No description provided for @filledMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant from your last “{name}”'**
  String filledMerchant(String name);

  /// No description provided for @clearSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Clear, with what it filled in'**
  String get clearSuggestion;

  /// No description provided for @clearMerchant.
  ///
  /// In en, this message translates to:
  /// **'Clear merchant'**
  String get clearMerchant;

  /// No description provided for @chartBudgetVsSpending.
  ///
  /// In en, this message translates to:
  /// **'Budget vs Spending'**
  String get chartBudgetVsSpending;

  /// No description provided for @budgetsAll.
  ///
  /// In en, this message translates to:
  /// **'All budgets'**
  String get budgetsAll;

  /// No description provided for @budgetChartSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get budgetChartSpent;

  /// No description provided for @budgetChartOver.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get budgetChartOver;

  /// No description provided for @budgetChartLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit that month'**
  String get budgetChartLimit;

  /// No description provided for @seeEntries.
  ///
  /// In en, this message translates to:
  /// **'See entries'**
  String get seeEntries;

  /// No description provided for @budgetMonthSoFar.
  ///
  /// In en, this message translates to:
  /// **'{month}, so far'**
  String budgetMonthSoFar(String month);

  /// No description provided for @budgetSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent}'**
  String budgetSpent(String spent);

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetNoLimit.
  ///
  /// In en, this message translates to:
  /// **'No budget this month'**
  String get budgetNoLimit;

  /// No description provided for @budgetStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} started in {month}.'**
  String budgetStarted(String name, String month);

  /// No description provided for @budgetLimitThen.
  ///
  /// In en, this message translates to:
  /// **'Limit then: {then}. Today: {now}.'**
  String budgetLimitThen(String then, String now);

  /// No description provided for @budgetPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String budgetPerMonth(String amount);

  /// No description provided for @budgetPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} a week'**
  String budgetPerWeek(String amount);

  /// No description provided for @budgetLimitChangeHint.
  ///
  /// In en, this message translates to:
  /// **'The new limit counts from {month}. Earlier months keep {amount}.'**
  String budgetLimitChangeHint(String month, String amount);

  /// No description provided for @budgetOfLimit.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String budgetOfLimit(String amount);

  /// No description provided for @budgetWeeklyPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a week × {days} days'**
  String budgetWeeklyPerDay(String amount, int days);

  /// No description provided for @budgetWeeklyAll.
  ///
  /// In en, this message translates to:
  /// **'Weekly limits count per day of the month.'**
  String get budgetWeeklyAll;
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
