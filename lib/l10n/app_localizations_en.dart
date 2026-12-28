// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pocket Sense';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get tryAgain => 'Try again';

  @override
  String get add => 'Add';

  @override
  String get newItem => 'New';

  @override
  String get more => 'More';

  @override
  String get done => 'Done';

  @override
  String whatsNewTitle(String version) {
    return 'What\'s new in $version';
  }

  @override
  String get whatsNewFeatures => 'New features';

  @override
  String get whatsNewImprovements => 'Enhancements';

  @override
  String get whatsNewChanges => 'Changes';

  @override
  String get whatsNewFixes => 'Fixes';

  @override
  String get all => 'All';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get category => 'Category';

  @override
  String get categoryOptional => 'Category (optional)';

  @override
  String get amount => 'Amount';

  @override
  String get date => 'Date';

  @override
  String get description => 'Description';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get merchant => 'Merchant';

  @override
  String get merchantOptional => 'Merchant (optional)';

  @override
  String get merchantSearchHint => 'Search or create merchants…';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get notesHint => 'Any extra details…';

  @override
  String get type => 'Type';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get transactionFallback => 'Transaction';

  @override
  String deleteFailed(String error) {
    return 'Delete failed: $error';
  }

  @override
  String saveFailed(String error) {
    return 'Save failed: $error';
  }

  @override
  String deleteNamedTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get couldNotLoad => 'Could not load';

  @override
  String get navHome => 'Home';

  @override
  String get navOverview => 'Overview';

  @override
  String get navActivity => 'Activity';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navRecurring => 'Recurring';

  @override
  String get settings => 'Settings';

  @override
  String get startupErrorTitle => 'Couldn\'t open your data';

  @override
  String keyringUnavailable(String detail) {
    return 'The system keyring is unavailable ($detail). Pocket Sense keeps its encryption key there. On Linux, make sure a Secret Service provider such as GNOME Keyring or KWallet is running and unlocked.';
  }

  @override
  String keystoreUnavailableAndroid(String detail) {
    return 'Android\'s keystore, which holds Pocket Sense\'s encryption key, didn\'t respond ($detail). Nothing was deleted. Try again, or restart your phone if it keeps happening.';
  }

  @override
  String get dbKeyLost =>
      'Your data is encrypted, but its key is no longer in the system keyring, so it can\'t be opened. You can erase it and start over.';

  @override
  String get eraseAllTitle => 'Erase all data?';

  @override
  String get eraseAllBody =>
      'Everything stored in Pocket Sense on this device is deleted. This cannot be undone. Synced devices keep their data, and stop syncing with this one.';

  @override
  String get erase => 'Erase';

  @override
  String get eraseAndStartOver => 'Erase and start over';

  @override
  String get catGroceries => 'Groceries';

  @override
  String get catDining => 'Dining Out';

  @override
  String get catCoffee => 'Coffee';

  @override
  String get catTransport => 'Transport';

  @override
  String get catHousing => 'Housing';

  @override
  String get catUtilities => 'Utilities';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catHealth => 'Health';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catOtherExpense => 'Other Expense';

  @override
  String get catSalary => 'Salary';

  @override
  String get catFreelance => 'Freelance';

  @override
  String get catOtherIncome => 'Other Income';

  @override
  String get catLoansPaid => 'Loans Paid';

  @override
  String get catLoansReceived => 'Loans Received';

  @override
  String get statIncomeMonth => 'Income (mo)';

  @override
  String get statSpentMonth => 'Spent (mo)';

  @override
  String get statNetMonth => 'Net (mo)';

  @override
  String get statYearTotal => 'Spent this year';

  @override
  String get chartDaily => 'Daily Spending (30d)';

  @override
  String get chartByCategory => 'By Category';

  @override
  String get chartByMerchant => 'By Merchant';

  @override
  String get noMerchant => 'No merchant';

  @override
  String get otherMerchants => 'Other';

  @override
  String get chartMonthly => 'Income vs Spending (6 months)';

  @override
  String get nextYear => 'Next year';

  @override
  String get previousYear => 'Previous year';

  @override
  String get pickMonth => 'Pick month';

  @override
  String get chartMonthTotals => 'Monthly Income vs Spending';

  @override
  String get chartPace => 'This Month vs Last Month';

  @override
  String get chartWeekday => 'By Weekday (12-week daily average)';

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get homePage => 'Home page';

  @override
  String get homePageSubtitle => 'Choose what Home shows, and in what order';

  @override
  String get homePageHint =>
      'Drag a row by its handle to move it. Switch off what you don\'t need on Home.';

  @override
  String get homeTotals => 'Totals (this month and year)';

  @override
  String get homeLoansOff =>
      'Switching it off hides Loans; your loans are kept';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get noData => 'No data';

  @override
  String get noExpensesYet => 'No expenses yet';

  @override
  String get addByVoice => 'Add by voice';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get searchTransactions => 'Search transactions…';

  @override
  String get search => 'Search…';

  @override
  String get noTransactionsHint => 'Tap Add to record your first entry.';

  @override
  String get noMatchingTransactions => 'Nothing matches';

  @override
  String get noMatchingTransactionsHint =>
      'Try other words, or clear a filter.';

  @override
  String get deleteTransactionTitle => 'Delete transaction?';

  @override
  String addFailed(String error) {
    return 'Failed to add: $error';
  }

  @override
  String updateFailed(String error) {
    return 'Failed to update: $error';
  }

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get checkAndSave => 'Check and save';

  @override
  String dateToday(String date) {
    return 'Today · $date';
  }

  @override
  String dateYesterday(String date) {
    return 'Yesterday · $date';
  }

  @override
  String enterPositiveAmount(int decimals) {
    String _temp0 = intl.Intl.pluralLogic(
      decimals,
      locale: localeName,
      other: 'Enter an amount above zero, with at most $decimals decimals.',
      one: 'Enter an amount above zero, with at most 1 decimal.',
      zero: 'Enter a whole amount above zero.',
    );
    return '$_temp0';
  }

  @override
  String get enterAmount => 'Enter an amount';

  @override
  String get expressionInvalid => 'Invalid expression.';

  @override
  String get divideByZero => 'Cannot divide by zero.';

  @override
  String get enterDescription => 'Enter a description';

  @override
  String get enterName => 'Enter a name';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String activeBudgets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active budgets',
      one: '1 active budget',
      zero: 'No active budgets',
    );
    return '$_temp0';
  }

  @override
  String get newBudget => 'New budget';

  @override
  String get editBudget => 'Edit budget';

  @override
  String get noBudgets => 'No budgets set';

  @override
  String get noBudgetsHint =>
      'Set a weekly or monthly limit on one or more categories to track spending.';

  @override
  String deleteBudgetTitle(String category) {
    return 'Delete budget for \"$category\"?';
  }

  @override
  String get deleteBudgetBody =>
      'This will remove the spending limit. Existing transactions are unaffected.';

  @override
  String periodThisWeek(String range) {
    return 'This week · $range';
  }

  @override
  String periodThisMonth(String month) {
    return 'This month · $month';
  }

  @override
  String overBudgetBy(String amount) {
    return 'Over budget by $amount';
  }

  @override
  String amountRemaining(String amount) {
    return '$amount remaining';
  }

  @override
  String get weeklyLimit => 'Weekly limit';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get freqBiweekly => 'Bi-weekly';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqQuarterly => 'Quarterly';

  @override
  String get freqYearly => 'Yearly';

  @override
  String recurringCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recurring items',
      one: '1 recurring item',
      zero: 'No recurring items',
    );
    return '$_temp0';
  }

  @override
  String get newRecurring => 'New recurring';

  @override
  String get noRecurring => 'No recurring items';

  @override
  String get noRecurringHint =>
      'Add salary, rent, subscriptions, and bills to see what is coming up.';

  @override
  String postedAsTransaction(String name) {
    return 'Posted \"$name\" as a transaction';
  }

  @override
  String postFailed(String error) {
    return 'Post failed: $error';
  }

  @override
  String get deleteRecurringBody =>
      'This recurring item will be removed. This cannot be undone.';

  @override
  String get frequency => 'Frequency';

  @override
  String get nextDue => 'Next Due';

  @override
  String get status => 'Status';

  @override
  String overdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue by $days days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get dueToday => 'Due today';

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get inactive => 'Inactive';

  @override
  String get paused => 'Paused';

  @override
  String get postAsTransaction => 'Post as transaction';

  @override
  String get postAsTransactionHint =>
      'Records it in Activity today, in place of its next due date';

  @override
  String recurringSuffix(String name) {
    return '$name (recurring)';
  }

  @override
  String get newRecurringItem => 'New recurring item';

  @override
  String get editRecurringItem => 'Edit recurring item';

  @override
  String get firstDueDate => 'First due date';

  @override
  String get active => 'Active';

  @override
  String get showingInList => 'Showing in list';

  @override
  String get hiddenFromList => 'Hidden from list';

  @override
  String get categories => 'Categories';

  @override
  String get categoriesSubtitle => 'Income and expense categories';

  @override
  String get deleteCategoryBody =>
      'Transactions tagged with this category will become uncategorized. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.';

  @override
  String categoriesShown(int shown, int total) {
    return '$shown of $total categories';
  }

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get noCategories => 'No categories';

  @override
  String get noExpenseCategories => 'No expense categories';

  @override
  String get noIncomeCategories => 'No income categories';

  @override
  String get noCategoriesHint => 'Create one to start tagging transactions.';

  @override
  String get merchants => 'Merchants';

  @override
  String get merchantsSubtitle => 'Names you transact with';

  @override
  String merchantsShown(int count) {
    return '$count merchants';
  }

  @override
  String get newMerchant => 'New merchant';

  @override
  String get editMerchant => 'Edit merchant';

  @override
  String get noMerchants => 'No merchants yet';

  @override
  String get noMerchantsHint =>
      'Create one and it will show up in the transaction form\'s suggestions.';

  @override
  String get deleteMerchantBody =>
      'This only removes the merchant from the list. Past transactions keep their name.';

  @override
  String get merchantNotFound => 'Merchant not found. Create it?';

  @override
  String get createMerchant => 'Create it';

  @override
  String get duplicateMerchant => 'This merchant already exists';

  @override
  String get name => 'Name';

  @override
  String get color => 'Color';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsGeneral => 'General';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String themeName(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'system': 'System default',
      'light': 'Light',
      'dark': 'Dark',
      'black': 'Black (AMOLED)',
      'other': '$theme',
    });
    return '$_temp0';
  }

  @override
  String get currency => 'Currency';

  @override
  String currencyName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'JOD': 'Jordanian dinar',
      'SAR': 'Saudi riyal',
      'AED': 'UAE dirham',
      'KWD': 'Kuwaiti dinar',
      'QAR': 'Qatari riyal',
      'BHD': 'Bahraini dinar',
      'OMR': 'Omani rial',
      'EGP': 'Egyptian pound',
      'IQD': 'Iraqi dinar',
      'LBP': 'Lebanese pound',
      'SYP': 'Syrian pound',
      'MAD': 'Moroccan dirham',
      'DZD': 'Algerian dinar',
      'TND': 'Tunisian dinar',
      'LYD': 'Libyan dinar',
      'YER': 'Yemeni rial',
      'SDG': 'Sudanese pound',
      'USD': 'US dollar',
      'EUR': 'Euro',
      'GBP': 'British pound',
      'TRY': 'Turkish lira',
      'INR': 'Indian rupee',
      'PKR': 'Pakistani rupee',
      'CAD': 'Canadian dollar',
      'AUD': 'Australian dollar',
      'CHF': 'Swiss franc',
      'JPY': 'Japanese yen',
      'CNY': 'Chinese yuan',
      'SEK': 'Swedish krona',
      'HKD': 'Hong Kong dollar',
      'IDR': 'Indonesian rupiah',
      'MRU': 'Mauritanian ouguiya',
      'DJF': 'Djiboutian franc',
      'SOS': 'Somali shilling',
      'KMF': 'Comorian franc',
      'SGD': 'Singapore dollar',
      'KRW': 'South Korean won',
      'NOK': 'Norwegian krone',
      'NZD': 'New Zealand dollar',
      'MXN': 'Mexican peso',
      'TWD': 'New Taiwan dollar',
      'ZAR': 'South African rand',
      'BRL': 'Brazilian real',
      'DKK': 'Danish krone',
      'PLN': 'Polish złoty',
      'THB': 'Thai baht',
      'CZK': 'Czech koruna',
      'HUF': 'Hungarian forint',
      'CLP': 'Chilean peso',
      'PHP': 'Philippine peso',
      'MYR': 'Malaysian ringgit',
      'RON': 'Romanian leu',
      'RUB': 'Russian ruble',
      'COP': 'Colombian peso',
      'PEN': 'Peruvian sol',
      'ARS': 'Argentine peso',
      'BGN': 'Bulgarian lev',
      'NGN': 'Nigerian naira',
      'ISK': 'Icelandic króna',
      'VND': 'Vietnamese dong',
      'BDT': 'Bangladeshi taka',
      'UAH': 'Ukrainian hryvnia',
      'KES': 'Kenyan shilling',
      'RSD': 'Serbian dinar',
      'ALL': 'Albanian lek',
      'BAM': 'Bosnia-Herzegovina convertible mark',
      'MKD': 'Macedonian denar',
      'MDL': 'Moldovan leu',
      'BYN': 'Belarusian ruble',
      'LKR': 'Sri Lankan rupee',
      'NPR': 'Nepalese rupee',
      'MVR': 'Maldivian rufiyaa',
      'AFN': 'Afghan afghani',
      'MMK': 'Myanmar kyat',
      'KHR': 'Cambodian riel',
      'LAK': 'Lao kip',
      'MNT': 'Mongolian tögrög',
      'BND': 'Brunei dollar',
      'MOP': 'Macanese pataca',
      'KZT': 'Kazakhstani tenge',
      'UZS': 'Uzbekistani som',
      'KGS': 'Kyrgyzstani som',
      'TJS': 'Tajikistani somoni',
      'AZN': 'Azerbaijani manat',
      'GEL': 'Georgian lari',
      'AMD': 'Armenian dram',
      'ETB': 'Ethiopian birr',
      'UGX': 'Ugandan shilling',
      'TZS': 'Tanzanian shilling',
      'RWF': 'Rwandan franc',
      'GHS': 'Ghanaian cedi',
      'XOF': 'West African CFA franc',
      'XAF': 'Central African CFA franc',
      'ZMW': 'Zambian kwacha',
      'MUR': 'Mauritian rupee',
      'DOP': 'Dominican peso',
      'GTQ': 'Guatemalan quetzal',
      'CRC': 'Costa Rican colón',
      'UYU': 'Uruguayan peso',
      'BOB': 'Bolivian boliviano',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get noCurrencyMatches => 'No currency matches';

  @override
  String get currencyChangeNote =>
      'Amounts aren\'t converted: 12.5 stays 12.5 in the new currency.';

  @override
  String get languageSystem => 'System default';

  @override
  String get voiceDownloading => 'Downloading speech model…';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceStarting => 'Starting…';

  @override
  String get voiceTitle => 'Voice entry';

  @override
  String voiceDownloadNote(int mb) {
    return 'One-time download, about $mb MB. After this, voice entry works offline.';
  }

  @override
  String get voiceHint =>
      'Try: \"Spent 3.5 on lunch at Reem\"\n\"Received 500 from Acme yesterday\"';

  @override
  String get voiceDidntCatch =>
      'Didn\'t catch that. Tap the mic and try again.';

  @override
  String get voiceMicPermissionOff =>
      'Microphone permission is off. Allow it in Settings → Apps → Pocket Sense.';

  @override
  String get voiceNeedsConnection =>
      'Speech recognition needs a connection on this phone, or an offline English speech pack.';

  @override
  String voiceFailed(String detail) {
    return 'Speech recognition failed ($detail).';
  }

  @override
  String get voiceUnavailable =>
      'Speech recognition isn\'t available on this phone.';

  @override
  String get voiceModelDownloadFailed =>
      'Couldn\'t download the speech model. Check your connection and try again.';

  @override
  String voiceCouldntStart(String detail) {
    return 'Speech recognition couldn\'t start ($detail).';
  }

  @override
  String get voiceNeedsParecord =>
      'Can\'t open the microphone: voice entry needs parecord (from PulseAudio, or PipeWire\'s pulse tools).';

  @override
  String voiceMicOpenFailed(String detail) {
    return 'Couldn\'t open the microphone ($detail).';
  }

  @override
  String voiceMicStopped(String detail) {
    return 'The microphone stopped ($detail).';
  }

  @override
  String get backup => 'Backup';

  @override
  String get exportData => 'Export Backup';

  @override
  String get exportDataSubtitle => 'Save everything to a file';

  @override
  String get encryptBackupTitle => 'Encrypt this backup?';

  @override
  String get encryptBackupBody =>
      'Recommended. Without a password, anyone who gets the file can read everything in it.';

  @override
  String get encryptAction => 'Encrypt';

  @override
  String get dontEncryptAction => 'Don\'t encrypt';

  @override
  String get importData => 'Import Backup';

  @override
  String get importDataSubtitle => 'Replace everything with a backup file';

  @override
  String get importTransactions => 'Import Transactions';

  @override
  String get importTransactionsSubtitle => 'Add entries from a CSV file';

  @override
  String get exportTransactions => 'Export Transactions';

  @override
  String get exportTransactionsSubtitle =>
      'Save all entries as a CSV file for a spreadsheet, and transfers between accounts if you choose.';

  @override
  String get importCsv => 'Import CSV';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get csvSaved => 'CSV file saved.';

  @override
  String get csvCantImportTitle => 'Nothing was imported';

  @override
  String csvMissingColumns(String columns) {
    return 'The first row needs these columns: $columns.';
  }

  @override
  String csvLayoutHint(String columns) {
    return 'Export a file first to see the layout: columns $columns, dates like 2026-11-08, type income or expense, amounts like 12.5.';
  }

  @override
  String get csvNotUtf8 =>
      'This file isn\'t UTF-8 text. In Excel, save it as \"CSV UTF-8\".';

  @override
  String get csvRowsFound => 'rows found';

  @override
  String get csvWillImport => 'will import';

  @override
  String get csvDuplicate => 'duplicate';

  @override
  String get csvRejected => 'rejected';

  @override
  String get csvPreviewNote =>
      'Nothing is saved until you import. Categories are matched by name; a category you don\'t have leaves the entry uncategorized. Tap a number to see just those rows.';

  @override
  String get csvColDate => 'Date';

  @override
  String get csvColAmount => 'Amount';

  @override
  String get csvColDetails => 'Details';

  @override
  String get csvColStatus => 'Status';

  @override
  String get csvNew => 'New';

  @override
  String get csvDuplicateTag => 'Duplicate';

  @override
  String get csvRejectedTag => 'Rejected';

  @override
  String get csvProblemDate => 'The date must look like 2026-11-08.';

  @override
  String get csvProblemType => 'The type must be income, expense or transfer.';

  @override
  String get csvProblemNoAmount => 'No amount in the amount column.';

  @override
  String get csvProblemAmount => 'The amount must be a number above 0.';

  @override
  String get csvProblemDecimalComma => 'Use a decimal point: 12.5, not 12,5.';

  @override
  String get csvLayoutTitle => 'File layout';

  @override
  String get csvRuleDate => 'date: year-month-day, like 2026-11-08.';

  @override
  String get csvRuleType => 'type: income, expense or transfer.';

  @override
  String get csvRuleAmount =>
      'amount: above 0, with a decimal point (12.75). Commas only separate thousands (1,250). No minus sign: the type says whether it is spending.';

  @override
  String get csvRuleOptional =>
      'category, merchant and account can be empty: an empty or unknown account means your default one. Columns can be in any order, and others are ignored.';

  @override
  String get csvExample => 'Example';

  @override
  String get csvNoRowsHere => 'No rows here.';

  @override
  String csvImportN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions',
      one: 'Import 1 transaction',
      zero: 'Nothing to import',
    );
    return '$_temp0';
  }

  @override
  String get importCategories => 'Import Categories';

  @override
  String get importMerchants => 'Import Merchants';

  @override
  String csvImportCategoriesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count categories',
      one: 'Import 1 category',
      zero: 'Nothing to import',
    );
    return '$_temp0';
  }

  @override
  String csvImportMerchantsN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count merchants',
      one: 'Import 1 merchant',
      zero: 'Nothing to import',
    );
    return '$_temp0';
  }

  @override
  String get csvPreviewNoteNames =>
      'Nothing is saved until you import. Names you already have, in any letter case, are skipped. Tap a number to see just those rows.';

  @override
  String get csvColName => 'Name';

  @override
  String get csvColType => 'Type';

  @override
  String get csvColColor => 'Color';

  @override
  String get csvProblemName => 'The name is empty.';

  @override
  String get csvProblemColor => 'The color must look like #4f46e5.';

  @override
  String get csvRuleName => 'name: the category, one per row.';

  @override
  String get csvRuleColor =>
      'color: optional, like #4f46e5. Without one, the category is gray.';

  @override
  String get csvRuleMerchant =>
      'name: the merchant, one per row. Names with spaces stay whole.';

  @override
  String get csvSumCategoriesAdded => 'Categories added';

  @override
  String get csvSumMerchantsAdded => 'Merchants added';

  @override
  String get csvSumAlreadyThere => 'Already in your list';

  @override
  String get csvImporting => 'Importing…';

  @override
  String csvImportingDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows. Duplicates and rejected rows are skipped.',
      one: '1 row. Duplicates and rejected rows are skipped.',
    );
    return '$_temp0';
  }

  @override
  String get csvImportComplete => 'Import complete';

  @override
  String get csvImportCompleteBody =>
      'Your entries are saved and encrypted like everything else in Pocket Sense.';

  @override
  String get csvSumAdded => 'Transactions added';

  @override
  String get csvSumDuplicates => 'Skipped as duplicate';

  @override
  String get csvSumRejected => 'Rejected rows';

  @override
  String get csvSumCategories => 'Categories matched';

  @override
  String get csvSumMerchants => 'New merchants saved';

  @override
  String get csvSumUncategorized => 'Rows without a category';

  @override
  String get exportDone => 'Backup saved.';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get importConfirmTitle => 'Replace all data?';

  @override
  String get importConfirmBody =>
      'Everything currently in Pocket Sense is replaced by the backup. This cannot be undone.';

  @override
  String get importAction => 'Replace';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restored $count records.',
      one: 'Restored 1 record.',
    );
    return '$_temp0';
  }

  @override
  String get backupNotJson =>
      'This file isn\'t valid JSON, so nothing was changed.';

  @override
  String get backupNotABackup =>
      'This isn\'t a Pocket Sense backup, so nothing was changed.';

  @override
  String get backupTooNew =>
      'This backup comes from a newer version of Pocket Sense. Update the app, then try again.';

  @override
  String backupWrongCurrency(String currency) {
    return 'This backup uses a currency Pocket Sense doesn\'t support ($currency), so nothing was changed.';
  }

  @override
  String backupBadData(String detail) {
    return 'The backup contains invalid data, so nothing was changed. ($detail)';
  }

  @override
  String backupReadFailed(String error) {
    return 'Couldn\'t read the file: $error';
  }

  @override
  String get backupPassword => 'Backup password';

  @override
  String get backupPasswordSubtitle => 'Encrypts your backup files';

  @override
  String get chooseBackupPassword => 'Choose a backup password';

  @override
  String get backupPasswordWarning =>
      'Backups are encrypted with this password. Pocket Sense remembers it on this device, but you\'ll need it to restore a backup anywhere else. If you forget it, your backups can\'t be opened.';

  @override
  String get backupPasswordChangeNote =>
      'Backups you\'ve already made keep the password they were made with.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get repeatPasswordLabel => 'Repeat password';

  @override
  String passwordTooShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String get passwordsDontMatch => 'The passwords don\'t match';

  @override
  String get backupPasswordSaved => 'Backup password saved.';

  @override
  String get encryptedBackupTitle => 'This backup is encrypted';

  @override
  String get encryptedBackupBody => 'Enter the password it was made with.';

  @override
  String get backupWrongPassword =>
      'Wrong password, or the file is damaged. Nothing was changed.';

  @override
  String get preparingBackup => 'Encrypting your backup…';

  @override
  String get unlock => 'Unlock';

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String get autoBackupOff => 'Off';

  @override
  String autoBackupOn(String folder) {
    return 'Daily, to $folder';
  }

  @override
  String autoBackupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String autoBackupFailed(String error) {
    return 'Last automatic backup failed: $error';
  }

  @override
  String get autoBackupFolderUnusable =>
      'Pocket Sense can\'t write to that folder. On Android, pick one inside Documents or Download.';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSubtitle => 'Ask for a PIN when opening Pocket Sense';

  @override
  String get changePin => 'Change PIN';

  @override
  String get useBiometrics => 'Unlock with fingerprint or face';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get hideAmountsSubtitle =>
      'Show ••• for every amount until you tap the eye';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get privateScreen => 'Private screen';

  @override
  String get privateScreenSubtitle =>
      'Hide Pocket Sense in recent apps, and block screenshots and screen recording';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get enterCurrentPin => 'Enter your current PIN';

  @override
  String get chooseNewPin => 'Choose a PIN (4–6 digits)';

  @override
  String get confirmNewPin => 'Enter the PIN again';

  @override
  String get pinsDontMatch => 'The PINs don\'t match. Try again.';

  @override
  String get pinSet => 'App lock is on.';

  @override
  String get pinChanged => 'PIN changed.';

  @override
  String wrongPin(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Wrong PIN. $remaining tries left before a wait.',
      one: 'Wrong PIN. 1 try left before a wait.',
      zero: 'Wrong PIN.',
    );
    return '$_temp0';
  }

  @override
  String tooManyAttempts(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Too many wrong PINs. Try again in $seconds seconds.',
      one: 'Too many wrong PINs. Try again in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get continueAction => 'Continue';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get forgotPinBody =>
      'Your PIN can\'t be recovered. The only way back in is to erase all data on this device and start over. If you have a backup file, you can import it afterwards.';

  @override
  String get biometricReason => 'Unlock Pocket Sense';

  @override
  String get biometricUnlock => 'Use fingerprint or face';

  @override
  String get deleteDigit => 'Delete digit';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get welcomeTitle => 'Welcome to Pocket Sense';

  @override
  String get welcomeBody =>
      'Your finances stay on this device, encrypted. Nothing is uploaded anywhere.';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get startFreshSubtitle =>
      'Begin with empty data and starter categories';

  @override
  String get importBackupOption => 'Import a backup';

  @override
  String get importBackupOptionSubtitle =>
      'Restore your data from a Pocket Sense backup file';

  @override
  String get backupLaterHint =>
      'You can import or export any time in Settings → Backup.';

  @override
  String get secureTitle => 'Protect your data';

  @override
  String get secureBody => 'Set a PIN so only you can open Pocket Sense.';

  @override
  String get setPin => 'Set a PIN';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get securityLaterHint =>
      'You can change this any time in Settings → Security.';

  @override
  String get biometricOfferTitle => 'Unlock with fingerprint or face?';

  @override
  String get biometricOfferBody =>
      'Use your fingerprint or face instead of typing the PIN. The PIN always works too.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get notNow => 'Not now';

  @override
  String get about => 'About';

  @override
  String get sponsor => 'Sponsor Pocket Sense';

  @override
  String get sponsorSubtitle => 'Support its development on GitHub Sponsors';

  @override
  String get aboutDescription =>
      'A private, offline personal finance tracker. Your data stays encrypted on your device.';

  @override
  String get aboutLegalese =>
      '© 2026 software-ace\nFree software under the GNU GPL v3 or later.';

  @override
  String get syncSection => 'Sync';

  @override
  String get syncToggle => 'Sync with your other devices';

  @override
  String get syncToggleSubtitle =>
      'Keeps Pocket Sense the same on your devices over your own Wi-Fi. Nothing goes through the internet.';

  @override
  String get syncDeviceName => 'This device\'s name';

  @override
  String get syncDeviceNameHint =>
      'Your other devices see this device by this name';

  @override
  String get syncPairDevice => 'Pair a device';

  @override
  String get syncPairDeviceSubtitle =>
      'Open this on both devices, on the same Wi-Fi';

  @override
  String syncVisibleAs(String name) {
    return 'Other devices see this one as $name';
  }

  @override
  String get syncPairHelp =>
      'Open Settings → Sync → Pair a device on your other device too, then tap it below.';

  @override
  String get syncLooking => 'Looking for devices…';

  @override
  String get syncNotFoundHint =>
      'Nothing yet? Check that:\n• both devices are on the same Wi-Fi (guest networks often block this)\n• this screen is open on both\n• on Linux, the firewall allows port 47823 (TCP and UDP)';

  @override
  String get syncPairedTag => 'Paired';

  @override
  String get syncConnecting => 'Connecting…';

  @override
  String get syncCodeTitle => 'Check the code';

  @override
  String syncCodeBody(String name) {
    return 'Make sure $name shows the same code:';
  }

  @override
  String syncIncomingTitle(String name) {
    return '$name wants to pair';
  }

  @override
  String get syncCodesMatch => 'Codes match';

  @override
  String get syncCodesDiffer => 'They don\'t match';

  @override
  String syncWaitingFor(String name) {
    return 'Waiting for $name to confirm…';
  }

  @override
  String syncPairedWith(String name) {
    return 'Paired with $name';
  }

  @override
  String get syncFirstTitle => 'Both devices have data';

  @override
  String syncFirstBody(String name) {
    return 'Combine the two, or replace what\'s on this device with $name\'s data?';
  }

  @override
  String get syncCombine => 'Combine';

  @override
  String get syncReplace => 'Replace this device\'s';

  @override
  String get syncReplaceTitle => 'Replace this device\'s data?';

  @override
  String syncReplaceBody(String name) {
    return 'Everything on this device is erased and replaced with $name\'s data. This cannot be undone, so you may want to export a backup first.';
  }

  @override
  String get syncReplaceAction => 'Replace';

  @override
  String get syncErrUnreachable =>
      'Couldn\'t reach that device. Is Pocket Sense open on it, on the same Wi-Fi?';

  @override
  String get syncErrDeclined => 'Pairing was declined, or took too long.';

  @override
  String get syncErrBusy =>
      'That device is pairing with another one. Try again in a moment.';

  @override
  String get syncErrVersion =>
      'Update Pocket Sense on both devices to the same version.';

  @override
  String syncErrCurrency(String currency) {
    return 'The other device uses $currency. Choose the same currency on both, in Settings → General.';
  }

  @override
  String get syncErrCode => 'Pairing cancelled.';

  @override
  String syncErrFailed(String detail) {
    return 'Couldn\'t pair: $detail';
  }

  @override
  String syncStateSynced(String when) {
    return 'Synced $when';
  }

  @override
  String get syncStateNever => 'Not synced yet';

  @override
  String get syncStateSyncing => 'Syncing…';

  @override
  String get syncStateUnreachable => 'Not found on this network';

  @override
  String get syncStateNeedsUpdate =>
      'Update Pocket Sense on both devices to the same version';

  @override
  String get syncStateOtherCurrency =>
      'Uses another currency: choose the same one on both devices';

  @override
  String get syncStateNotPaired =>
      'That device no longer pairs with this one. Unpair it here, then pair again.';

  @override
  String get syncStateFailed => 'The last sync failed';

  @override
  String syncLastSeen(String state, String when) {
    return '$state · last synced $when';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncUnpair => 'Unpair';

  @override
  String syncUnpairTitle(String name) {
    return 'Unpair $name?';
  }

  @override
  String get syncUnpairBody =>
      'The data stays on both devices. They just stop sharing changes.';

  @override
  String syncArrived(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0 from $name';
  }

  @override
  String get importConfirmSynced =>
      'Your synced devices get the same data at their next sync.';

  @override
  String syncStartFailed(String detail) {
    return 'Couldn\'t start sync: $detail';
  }

  @override
  String get loans => 'Loans';

  @override
  String get owedToYou => 'Owed to you';

  @override
  String get youOwe => 'You owe';

  @override
  String get owesYou => 'Owes you';

  @override
  String get loanEven => 'Even';

  @override
  String get loansUnsettled => 'Unsettled';

  @override
  String get loansSettled => 'Settled';

  @override
  String get newLoan => 'New loan';

  @override
  String get editLoan => 'Edit loan';

  @override
  String get loanTitle => 'Loan';

  @override
  String get iLent => 'I lent';

  @override
  String get iBorrowed => 'I borrowed';

  @override
  String get loanPerson => 'Person';

  @override
  String get enterPerson => 'Enter a name';

  @override
  String get dueDateOptional => 'Due date (optional)';

  @override
  String get clearDueDate => 'Clear due date';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String overdueSince(String date) {
    return 'Overdue · due $date';
  }

  @override
  String lentOn(String date) {
    return 'You lent · $date';
  }

  @override
  String borrowedOn(String date) {
    return 'You borrowed · $date';
  }

  @override
  String youLentPerson(String name) {
    return 'You lent $name';
  }

  @override
  String youBorrowedFrom(String name) {
    return 'You borrowed from $name';
  }

  @override
  String amountRepaid(String amount) {
    return '$amount repaid';
  }

  @override
  String amountLeft(String amount) {
    return '$amount left';
  }

  @override
  String get repayments => 'Repayments';

  @override
  String get noRepaymentsYet => 'No repayments yet';

  @override
  String get recordRepayment => 'Record repayment';

  @override
  String get settleLoan => 'Settle';

  @override
  String get settleLoanTitle => 'Settle this loan?';

  @override
  String settleLentBody(String person, String amount) {
    return 'This records that $person paid back the remaining $amount today, adds it to Activity, and closes the loan.';
  }

  @override
  String settleBorrowedBody(String person, String amount) {
    return 'This records that you paid $person the remaining $amount today, adds it to Activity, and closes the loan.';
  }

  @override
  String repayUpTo(String amount) {
    return 'Up to $amount';
  }

  @override
  String amountAtMost(String amount) {
    return 'At most $amount, what\'s left';
  }

  @override
  String amountAtLeastRepaid(String amount) {
    return 'At least $amount, already repaid';
  }

  @override
  String get deleteLoanTitle => 'Delete this loan?';

  @override
  String deleteLoanBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count entries in Activity are deleted too.',
      one: 'Its entry in Activity is deleted too.',
      zero: 'It has no entries in Activity.',
    );
    return '$_temp0';
  }

  @override
  String get noLoansYet => 'No loans yet';

  @override
  String get noLoansHint =>
      'Money you lend or borrow shows here, with what\'s still owed.';

  @override
  String get noSettledLoans => 'No settled loans';

  @override
  String get noOpenLoans => 'Nothing is owed either way';

  @override
  String loanPaymentFor(String person) {
    return 'Payment for $person';
  }

  @override
  String loanPaymentFrom(String person) {
    return 'Payment from $person';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderOff => 'Off';

  @override
  String get reminderSameDayDueTime => 'Same day on due time';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get reminderWeekBefore => '1 week before';

  @override
  String get dueTime => 'Due time';

  @override
  String get reminderPermissionOff =>
      'Notifications are off for Pocket Sense, so reminders won\'t show. Allow them in Android Settings → Apps → Pocket Sense → Notifications.';

  @override
  String get reminderBackgroundNote =>
      'So reminders arrive, allow Pocket Sense to start on its own (Autostart) and to run without battery limits.';

  @override
  String get reminderOpenSettings => 'Open settings';

  @override
  String get reminderDesktopNote =>
      'Reminders show while Pocket Sense is open, and any missed ones when you open it.';

  @override
  String get reminderTitle => 'Payment reminder';

  @override
  String get reminderChannel => 'Reminders';

  @override
  String get reminderOpen => 'Open';

  @override
  String get reminderCreate => 'Create Transaction';

  @override
  String get reminderDismiss => 'Dismiss';

  @override
  String reminderWhen(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'due in $days days',
      one: 'due tomorrow',
      zero: 'due today',
    );
    return '$_temp0';
  }

  @override
  String reminderLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String reminderRecurring(String name, String when) {
    return 'Your $name is $when. Check Recurring.';
  }

  @override
  String reminderRecurringAmount(String name, String amount, String when) {
    return 'Your $name ($amount) is $when. Check Recurring.';
  }

  @override
  String reminderLoan(String person, String when) {
    return 'Your loan with $person is $when.';
  }

  @override
  String reminderLent(String person, String amount, String when) {
    return '$person owes you $amount, $when.';
  }

  @override
  String reminderBorrowed(String person, String amount, String when) {
    return 'You owe $person $amount, $when.';
  }

  @override
  String get reminderAmounts => 'Amounts in reminders';

  @override
  String get reminderAmountsSubtitle =>
      'Show amounts in recurring and loan reminder notifications';

  @override
  String get widgetAmounts => 'Amounts on widgets';

  @override
  String get widgetAmountsSubtitle =>
      'Show balances and spending on home-screen widgets. Anyone who sees your home screen sees them.';

  @override
  String widgetSpentOn(String date) {
    return 'Spent on $date';
  }

  @override
  String get widgetChooseAccount => 'Tap to choose an account';

  @override
  String get widgetAmountsHint => 'Show amounts in Settings → Security';

  @override
  String get widgetStyle => 'Widget style';

  @override
  String get widgetStamp => 'Hidden';

  @override
  String get widgetAmountHidden => 'Amount hidden';

  @override
  String widgetStyleName(String style) {
    String _temp0 = intl.Intl.selectLogic(style, {
      'leather': 'Leather wallet',
      'coins': 'Coin nap',
      'lcd': 'Pocket LCD',
      'receipt': 'Receipt',
      'plain': 'Plain',
      'other': '$style',
    });
    return '$_temp0';
  }

  @override
  String get widgetChooseTitle => 'Account for this widget';

  @override
  String get cashAccount => 'Cash';

  @override
  String get account => 'Account';

  @override
  String get accounts => 'Accounts';

  @override
  String get accountsSubtitle =>
      'Add, rename, close or delete your cash, bank, savings, card and e-wallet accounts';

  @override
  String accountClosedName(String name) {
    return '$name (closed)';
  }

  @override
  String accountKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bank': 'Bank',
      'savings': 'Savings',
      'card': 'Card',
      'ewallet': 'E-Wallet',
      'other': 'Cash',
    });
    return '$_temp0';
  }

  @override
  String accountEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String get totalBalance => 'Total balance';

  @override
  String get balance => 'Balance';

  @override
  String get transfer => 'Transfer';

  @override
  String get editTransfer => 'Edit transfer';

  @override
  String get transferFrom => 'From';

  @override
  String get transferTo => 'To';

  @override
  String get transferSwap => 'Swap From and To';

  @override
  String get transferSame => 'Pick two different accounts.';

  @override
  String get transferAfter => 'After this transfer';

  @override
  String get transferNotIncome =>
      'Transfers between your accounts aren\'t income or spending: totals, charts and budgets stay the same.';

  @override
  String transferBelowZero(String name) {
    return 'This takes $name below zero. You can still go ahead.';
  }

  @override
  String transferToAccount(String name) {
    return 'To $name';
  }

  @override
  String transferFromAccount(String name) {
    return 'From $name';
  }

  @override
  String get deleteTransfer => 'Delete transfer';

  @override
  String get manageAccounts => 'Manage';

  @override
  String get accountGone => 'This account was deleted.';

  @override
  String get incomeThisMonth => 'In this month';

  @override
  String get spentThisMonth => 'Out this month';

  @override
  String get addEntry => 'Add entry';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get openingBalanceHint =>
      'What\'s in it today; it isn\'t counted as income. For a card you owe, start with a minus: -120.';

  @override
  String get defaultBadge => 'Default';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountName => 'Name';

  @override
  String get accountKindLabel => 'Kind';

  @override
  String get useForNewEntries => 'Use for new entries';

  @override
  String get useForNewEntriesHint =>
      'To change it, turn it on for another account';

  @override
  String closedAccounts(int count) {
    return 'Closed · $count';
  }

  @override
  String get reopen => 'Reopen';

  @override
  String get closedAccountsNote =>
      'Closed accounts keep their history, so past charts and totals don\'t change. They\'re hidden from Home, the account pickers and Transfer.';

  @override
  String get lastAccountNote =>
      'You need at least one open account, so this one stays.';

  @override
  String get closeAccount => 'Close account';

  @override
  String get closeAccountHint =>
      'Keeps its history. Hides it from Home, pickers and Transfer.';

  @override
  String closeAccountTitle(String name) {
    return 'Close $name?';
  }

  @override
  String closeAccountMoney(String name, String amount) {
    return '$name still holds $amount. It moves, as a transfer, to:';
  }

  @override
  String closeAccountOwes(String name, String amount) {
    return '$name owes $amount. Pay it off, as a transfer, from:';
  }

  @override
  String closeAccountRecurring(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count recurring items move there too.',
      one: 'Its recurring item moves there too.',
    );
    return '$_temp0';
  }

  @override
  String get closeAccountKeeps =>
      'Its entries stay in your history and charts. You can reopen it in Settings → Accounts.';

  @override
  String get closeAccountConfirm => 'Close';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String deleteAccountTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteAccountBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nothing in it is deleted: its $count entries, transfers and opening balance move to:',
      one: 'Nothing in it is deleted: its entry, transfers and opening balance move to:',
      zero: 'Nothing in it is deleted: its transfers and opening balance move to:',
    );
    return '$_temp0';
  }

  @override
  String get deleteAccountNoUndo =>
      'This can\'t be undone, here or on your paired devices. Just stopped using it? Close it instead.';

  @override
  String get deleteAccountConfirm => 'Move and delete';

  @override
  String becomesDefaultIfDefault(String name) {
    return 'If this was your default account, $name becomes the default.';
  }

  @override
  String get csvSumUnknownAccounts =>
      'Rows put in your default account (account not found)';

  @override
  String get catCirclePayments => 'Circle Payments';

  @override
  String get catCirclePayouts => 'Circle Payouts';

  @override
  String get circles => 'Savings circles';

  @override
  String get circleTitle => 'Savings circle';

  @override
  String get newCircle => 'New circle';

  @override
  String get editCircle => 'Edit circle';

  @override
  String get circleName => 'Name';

  @override
  String get enterCircleName => 'Enter a name';

  @override
  String get circleContribution => 'Payment each round';

  @override
  String get circleRounds => 'Number of participants';

  @override
  String get circleYourTurn => 'Your turn (round)';

  @override
  String get circleFirstPayment => 'First payment';

  @override
  String circleRoundsRange(int max) {
    return 'From 2 to $max';
  }

  @override
  String circleTurnRange(int rounds) {
    return 'From 1 to $rounds';
  }

  @override
  String get noCirclesYet => 'No savings circles yet';

  @override
  String get noCirclesHint =>
      'Track the circles you\'re in: what you pay each round, when your turn comes, and where you stand.';

  @override
  String get noActiveCircles => 'No circles in progress';

  @override
  String get noFinishedCircles => 'No finished circles';

  @override
  String get circlesActive => 'In progress';

  @override
  String get circlesFinished => 'Finished';

  @override
  String get circlesOweYou => 'Circles owe you';

  @override
  String get youOweCircles => 'You owe circles';

  @override
  String get circleOwesYou => 'The circle owes you';

  @override
  String get youOweCircle => 'You owe the circle';

  @override
  String circleRoundOf(int round, int rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String circleTerms(String amount, int rounds, String frequency) {
    return '$amount × $rounds · $frequency';
  }

  @override
  String circleTurnOn(String date) {
    return 'Your turn: $date';
  }

  @override
  String circlePayoutOf(String amount) {
    return 'Payout of $amount';
  }

  @override
  String get circleUpToTurn => 'You pay up to your turn';

  @override
  String get circleAfterTurn => 'You pay after your turn';

  @override
  String circlePaid(String amount) {
    return '$amount paid';
  }

  @override
  String get circleSchedule => 'Schedule';

  @override
  String get recordCirclePayment => 'Record payment';

  @override
  String get recordCirclePayout => 'Record payout';

  @override
  String circlePayoutReceived(String amount) {
    return 'Payout received: $amount';
  }

  @override
  String get deleteCircleTitle => 'Delete this circle?';

  @override
  String circlePaymentTo(String name) {
    return 'Payment to $name';
  }

  @override
  String circlePayoutFrom(String name) {
    return 'Payout from $name';
  }

  @override
  String reminderCircle(String name, String when) {
    return 'Your $name payment is $when.';
  }

  @override
  String reminderCircleAmount(String name, String amount, String when) {
    return 'Your $name payment of $amount is $when.';
  }

  @override
  String get homeCirclesOff =>
      'Switching it off hides Savings circles; your circles are kept';

  @override
  String get vaultCreateTitle => 'Set a passphrase';

  @override
  String get vaultCreateBody =>
      'No system keyring (such as GNOME Keyring or KWallet) is running, so Pocket Sense keeps its encryption keys in a file locked with this passphrase. You\'ll type it each time you open the app. If you forget it, your data can\'t be recovered.';

  @override
  String get vaultUnlockTitle => 'Enter your passphrase';

  @override
  String get vaultUnlockBody =>
      'Pocket Sense keeps its encryption keys in a file locked with your passphrase, because no system keyring was running when you set it up.';

  @override
  String get vaultPassphrase => 'Passphrase';

  @override
  String get vaultRepeat => 'Repeat passphrase';

  @override
  String get vaultMismatch => 'The passphrases don\'t match';

  @override
  String get vaultWrong => 'Wrong passphrase';

  @override
  String get vaultForgot => 'Forgot passphrase?';

  @override
  String get vaultForgotBody =>
      'Without the passphrase your data can\'t be opened. Erase it and start over with a new passphrase? You can still import a backup afterwards.';

  @override
  String circleNextReminder(String time) {
    return 'Your next payment reminder in: $time';
  }

  @override
  String countdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String countdownHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String countdownMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String countdownSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get countdownSeparator => ', ';

  @override
  String nextReminderIn(String time) {
    return 'Your next reminder in: $time';
  }

  @override
  String get deleteTransferTitle => 'Delete this transfer?';

  @override
  String get showOlderEntries => 'Show older entries';

  @override
  String get recurringViewItems => 'Items';

  @override
  String get recurringViewCalendar => 'Calendar';

  @override
  String get stillComingIn => 'Still coming in';

  @override
  String get stillGoingOut => 'Still going out';

  @override
  String get calendarOverdue => 'Overdue';

  @override
  String calendarOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue · $count items',
      one: 'Overdue · 1 item',
    );
    return '$_temp0';
  }

  @override
  String get calendarPaid => 'Paid';

  @override
  String get calendarReceived => 'Received';

  @override
  String get calendarNothingDue => 'Nothing due this day';

  @override
  String calendarDayItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items due',
      one: '1 item due',
      zero: 'nothing due',
    );
    return '$_temp0';
  }

  @override
  String calendarToday(String date) {
    return 'Today · $date';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get appStyle => 'App style';

  @override
  String get themeOnlyPlain => 'Light and dark apply to the Plain style';

  @override
  String get styleTitle => 'Pick a style';

  @override
  String get styleBody => 'Tap one to see it on this page.';

  @override
  String get styleLaterHint =>
      'You can change it any time in Settings → Appearance.';

  @override
  String get parentCategoryOptional => 'Parent category (optional)';

  @override
  String get noParentCategory => 'None: a top-level category';

  @override
  String get hasSubcategoriesHint =>
      'It has subcategories, so it can\'t be one.';

  @override
  String subcategoryOf(String name) {
    return 'In $name';
  }

  @override
  String allOfCategory(String name) {
    return 'All $name';
  }

  @override
  String deleteSubcategoryBody(String parent) {
    return 'Its transactions and recurring items move to $parent. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.';
  }

  @override
  String get deleteParentCategoryBody =>
      'Its subcategories become top-level categories. Transactions tagged with it will become uncategorized. It\'s taken out of budgets, and a budget left with no categories is removed. This cannot be undone.';

  @override
  String get csvProblemParent =>
      'The parent must be a main category of the same type: one you have, or one this file adds.';

  @override
  String get csvRuleParent =>
      'parent: optional, the main category this one goes under, by name, of the same type.';

  @override
  String get catFuel => 'Fuel';

  @override
  String get catTaxi => 'Taxi';

  @override
  String get catParking => 'Parking';

  @override
  String get catCarMaintenance => 'Car Maintenance';

  @override
  String get catRent => 'Rent';

  @override
  String get catHomeMaintenance => 'Home Maintenance';

  @override
  String get catElectricity => 'Electricity';

  @override
  String get catWater => 'Water';

  @override
  String get catInternet => 'Internet';

  @override
  String get catPhone => 'Phone';

  @override
  String get catDoctor => 'Doctor';

  @override
  String get catPharmacy => 'Pharmacy';

  @override
  String get catClothes => 'Clothes';

  @override
  String get catElectronics => 'Electronics';

  @override
  String get catBonus => 'Bonus';

  @override
  String get csvIncludeTransfers => 'Include transfers between accounts';

  @override
  String get csvIncludeTransfersHint =>
      'Each one is a transfer row, from account to to_account, so account balances add up in a spreadsheet.';

  @override
  String get csvRuleTransfer =>
      'A transfer moves money from account to to_account: two different accounts you have. category and merchant are ignored, and description is its note.';

  @override
  String get csvProblemAccounts =>
      'A transfer needs two different accounts you have, in account and to_account.';

  @override
  String get csvSumTransfers => 'Transfers added';

  @override
  String get budgetNameOptional => 'Name (optional)';

  @override
  String get budgetAllCategories => 'All categories';

  @override
  String get budgetAllCategoriesHint =>
      'Ticks every category you have now. Ones you add later aren\'t included.';

  @override
  String get chooseCategories => 'Choose at least one category';

  @override
  String budgetCategoriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get categoryInBudgetTitle => 'Can\'t change the type';

  @override
  String categoryInBudgetBody(String category, String budget) {
    return 'You\'re using $category in the budget \"$budget\". Remove it from there first.';
  }

  @override
  String get gotIt => 'Got it';

  @override
  String drillMore(String count) {
    return '$count more';
  }

  @override
  String drillEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String drillCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String drillShareOfSpending(int percent, String month) {
    return '$percent% of $month\'s spending';
  }

  @override
  String drillShareOfIncome(int percent, String month) {
    return '$percent% of $month\'s income';
  }

  @override
  String drillNoSubcategory(String category) {
    return '$category, no subcategory';
  }

  @override
  String get drillAll => 'All';

  @override
  String drillMovedTo(String category) {
    return 'Moved to $category';
  }

  @override
  String get dateRangeToday => 'Today';

  @override
  String get dateLast7Days => 'Last 7 days';

  @override
  String get dateThisMonth => 'This month';

  @override
  String get dateLastMonth => 'Last month';

  @override
  String get dateLast30Days => 'Last 30 days';

  @override
  String get dateThisYear => 'This year';

  @override
  String get dateCustomRange => 'Custom range…';

  @override
  String daySpent(String amount) {
    return 'Spent $amount';
  }

  @override
  String dayReceived(String amount) {
    return 'Received $amount';
  }

  @override
  String get clearDate => 'Clear date';

  @override
  String get autoAdd => 'Add automatically';

  @override
  String get autoAddHint =>
      'On each due date, at its time, it\'s added to Activity for you. Dates before you turn this on aren\'t.';

  @override
  String get autoAddShort => 'Automatic';

  @override
  String filledCategoryMerchant(String name) {
    return 'Category and merchant from your last “$name”';
  }

  @override
  String filledCategory(String name) {
    return 'Category from your last “$name”';
  }

  @override
  String filledMerchant(String name) {
    return 'Merchant from your last “$name”';
  }

  @override
  String get clearSuggestion => 'Clear, with what it filled in';

  @override
  String get clearMerchant => 'Clear merchant';

  @override
  String get chartBudgetVsSpending => 'Budget vs Spending';

  @override
  String get budgetsAll => 'All budgets';

  @override
  String get budgetChartSpent => 'Spent';

  @override
  String get budgetChartOver => 'Over';

  @override
  String get budgetChartLimit => 'Limit that month';

  @override
  String get seeEntries => 'See entries';

  @override
  String budgetMonthSoFar(String month) {
    return '$month, so far';
  }

  @override
  String budgetSpent(String spent) {
    return 'Spent $spent';
  }

  @override
  String budgetSpentOf(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String get budgetNoLimit => 'No budget this month';

  @override
  String budgetStarted(String name, String month) {
    return '$name started in $month.';
  }

  @override
  String budgetLimitThen(String then, String now) {
    return 'Limit then: $then. Today: $now.';
  }

  @override
  String budgetPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String budgetPerWeek(String amount) {
    return '$amount a week';
  }

  @override
  String budgetLimitChangeHint(String month, String amount) {
    return 'The new limit counts from $month. Earlier months keep $amount.';
  }

  @override
  String budgetOfLimit(String amount) {
    return 'of $amount';
  }

  @override
  String budgetWeeklyPerDay(String amount, int days) {
    return '$amount a week × $days days';
  }

  @override
  String get budgetWeeklyAll => 'Weekly limits count per day of the month.';
}
