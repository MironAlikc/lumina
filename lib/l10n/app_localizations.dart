import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uk')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Lumina'**
  String get appName;

  /// No description provided for @pureBalance.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get pureBalance;

  /// No description provided for @limit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get limit;

  /// No description provided for @overLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit exceeded'**
  String get overLimit;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recentTransactions;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noTransactionsYet.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet — add your first one'**
  String get noTransactionsYet;

  /// No description provided for @noExpensesForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this period'**
  String get noExpensesForPeriod;

  /// No description provided for @noExpensesForMonth.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month yet'**
  String get noExpensesForMonth;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @expenseFilter.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenseFilter;

  /// No description provided for @incomeFilter.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeFilter;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile settings'**
  String get settingsTitle;

  /// No description provided for @myWallet.
  ///
  /// In en, this message translates to:
  /// **'My wallet'**
  String get myWallet;

  /// No description provided for @localProfile.
  ///
  /// In en, this message translates to:
  /// **'Lumina local profile'**
  String get localProfile;

  /// No description provided for @myAccounts.
  ///
  /// In en, this message translates to:
  /// **'My accounts'**
  String get myAccounts;

  /// No description provided for @budgetManagement.
  ///
  /// In en, this message translates to:
  /// **'Budget management'**
  String get budgetManagement;

  /// No description provided for @monthlyLimit.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get monthlyLimit;

  /// No description provided for @monthlyLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly expense limit to control your budget'**
  String get monthlyLimitLabel;

  /// No description provided for @appSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get appSection;

  /// No description provided for @categoryBudgets.
  ///
  /// In en, this message translates to:
  /// **'Category budgets'**
  String get categoryBudgets;

  /// No description provided for @goalsAndSavings.
  ///
  /// In en, this message translates to:
  /// **'Goals & savings'**
  String get goalsAndSavings;

  /// No description provided for @recurringPayments.
  ///
  /// In en, this message translates to:
  /// **'Recurring payments'**
  String get recurringPayments;

  /// No description provided for @exportToExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportToExcel;

  /// No description provided for @interfaceCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get interfaceCurrency;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get interfaceLanguage;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Transaction date'**
  String get transactionDate;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note…'**
  String get addNote;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @noRecurringPayments.
  ///
  /// In en, this message translates to:
  /// **'No recurring payments.\nTap the button below to add one.'**
  String get noRecurringPayments;

  /// No description provided for @addTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add template'**
  String get addTemplate;

  /// No description provided for @budgetPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get budgetPeriod;

  /// No description provided for @noLimitsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No limits set for this month yet.'**
  String get noLimitsThisMonth;

  /// No description provided for @setCategoryLimit.
  ///
  /// In en, this message translates to:
  /// **'Set a category limit'**
  String get setCategoryLimit;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose category'**
  String get chooseCategory;

  /// No description provided for @saveLimit.
  ///
  /// In en, this message translates to:
  /// **'Save limit'**
  String get saveLimit;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Oops, something went wrong…'**
  String get somethingWentWrong;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @categoryAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists'**
  String get categoryAlreadyExists;

  /// No description provided for @categoryType.
  ///
  /// In en, this message translates to:
  /// **'Category type'**
  String get categoryType;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @incomeType.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get incomeType;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food & drinks'**
  String get catFood;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catEntertainment;

  /// No description provided for @catHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get catHousing;

  /// No description provided for @catIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get catIncome;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @otherCategory.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherCategory;

  /// No description provided for @defaultTransactionName.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get defaultTransactionName;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get amountRequired;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @mon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get sun;

  /// No description provided for @monthlyBudgets.
  ///
  /// In en, this message translates to:
  /// **'Monthly budgets'**
  String get monthlyBudgets;

  /// No description provided for @establishedLimits.
  ///
  /// In en, this message translates to:
  /// **'Set limits'**
  String get establishedLimits;

  /// No description provided for @addLimit.
  ///
  /// In en, this message translates to:
  /// **'Add limit'**
  String get addLimit;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get selectLanguage;

  /// No description provided for @selectCurrency.
  ///
  /// In en, this message translates to:
  /// **'Choose currency'**
  String get selectCurrency;

  /// No description provided for @limitNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get limitNotSet;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Export saved'**
  String get exportSuccess;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export'**
  String get exportFailed;

  /// No description provided for @currencyUah.
  ///
  /// In en, this message translates to:
  /// **'Hryvnia'**
  String get currencyUah;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get currencyUsd;

  /// No description provided for @currencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// No description provided for @insightNoData.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month.'**
  String get insightNoData;

  /// No description provided for @insightTopSpend.
  ///
  /// In en, this message translates to:
  /// **'You spend the most on «{category}» ({percent}% of expenses).'**
  String insightTopSpend(String category, String percent);

  /// No description provided for @analyticsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t calculate analytics.'**
  String get analyticsError;

  /// No description provided for @analyticsCategoriesTab.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get analyticsCategoriesTab;

  /// No description provided for @analyticsTrendTab.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get analyticsTrendTab;

  /// No description provided for @tapToViewTransactions.
  ///
  /// In en, this message translates to:
  /// **'Tap to view transactions'**
  String get tapToViewTransactions;

  /// No description provided for @moreThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% vs last month'**
  String moreThanLastMonth(String percent);

  /// No description provided for @lessThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'-{percent}% vs last month'**
  String lessThanLastMonth(String percent);

  /// No description provided for @topTransactions.
  ///
  /// In en, this message translates to:
  /// **'Top transactions'**
  String get topTransactions;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals & savings'**
  String get goalsTitle;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active goals yet.\nSet a goal — a trip, a car, a safety cushion.'**
  String get goalsEmpty;

  /// No description provided for @goalsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {amount}'**
  String goalsSaved(String amount);

  /// No description provided for @goalsTarget.
  ///
  /// In en, this message translates to:
  /// **'Goal: {amount}'**
  String goalsTarget(String amount);

  /// No description provided for @goalsTopUp.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get goalsTopUp;

  /// No description provided for @goalsNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsNew;

  /// No description provided for @goalsCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalsCreateTitle;

  /// No description provided for @goalsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalsNameHint;

  /// No description provided for @goalsAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Target amount ({symbol})'**
  String goalsAmountHint(String symbol);

  /// No description provided for @goalsIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get goalsIconLabel;

  /// No description provided for @goalsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalsCreate;

  /// No description provided for @goalsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get goalsCancel;

  /// No description provided for @goalsDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to «{title}»'**
  String goalsDepositTitle(String title);

  /// No description provided for @goalsDepositAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount ({symbol})'**
  String goalsDepositAmount(String symbol);

  /// No description provided for @goalsDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get goalsDeposit;

  /// No description provided for @goalsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete goal?'**
  String get goalsDeleteTitle;

  /// No description provided for @goalsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete «{title}» and its progress?'**
  String goalsDeleteConfirm(String title);

  /// No description provided for @goalsDeleteRefund.
  ///
  /// In en, this message translates to:
  /// **'{amount} has been saved. It will go back to the account:'**
  String goalsDeleteRefund(String amount);

  /// No description provided for @goalsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get goalsDelete;

  /// No description provided for @exportColId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get exportColId;

  /// No description provided for @exportColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exportColDate;

  /// No description provided for @exportColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get exportColName;

  /// No description provided for @exportColCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exportColCategory;

  /// No description provided for @exportColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get exportColAmount;

  /// No description provided for @exportColType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get exportColType;

  /// No description provided for @exportNoCategory.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get exportNoCategory;

  /// No description provided for @exportShareText.
  ///
  /// In en, this message translates to:
  /// **'Lumina report for {month}.{year}'**
  String exportShareText(String month, String year);

  /// No description provided for @matrixIncomeTotal.
  ///
  /// In en, this message translates to:
  /// **'Income total'**
  String get matrixIncomeTotal;

  /// No description provided for @matrixExpenseTotal.
  ///
  /// In en, this message translates to:
  /// **'Expense total'**
  String get matrixExpenseTotal;

  /// No description provided for @matrixNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get matrixNet;

  /// No description provided for @scanReceipt.
  ///
  /// In en, this message translates to:
  /// **'Scan receipt'**
  String get scanReceipt;

  /// No description provided for @scanFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get scanFromCamera;

  /// No description provided for @scanFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get scanFromGallery;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan fiscal QR'**
  String get scanQrCode;

  /// No description provided for @scanReceiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get scanReceiptTitle;

  /// No description provided for @confirmReceipt.
  ///
  /// In en, this message translates to:
  /// **'Add to history'**
  String get confirmReceipt;

  /// No description provided for @merchantHint.
  ///
  /// In en, this message translates to:
  /// **'Store or note'**
  String get merchantHint;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the receipt. Try a clearer photo.'**
  String get scanFailed;

  /// No description provided for @scanNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No amount found. Enter it manually.'**
  String get scanNothingFound;

  /// No description provided for @receiptLines.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get receiptLines;

  /// No description provided for @permissionCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is required to scan receipts'**
  String get permissionCameraDenied;

  /// No description provided for @scanningReceipt.
  ///
  /// In en, this message translates to:
  /// **'Reading receipt…'**
  String get scanningReceipt;

  /// No description provided for @scanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Receipt recognition isn\'t available on this device'**
  String get scanUnavailable;

  /// No description provided for @qrNotFiscal.
  ///
  /// In en, this message translates to:
  /// **'This QR code isn\'t a supported fiscal receipt'**
  String get qrNotFiscal;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @transactionDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get transactionDetails;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @accountsTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get accountsTotalBalance;

  /// No description provided for @accountsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsSectionTitle;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet.\nTap + to add one.'**
  String get noAccounts;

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
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get accountNameRequired;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get accountBalance;

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorLabel;

  /// No description provided for @accountInUse.
  ///
  /// In en, this message translates to:
  /// **'This account has transactions and can\'t be deleted'**
  String get accountInUse;

  /// No description provided for @accountSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the account'**
  String get accountSaveFailed;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete «{name}»?'**
  String deleteAccountConfirm(String name);

  /// No description provided for @accountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountLabel;

  /// No description provided for @targetAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Destination account'**
  String get targetAccountLabel;

  /// No description provided for @createAccountFirst.
  ///
  /// In en, this message translates to:
  /// **'Create an account first'**
  String get createAccountFirst;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Please try again.'**
  String get saveFailed;

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String budgetOver(String amount);

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month: {amount}'**
  String spentThisMonth(String amount);

  /// No description provided for @budgetsSummary.
  ///
  /// In en, this message translates to:
  /// **'Spent {spent} of {limit}'**
  String budgetsSummary(String spent, String limit);

  /// No description provided for @copyFromPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Copy limits from previous month'**
  String get copyFromPreviousMonth;

  /// No description provided for @limitsCopied.
  ///
  /// In en, this message translates to:
  /// **'Limits copied'**
  String get limitsCopied;

  /// No description provided for @nothingToCopy.
  ///
  /// In en, this message translates to:
  /// **'No new limits to copy'**
  String get nothingToCopy;

  /// No description provided for @limitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Limit deleted'**
  String get limitDeleted;

  /// No description provided for @noExpenseCategories.
  ///
  /// In en, this message translates to:
  /// **'No expense categories yet'**
  String get noExpenseCategories;

  /// No description provided for @currencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Amounts are not converted: only the currency symbol changes.'**
  String get currencyChangeNote;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search transactions...'**
  String get search;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID, fingerprint or device passcode when opening the app'**
  String get appLockSubtitle;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock or biometrics on your device first'**
  String get appLockUnavailable;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Lumina'**
  String get unlockReason;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @editRecurring.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring payment'**
  String get editRecurring;

  /// No description provided for @recurringDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recurring payment deleted'**
  String get recurringDeleted;

  /// No description provided for @recurringShortMonthNote.
  ///
  /// In en, this message translates to:
  /// **'In shorter months it is charged on the last day'**
  String get recurringShortMonthNote;

  /// No description provided for @recurringMonthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'Monthly expenses: {amount}'**
  String recurringMonthlyExpenses(String amount);

  /// No description provided for @recurringMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Monthly income: {amount}'**
  String recurringMonthlyIncome(String amount);

  /// No description provided for @showBalance.
  ///
  /// In en, this message translates to:
  /// **'Show balance'**
  String get showBalance;

  /// No description provided for @hideBalance.
  ///
  /// In en, this message translates to:
  /// **'Hide balance'**
  String get hideBalance;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY NAME'**
  String get categoryName;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get navAnalytics;

  /// No description provided for @analyticsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add an expense to see where your money goes'**
  String get analyticsEmptyHint;

  /// No description provided for @previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get previousYear;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get nextYear;

  /// No description provided for @totalOnAccounts.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalOnAccounts;

  /// No description provided for @monthResult.
  ///
  /// In en, this message translates to:
  /// **'Month result'**
  String get monthResult;

  /// No description provided for @safeToSpendToday.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend today'**
  String get safeToSpendToday;

  /// No description provided for @spendingFasterThanPlanned.
  ///
  /// In en, this message translates to:
  /// **'You\'re spending faster than planned'**
  String get spendingFasterThanPlanned;

  /// No description provided for @setLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit to see how much you can spend each day'**
  String get setLimitHint;

  /// No description provided for @limitUsedUp.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit is used up'**
  String get limitUsedUp;

  /// No description provided for @daysLeftInMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day left} other{{count} days left}}'**
  String daysLeftInMonth(int count);

  /// No description provided for @limitLeft.
  ///
  /// In en, this message translates to:
  /// **'Left in the limit'**
  String get limitLeft;

  /// No description provided for @transactionAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {details}'**
  String transactionAdded(String details);

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save or restore all your data'**
  String get backupSubtitle;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get backupCreate;

  /// No description provided for @backupCreateHint.
  ///
  /// In en, this message translates to:
  /// **'A file with all transactions, accounts and settings'**
  String get backupCreateHint;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces the data on this device'**
  String get backupRestoreHint;

  /// No description provided for @backupUndo.
  ///
  /// In en, this message translates to:
  /// **'Bring back data from before restore'**
  String get backupUndo;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupRestoreConfirmAction;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Data restored'**
  String get backupRestored;

  /// No description provided for @backupUndone.
  ///
  /// In en, this message translates to:
  /// **'Previous data is back'**
  String get backupUndone;

  /// No description provided for @backupInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a Lumina backup or the file is damaged'**
  String get backupInvalidFile;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer Lumina. Please update the app'**
  String get backupNewerVersion;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again'**
  String get backupFailed;

  /// No description provided for @backupRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}, transactions: {count}. Current data will be replaced. We keep a copy of it, so you can undo this.'**
  String backupRestoreConfirmBody(String date, String count);

  /// No description provided for @analyticsSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get analyticsSpent;

  /// No description provided for @analyticsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get analyticsPerDay;

  /// No description provided for @analyticsVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get analyticsVsLastMonth;

  /// No description provided for @insightCategoryGrew.
  ///
  /// In en, this message translates to:
  /// **'Spending on «{category}» is up {percent}% vs last month.'**
  String insightCategoryGrew(String category, String percent);

  /// No description provided for @insightCategoryDropped.
  ///
  /// In en, this message translates to:
  /// **'Nice: {percent}% less on «{category}» than last month.'**
  String insightCategoryDropped(String category, String percent);

  /// No description provided for @budgetAlertMonthlyReached.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit is used up'**
  String get budgetAlertMonthlyReached;

  /// No description provided for @budgetAlertMonthlyWarning.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the monthly limit used'**
  String budgetAlertMonthlyWarning(String percent);

  /// No description provided for @budgetAlertCategoryWarning.
  ///
  /// In en, this message translates to:
  /// **'«{category}»: {percent}% of the budget used'**
  String budgetAlertCategoryWarning(String category, String percent);

  /// No description provided for @budgetAlertCategoryReached.
  ///
  /// In en, this message translates to:
  /// **'«{category}»: budget is used up'**
  String budgetAlertCategoryReached(String category);

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, under control'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lumina shows how much you can spend each day. No spreadsheets, no complex setup.'**
  String get onbWelcomeSubtitle;

  /// No description provided for @onbFeatureDaily.
  ///
  /// In en, this message translates to:
  /// **'Your daily allowance right on the home screen'**
  String get onbFeatureDaily;

  /// No description provided for @onbFeatureFast.
  ///
  /// In en, this message translates to:
  /// **'Add an expense in 3 seconds'**
  String get onbFeatureFast;

  /// No description provided for @onbFeaturePrivate.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this device, backup in one tap'**
  String get onbFeaturePrivate;

  /// No description provided for @onbStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onbStart;

  /// No description provided for @onbNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onbNext;

  /// No description provided for @onbSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onbSkip;

  /// No description provided for @onbBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'How much money do you have now?'**
  String get onbBalanceTitle;

  /// No description provided for @onbBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your balances, Lumina will keep track from here. You can change this later.'**
  String get onbBalanceSubtitle;

  /// No description provided for @onbCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get onbCurrency;

  /// No description provided for @accountNameCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountNameCard;

  /// No description provided for @accountNameCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountNameCash;

  /// No description provided for @onbLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'How much do you want to spend per month?'**
  String get onbLimitTitle;

  /// No description provided for @onbLimitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll show what you can spend each day and warn you if you speed up.'**
  String get onbLimitSubtitle;

  /// No description provided for @onbPerDay.
  ///
  /// In en, this message translates to:
  /// **'≈ {amount} per day'**
  String onbPerDay(String amount);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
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

  /// No description provided for @monoTitle.
  ///
  /// In en, this message translates to:
  /// **'Monobank'**
  String get monoTitle;

  /// No description provided for @monoNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect to import transactions automatically'**
  String get monoNotConnected;

  /// No description provided for @monoIntro.
  ///
  /// In en, this message translates to:
  /// **'Card transactions will appear in Lumina by themselves, no manual entry.'**
  String get monoIntro;

  /// No description provided for @monoStep1.
  ///
  /// In en, this message translates to:
  /// **'Open api.monobank.ua in a browser'**
  String get monoStep1;

  /// No description provided for @monoStep2.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code with the Monobank app'**
  String get monoStep2;

  /// No description provided for @monoStep3.
  ///
  /// In en, this message translates to:
  /// **'Copy the token and paste it here'**
  String get monoStep3;

  /// No description provided for @monoTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get monoTokenHint;

  /// No description provided for @monoPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get monoPaste;

  /// No description provided for @monoConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get monoConnect;

  /// No description provided for @monoSecurityNote.
  ///
  /// In en, this message translates to:
  /// **'The token only lets the app read your statement — it cannot move money. It is kept in the phone’s secure storage.'**
  String get monoSecurityNote;

  /// No description provided for @monoChooseCard.
  ///
  /// In en, this message translates to:
  /// **'Choose a card'**
  String get monoChooseCard;

  /// No description provided for @monoNoCards.
  ///
  /// In en, this message translates to:
  /// **'Monobank has no cards in the selected currency'**
  String get monoNoCards;

  /// No description provided for @monoInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'The token didn\'t work. Make sure you copied all of it'**
  String get monoInvalidToken;

  /// No description provided for @monoRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Monobank allows one request per minute. Please try a bit later'**
  String get monoRateLimited;

  /// No description provided for @monoNetworkError.
  ///
  /// In en, this message translates to:
  /// **'No connection to Monobank. Check your internet'**
  String get monoNetworkError;

  /// No description provided for @monoSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get monoSyncNow;

  /// No description provided for @monoNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get monoNeverSynced;

  /// No description provided for @monoNothingNew.
  ///
  /// In en, this message translates to:
  /// **'No new transactions'**
  String get monoNothingNew;

  /// No description provided for @monoFirstSyncSoon.
  ///
  /// In en, this message translates to:
  /// **'Transactions will start loading automatically in a minute'**
  String get monoFirstSyncSoon;

  /// No description provided for @monoDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get monoDisconnect;

  /// No description provided for @monoDisconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Monobank? Imported transactions and the account will stay.'**
  String get monoDisconnectConfirm;

  /// No description provided for @monoAutoNote.
  ///
  /// In en, this message translates to:
  /// **'Also updates when you pull down the home screen.'**
  String get monoAutoNote;

  /// No description provided for @monoConnectedAs.
  ///
  /// In en, this message translates to:
  /// **'Connected: {card}'**
  String monoConnectedAs(String card);

  /// No description provided for @monoWait.
  ///
  /// In en, this message translates to:
  /// **'Available in {seconds} s'**
  String monoWait(String seconds);

  /// No description provided for @monoLastSync.
  ///
  /// In en, this message translates to:
  /// **'Updated: {time}'**
  String monoLastSync(String time);

  /// No description provided for @monoImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} transaction added} other{{count} transactions added}}'**
  String monoImported(int count);

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Lumina Pro'**
  String get proTitle;

  /// No description provided for @proSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let your finances run themselves'**
  String get proSubtitle;

  /// No description provided for @proFeatureMono.
  ///
  /// In en, this message translates to:
  /// **'Monobank sync'**
  String get proFeatureMono;

  /// No description provided for @proFeatureMonoHint.
  ///
  /// In en, this message translates to:
  /// **'Card transactions appear by themselves'**
  String get proFeatureMonoHint;

  /// No description provided for @proFeatureReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanner'**
  String get proFeatureReceipts;

  /// No description provided for @proFeatureReceiptsHint.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt — items are added for you'**
  String get proFeatureReceiptsHint;

  /// No description provided for @proFeatureBudgets.
  ///
  /// In en, this message translates to:
  /// **'Category budgets'**
  String get proFeatureBudgets;

  /// No description provided for @proFeatureBudgetsHint.
  ///
  /// In en, this message translates to:
  /// **'A limit for each category with alerts'**
  String get proFeatureBudgetsHint;

  /// No description provided for @proFeatureBackup.
  ///
  /// In en, this message translates to:
  /// **'Backups and Excel export'**
  String get proFeatureBackup;

  /// No description provided for @proFeatureBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Your data, safe and portable'**
  String get proFeatureBackupHint;

  /// No description provided for @proMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get proMonthly;

  /// No description provided for @proYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get proYearly;

  /// No description provided for @proLifetime.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get proLifetime;

  /// No description provided for @proFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get proFreeTrial;

  /// No description provided for @proContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proContinue;

  /// No description provided for @proRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get proRestore;

  /// No description provided for @proRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get proRestored;

  /// No description provided for @proNothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No active purchases found'**
  String get proNothingToRestore;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active'**
  String get proActive;

  /// No description provided for @proActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Thank you for supporting Lumina!'**
  String get proActiveHint;

  /// No description provided for @proUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Purchases are unavailable right now. Please try later'**
  String get proUnavailable;

  /// No description provided for @proPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the purchase. No money was charged'**
  String get proPurchaseFailed;

  /// No description provided for @proThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Pro is on'**
  String get proThanks;

  /// No description provided for @proLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically. You can cancel anytime in your store settings.'**
  String get proLegal;

  /// No description provided for @proSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get proSettingsTitle;

  /// No description provided for @proSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Monobank, receipts, budgets, backups'**
  String get proSettingsHint;

  /// No description provided for @proPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{price} / month'**
  String proPerMonth(String price);

  /// No description provided for @proPerYear.
  ///
  /// In en, this message translates to:
  /// **'{price} / year'**
  String proPerYear(String price);

  /// No description provided for @proSave.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String proSave(String percent);

  /// No description provided for @proYearlyMonthly.
  ///
  /// In en, this message translates to:
  /// **'just {price} / month'**
  String proYearlyMonthly(String price);

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTerms;

  /// No description provided for @proFeatureReceiptsHintQr.
  ///
  /// In en, this message translates to:
  /// **'Scan the receipt QR code — the purchase is added for you'**
  String get proFeatureReceiptsHintQr;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @reviewAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Access code'**
  String get reviewAccessTitle;

  /// No description provided for @reviewAccessHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get reviewAccessHint;

  /// No description provided for @reviewAccessApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get reviewAccessApply;

  /// No description provided for @reviewAccessDone.
  ///
  /// In en, this message translates to:
  /// **'Pro is now unlocked on this device'**
  String get reviewAccessDone;

  /// No description provided for @reviewAccessWrong.
  ///
  /// In en, this message translates to:
  /// **'Invalid code'**
  String get reviewAccessWrong;

  /// No description provided for @addTodayAfter.
  ///
  /// In en, this message translates to:
  /// **'Left for today after this: {amount}'**
  String addTodayAfter(String amount);

  /// No description provided for @addTodayLimitReached.
  ///
  /// In en, this message translates to:
  /// **'This uses up today\'s allowance'**
  String get addTodayLimitReached;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @reportProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Email the developer — we read every message'**
  String get reportProblemHint;

  /// No description provided for @reportProblemSubject.
  ///
  /// In en, this message translates to:
  /// **'Lumina: problem report'**
  String get reportProblemSubject;

  /// No description provided for @reportProblemBody.
  ///
  /// In en, this message translates to:
  /// **'What happened and what did you expect?'**
  String get reportProblemBody;

  /// No description provided for @reportProblemNoMail.
  ///
  /// In en, this message translates to:
  /// **'No mail app found. Write to us: {email}'**
  String reportProblemNoMail(String email);

  /// No description provided for @monoAutoAdded.
  ///
  /// In en, this message translates to:
  /// **'Monobank: {count} new operations added'**
  String monoAutoAdded(int count);

  /// No description provided for @dashMonoTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Monobank'**
  String get dashMonoTitle;

  /// No description provided for @dashMonoHint.
  ///
  /// In en, this message translates to:
  /// **'Card purchases will record themselves'**
  String get dashMonoHint;

  /// No description provided for @historyViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get historyViewList;

  /// No description provided for @historyViewCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get historyViewCalendar;

  /// No description provided for @historyViewTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get historyViewTable;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderTitle;

  /// No description provided for @reminderHintOff.
  ///
  /// In en, this message translates to:
  /// **'Evening, if nothing is logged'**
  String get reminderHintOff;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day? 👀'**
  String get reminderNotifTitle;

  /// No description provided for @reminderNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Log your spending — it takes 10 seconds'**
  String get reminderNotifBody;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Lumina in your phone settings'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind you in the evening?'**
  String get reminderPromptTitle;

  /// No description provided for @reminderPromptHint.
  ///
  /// In en, this message translates to:
  /// **'One notification, only on days you haven\'t logged anything'**
  String get reminderPromptHint;

  /// No description provided for @reminderPromptEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get reminderPromptEnable;

  /// No description provided for @reminderHintOn.
  ///
  /// In en, this message translates to:
  /// **'Daily at {time} if nothing is logged'**
  String reminderHintOn(String time);

  /// No description provided for @reminderEnabled.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time} is on'**
  String reminderEnabled(String time);

  /// No description provided for @streakBudget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day within limit} other{{count} days within limit}}'**
  String streakBudget(int count);

  /// No description provided for @streakLogging.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day in a row with entries} other{{count} days in a row with entries}}'**
  String streakLogging(int count);

  /// No description provided for @streakMilestoneBudget.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day within limit!} other{{count} days within limit!}}'**
  String streakMilestoneBudget(int count);

  /// No description provided for @streakMilestoneLogging.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day in a row!} other{{count} days in a row!}}'**
  String streakMilestoneLogging(int count);

  /// No description provided for @streakMilestoneBody.
  ///
  /// In en, this message translates to:
  /// **'No overspending — keep it up.'**
  String get streakMilestoneBody;

  /// No description provided for @streakInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streakInfoTitle;

  /// No description provided for @streakInfoBudget.
  ///
  /// In en, this message translates to:
  /// **'A day counts when you spend no more than the daily norm: your monthly limit divided by the days in the month. Today counts in the evening.'**
  String get streakInfoBudget;

  /// No description provided for @streakInfoLogging.
  ///
  /// In en, this message translates to:
  /// **'Days in a row when you logged something. Set a monthly limit and the streak will count days without overspending.'**
  String get streakInfoLogging;

  /// No description provided for @legalPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacyShort;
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
      <String>['en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
