// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lumina';

  @override
  String get pureBalance => 'Net balance';

  @override
  String get limit => 'Limit';

  @override
  String get overLimit => 'Monthly limit exceeded';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get history => 'History';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get noTransactionsYet => 'No transactions yet — add your first one';

  @override
  String get noExpensesForPeriod => 'No transactions for this period';

  @override
  String get noExpensesForMonth => 'No transactions this month yet';

  @override
  String get total => 'Total';

  @override
  String get day => 'Day';

  @override
  String get allFilter => 'All';

  @override
  String get expenseFilter => 'Expenses';

  @override
  String get incomeFilter => 'Income';

  @override
  String get settingsTitle => 'Profile settings';

  @override
  String get myWallet => 'My wallet';

  @override
  String get localProfile => 'Lumina local profile';

  @override
  String get myAccounts => 'My accounts';

  @override
  String get budgetManagement => 'Budget management';

  @override
  String get monthlyLimit => 'Monthly limit';

  @override
  String get monthlyLimitLabel =>
      'Set a monthly expense limit to control your budget';

  @override
  String get appSection => 'App';

  @override
  String get categoryBudgets => 'Category budgets';

  @override
  String get goalsAndSavings => 'Goals & savings';

  @override
  String get recurringPayments => 'Recurring payments';

  @override
  String get exportToExcel => 'Export to Excel';

  @override
  String get interfaceCurrency => 'Currency';

  @override
  String get interfaceLanguage => 'Language';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get confirm => 'Confirm';

  @override
  String get addNote => 'Add a note…';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get noRecurringPayments =>
      'No recurring payments.\nTap the button below to add one.';

  @override
  String get addTemplate => 'Add template';

  @override
  String get budgetPeriod => 'Period';

  @override
  String get noLimitsThisMonth => 'No limits set for this month yet.';

  @override
  String get setCategoryLimit => 'Set a category limit';

  @override
  String get chooseCategory => 'Choose category';

  @override
  String get saveLimit => 'Save limit';

  @override
  String get change => 'Change';

  @override
  String get somethingWentWrong => 'Oops, something went wrong…';

  @override
  String get tryAgain => 'Try again';

  @override
  String get newCategory => 'New category';

  @override
  String get create => 'Create';

  @override
  String get categoryAlreadyExists =>
      'A category with this name already exists';

  @override
  String get categoryType => 'Category type';

  @override
  String get expense => 'Expense';

  @override
  String get incomeType => 'Income';

  @override
  String get catFood => 'Food & drinks';

  @override
  String get catTransport => 'Transport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catHousing => 'Housing';

  @override
  String get catIncome => 'Income';

  @override
  String get catSalary => 'Salary';

  @override
  String get otherCategory => 'Other';

  @override
  String get defaultTransactionName => 'Transaction';

  @override
  String get amountRequired => 'Enter an amount greater than zero';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get january => 'January';

  @override
  String get february => 'February';

  @override
  String get march => 'March';

  @override
  String get april => 'April';

  @override
  String get may => 'May';

  @override
  String get june => 'June';

  @override
  String get july => 'July';

  @override
  String get august => 'August';

  @override
  String get september => 'September';

  @override
  String get october => 'October';

  @override
  String get november => 'November';

  @override
  String get december => 'December';

  @override
  String get mon => 'Mon';

  @override
  String get tue => 'Tue';

  @override
  String get wed => 'Wed';

  @override
  String get thu => 'Thu';

  @override
  String get fri => 'Fri';

  @override
  String get sat => 'Sat';

  @override
  String get sun => 'Sun';

  @override
  String get monthlyBudgets => 'Monthly budgets';

  @override
  String get establishedLimits => 'Set limits';

  @override
  String get addLimit => 'Add limit';

  @override
  String get selectLanguage => 'Choose language';

  @override
  String get selectCurrency => 'Choose currency';

  @override
  String get limitNotSet => 'Not set';

  @override
  String get exportSuccess => 'Export saved';

  @override
  String get exportFailed => 'Couldn\'t export';

  @override
  String get currencyUah => 'Hryvnia';

  @override
  String get currencyUsd => 'US dollar';

  @override
  String get currencyEur => 'Euro';

  @override
  String get insightNoData => 'No expenses this month.';

  @override
  String insightTopSpend(String category, String percent) {
    return 'You spend the most on «$category» ($percent% of expenses).';
  }

  @override
  String get analyticsError => 'Couldn\'t calculate analytics.';

  @override
  String get analyticsCategoriesTab => 'Categories';

  @override
  String get analyticsTrendTab => 'Trend';

  @override
  String get tapToViewTransactions => 'Tap to view transactions';

  @override
  String moreThanLastMonth(String percent) {
    return '+$percent% vs last month';
  }

  @override
  String lessThanLastMonth(String percent) {
    return '-$percent% vs last month';
  }

  @override
  String get topTransactions => 'Top transactions';

  @override
  String get goalsTitle => 'Goals & savings';

  @override
  String get goalsEmpty =>
      'No active goals yet.\nSet a goal — a trip, a car, a safety cushion.';

  @override
  String goalsSaved(String amount) {
    return 'Saved: $amount';
  }

  @override
  String goalsTarget(String amount) {
    return 'Goal: $amount';
  }

  @override
  String get goalsTopUp => 'Add money';

  @override
  String get goalsNew => 'New goal';

  @override
  String get goalsCreateTitle => 'New goal';

  @override
  String get goalsNameHint => 'Goal name';

  @override
  String goalsAmountHint(String symbol) {
    return 'Target amount ($symbol)';
  }

  @override
  String get goalsIconLabel => 'Icon';

  @override
  String get goalsCreate => 'Create goal';

  @override
  String get goalsCancel => 'Cancel';

  @override
  String goalsDepositTitle(String title) {
    return 'Add to «$title»';
  }

  @override
  String goalsDepositAmount(String symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String get goalsDeposit => 'Add';

  @override
  String get goalsDeleteTitle => 'Delete goal?';

  @override
  String goalsDeleteConfirm(String title) {
    return 'Delete «$title» and its progress?';
  }

  @override
  String goalsDeleteRefund(String amount) {
    return '$amount has been saved. It will go back to the account:';
  }

  @override
  String get goalsDelete => 'Delete';

  @override
  String get exportColId => 'ID';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColName => 'Name';

  @override
  String get exportColCategory => 'Category';

  @override
  String get exportColAmount => 'Amount';

  @override
  String get exportColType => 'Type';

  @override
  String get exportNoCategory => 'Uncategorized';

  @override
  String exportShareText(String month, String year) {
    return 'Lumina report for $month.$year';
  }

  @override
  String get matrixIncomeTotal => 'Income total';

  @override
  String get matrixExpenseTotal => 'Expense total';

  @override
  String get matrixNet => 'Net';

  @override
  String get scanReceipt => 'Scan receipt';

  @override
  String get scanFromCamera => 'Take photo';

  @override
  String get scanFromGallery => 'Choose photo';

  @override
  String get scanQrCode => 'Scan fiscal QR';

  @override
  String get scanReceiptTitle => 'Receipt';

  @override
  String get confirmReceipt => 'Add to history';

  @override
  String get merchantHint => 'Store or note';

  @override
  String get scanFailed => 'Could not read the receipt. Try a clearer photo.';

  @override
  String get scanNothingFound => 'No amount found. Enter it manually.';

  @override
  String get receiptLines => 'Items';

  @override
  String get permissionCameraDenied =>
      'Camera access is required to scan receipts';

  @override
  String get scanningReceipt => 'Reading receipt…';

  @override
  String get scanUnavailable =>
      'Receipt recognition isn\'t available on this device';

  @override
  String get qrNotFiscal => 'This QR code isn\'t a supported fiscal receipt';

  @override
  String get transfer => 'Transfer';

  @override
  String get transactionDetails => 'Transaction details';

  @override
  String get nameLabel => 'Name';

  @override
  String get categoryLabel => 'Category';

  @override
  String get amountLabel => 'Amount';

  @override
  String get dateLabel => 'Date';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get undo => 'Undo';

  @override
  String get accountsTotalBalance => 'Total balance';

  @override
  String get accountsSectionTitle => 'Accounts';

  @override
  String get noAccounts => 'No accounts yet.\nTap + to add one.';

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountName => 'Account name';

  @override
  String get accountNameRequired => 'Enter a name';

  @override
  String get accountBalance => 'Balance';

  @override
  String get colorLabel => 'Color';

  @override
  String get accountInUse =>
      'This account has transactions and can\'t be deleted';

  @override
  String get accountSaveFailed => 'Couldn\'t save the account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String deleteAccountConfirm(String name) {
    return 'Delete «$name»?';
  }

  @override
  String get accountLabel => 'Account';

  @override
  String get targetAccountLabel => 'Destination account';

  @override
  String get createAccountFirst => 'Create an account first';

  @override
  String get saveFailed => 'Couldn\'t save. Please try again.';

  @override
  String budgetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String budgetOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String spentThisMonth(String amount) {
    return 'Spent this month: $amount';
  }

  @override
  String budgetsSummary(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String get copyFromPreviousMonth => 'Copy limits from previous month';

  @override
  String get limitsCopied => 'Limits copied';

  @override
  String get nothingToCopy => 'No new limits to copy';

  @override
  String get limitDeleted => 'Limit deleted';

  @override
  String get noExpenseCategories => 'No expense categories yet';

  @override
  String get currencyChangeNote =>
      'Amounts are not converted: only the currency symbol changes.';

  @override
  String get search => 'Search transactions...';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockSubtitle =>
      'Ask for Face ID, fingerprint or device passcode when opening the app';

  @override
  String get appLockUnavailable =>
      'Set up a screen lock or biometrics on your device first';

  @override
  String get unlockReason => 'Unlock Lumina';

  @override
  String get unlock => 'Unlock';

  @override
  String get editRecurring => 'Edit recurring payment';

  @override
  String get recurringDeleted => 'Recurring payment deleted';

  @override
  String get recurringShortMonthNote =>
      'In shorter months it is charged on the last day';

  @override
  String recurringMonthlyExpenses(String amount) {
    return 'Monthly expenses: $amount';
  }

  @override
  String recurringMonthlyIncome(String amount) {
    return 'Monthly income: $amount';
  }

  @override
  String get showBalance => 'Show balance';

  @override
  String get hideBalance => 'Hide balance';

  @override
  String get details => 'Details';

  @override
  String get categoryName => 'CATEGORY NAME';

  @override
  String get categoryNameHint => 'Category name';

  @override
  String get navHome => 'Home';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get analyticsEmptyHint =>
      'Add an expense to see where your money goes';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get totalOnAccounts => 'Total balance';

  @override
  String get monthResult => 'Month result';

  @override
  String get safeToSpendToday => 'Safe to spend today';

  @override
  String get spendingFasterThanPlanned =>
      'You\'re spending faster than planned';

  @override
  String get setLimitHint =>
      'Set a monthly limit to see how much you can spend each day';

  @override
  String get limitUsedUp => 'Monthly limit is used up';

  @override
  String daysLeftInMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
    );
    return '$_temp0';
  }

  @override
  String get limitLeft => 'Left in the limit';

  @override
  String transactionAdded(String details) {
    return 'Added: $details';
  }

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSubtitle => 'Save or restore all your data';

  @override
  String get backupCreate => 'Create backup';

  @override
  String get backupCreateHint =>
      'A file with all transactions, accounts and settings';

  @override
  String get backupRestore => 'Restore from file';

  @override
  String get backupRestoreHint => 'Replaces the data on this device';

  @override
  String get backupUndo => 'Bring back data from before restore';

  @override
  String get backupRestoreConfirmTitle => 'Replace all data?';

  @override
  String get backupRestoreConfirmAction => 'Replace';

  @override
  String get backupRestored => 'Data restored';

  @override
  String get backupUndone => 'Previous data is back';

  @override
  String get backupInvalidFile =>
      'This is not a Lumina backup or the file is damaged';

  @override
  String get backupNewerVersion =>
      'This backup is from a newer Lumina. Please update the app';

  @override
  String get backupFailed => 'Something went wrong. Please try again';

  @override
  String backupRestoreConfirmBody(String date, String count) {
    return 'Backup from $date, transactions: $count. Current data will be replaced. We keep a copy of it, so you can undo this.';
  }

  @override
  String get analyticsSpent => 'Spent';

  @override
  String get analyticsPerDay => 'Per day';

  @override
  String get analyticsVsLastMonth => 'Change';

  @override
  String insightCategoryGrew(String category, String percent) {
    return 'Spending on «$category» is up $percent% vs last month.';
  }

  @override
  String insightCategoryDropped(String category, String percent) {
    return 'Nice: $percent% less on «$category» than last month.';
  }

  @override
  String get budgetAlertMonthlyReached => 'Monthly limit is used up';

  @override
  String budgetAlertMonthlyWarning(String percent) {
    return '$percent% of the monthly limit used';
  }

  @override
  String budgetAlertCategoryWarning(String category, String percent) {
    return '«$category»: $percent% of the budget used';
  }

  @override
  String budgetAlertCategoryReached(String category) {
    return '«$category»: budget is used up';
  }

  @override
  String get onbWelcomeTitle => 'Your money, under control';

  @override
  String get onbWelcomeSubtitle =>
      'Lumina shows how much you can spend each day. No spreadsheets, no complex setup.';

  @override
  String get onbFeatureDaily => 'Your daily allowance right on the home screen';

  @override
  String get onbFeatureFast => 'Add an expense in 3 seconds';

  @override
  String get onbFeaturePrivate =>
      'Your data stays on this device, backup in one tap';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbNext => 'Next';

  @override
  String get onbSkip => 'Skip';

  @override
  String get onbBalanceTitle => 'How much money do you have now?';

  @override
  String get onbBalanceSubtitle =>
      'Enter your balances, Lumina will keep track from here. You can change this later.';

  @override
  String get onbCurrency => 'Currency';

  @override
  String get accountNameCard => 'Card';

  @override
  String get accountNameCash => 'Cash';

  @override
  String get onbLimitTitle => 'How much do you want to spend per month?';

  @override
  String get onbLimitSubtitle =>
      'We\'ll show what you can spend each day and warn you if you speed up.';

  @override
  String onbPerDay(String amount) {
    return '≈ $amount per day';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get monoTitle => 'Monobank';

  @override
  String get monoNotConnected => 'Connect to import transactions automatically';

  @override
  String get monoIntro =>
      'Card transactions will appear in Lumina by themselves, no manual entry.';

  @override
  String get monoStep1 => 'Open api.monobank.ua in a browser';

  @override
  String get monoStep2 => 'Scan the QR code with the Monobank app';

  @override
  String get monoStep3 => 'Copy the token and paste it here';

  @override
  String get monoTokenHint => 'Token';

  @override
  String get monoPaste => 'Paste';

  @override
  String get monoConnect => 'Connect';

  @override
  String get monoSecurityNote =>
      'The token only lets the app read your statement — it cannot move money. It is kept in the phone’s secure storage.';

  @override
  String get monoChooseCard => 'Choose a card';

  @override
  String get monoNoCards => 'Monobank has no cards in the selected currency';

  @override
  String get monoInvalidToken =>
      'The token didn\'t work. Make sure you copied all of it';

  @override
  String get monoRateLimited =>
      'Monobank allows one request per minute. Please try a bit later';

  @override
  String get monoNetworkError =>
      'No connection to Monobank. Check your internet';

  @override
  String get monoSyncNow => 'Sync now';

  @override
  String get monoNeverSynced => 'Not synced yet';

  @override
  String get monoNothingNew => 'No new transactions';

  @override
  String get monoFirstSyncSoon =>
      'Transactions will start loading automatically in a minute';

  @override
  String get monoDisconnect => 'Disconnect';

  @override
  String get monoDisconnectConfirm =>
      'Disconnect Monobank? Imported transactions and the account will stay.';

  @override
  String get monoAutoNote => 'Also updates when you pull down the home screen.';

  @override
  String monoConnectedAs(String card) {
    return 'Connected: $card';
  }

  @override
  String monoWait(String seconds) {
    return 'Available in $seconds s';
  }

  @override
  String monoLastSync(String time) {
    return 'Updated: $time';
  }

  @override
  String monoImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions added',
      one: '$count transaction added',
    );
    return '$_temp0';
  }

  @override
  String get proTitle => 'Lumina Pro';

  @override
  String get proSubtitle => 'Let your finances run themselves';

  @override
  String get proFeatureMono => 'Monobank sync';

  @override
  String get proFeatureMonoHint => 'Card transactions appear by themselves';

  @override
  String get proFeatureReceipts => 'Receipt scanner';

  @override
  String get proFeatureReceiptsHint =>
      'Scan a receipt — items are added for you';

  @override
  String get proFeatureBudgets => 'Category budgets';

  @override
  String get proFeatureBudgetsHint => 'A limit for each category with alerts';

  @override
  String get proFeatureBackup => 'Backups and Excel export';

  @override
  String get proFeatureBackupHint => 'Your data, safe and portable';

  @override
  String get proMonthly => 'Monthly';

  @override
  String get proYearly => 'Yearly';

  @override
  String get proLifetime => 'Forever';

  @override
  String get proFreeTrial => 'Free trial';

  @override
  String get proContinue => 'Continue';

  @override
  String get proRestore => 'Restore purchases';

  @override
  String get proRestored => 'Purchases restored';

  @override
  String get proNothingToRestore => 'No active purchases found';

  @override
  String get proActive => 'Pro is active';

  @override
  String get proActiveHint => 'Thank you for supporting Lumina!';

  @override
  String get proUnavailable =>
      'Purchases are unavailable right now. Please try later';

  @override
  String get proPurchaseFailed =>
      'Couldn\'t complete the purchase. No money was charged';

  @override
  String get proThanks => 'Thank you! Pro is on';

  @override
  String get proLegal =>
      'Subscriptions renew automatically. You can cancel anytime in your store settings.';

  @override
  String get proSettingsTitle => 'Upgrade to Pro';

  @override
  String get proSettingsHint => 'Monobank, receipts, budgets, backups';

  @override
  String proPerMonth(String price) {
    return '$price / month';
  }

  @override
  String proPerYear(String price) {
    return '$price / year';
  }

  @override
  String proSave(String percent) {
    return 'Save $percent%';
  }

  @override
  String proYearlyMonthly(String price) {
    return 'just $price / month';
  }

  @override
  String get legalPrivacy => 'Privacy Policy';

  @override
  String get legalTerms => 'Terms of Use';

  @override
  String get proFeatureReceiptsHintQr =>
      'Scan the receipt QR code — the purchase is added for you';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get reviewAccessTitle => 'Access code';

  @override
  String get reviewAccessHint => 'Enter the code';

  @override
  String get reviewAccessApply => 'Apply';

  @override
  String get reviewAccessDone => 'Pro is now unlocked on this device';

  @override
  String get reviewAccessWrong => 'Invalid code';

  @override
  String addTodayAfter(String amount) {
    return 'Left for today after this: $amount';
  }

  @override
  String get addTodayLimitReached => 'This uses up today\'s allowance';

  @override
  String get navSettings => 'Settings';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get reportProblemHint => 'Email the developer — we read every message';

  @override
  String get reportProblemSubject => 'Lumina: problem report';

  @override
  String get reportProblemBody => 'What happened and what did you expect?';

  @override
  String reportProblemNoMail(String email) {
    return 'No mail app found. Write to us: $email';
  }

  @override
  String monoAutoAdded(int count) {
    return 'Monobank: $count new operations added';
  }

  @override
  String get dashMonoTitle => 'Connect Monobank';

  @override
  String get dashMonoHint => 'Card purchases will record themselves';

  @override
  String get historyViewList => 'List';

  @override
  String get historyViewCalendar => 'Calendar';

  @override
  String get historyViewTable => 'Table';

  @override
  String get reminderTitle => 'Reminder';

  @override
  String get reminderHintOff => 'Evening, if nothing is logged';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderNotifTitle => 'How was your day? 👀';

  @override
  String get reminderNotifBody => 'Log your spending — it takes 10 seconds';

  @override
  String get reminderPermissionDenied =>
      'Allow notifications for Lumina in your phone settings';

  @override
  String get reminderPromptTitle => 'Remind you in the evening?';

  @override
  String get reminderPromptHint =>
      'One notification, only on days you haven\'t logged anything';

  @override
  String get reminderPromptEnable => 'Turn on';

  @override
  String reminderHintOn(String time) {
    return 'Daily at $time if nothing is logged';
  }

  @override
  String reminderEnabled(String time) {
    return 'Reminder at $time is on';
  }

  @override
  String streakBudget(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days within limit',
      one: '$count day within limit',
    );
    return '$_temp0';
  }

  @override
  String streakLogging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row with entries',
      one: '$count day in a row with entries',
    );
    return '$_temp0';
  }

  @override
  String streakMilestoneBudget(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days within limit!',
      one: '$count day within limit!',
    );
    return '$_temp0';
  }

  @override
  String streakMilestoneLogging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row!',
      one: '$count day in a row!',
    );
    return '$_temp0';
  }

  @override
  String get streakMilestoneBody => 'No overspending — keep it up.';

  @override
  String get streakInfoTitle => 'Streak';

  @override
  String get streakInfoBudget =>
      'A day counts when you spend no more than the daily norm: your monthly limit divided by the days in the month. Today counts in the evening.';

  @override
  String get streakInfoLogging =>
      'Days in a row when you logged something. Set a monthly limit and the streak will count days without overspending.';

  @override
  String get legalPrivacyShort => 'Privacy';
}
