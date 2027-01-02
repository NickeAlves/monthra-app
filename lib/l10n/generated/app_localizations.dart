import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// Label of the language picker (settings and the public landing page).
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get preferencesLanguage;

  /// Label of the theme picker (System, Light or Dark).
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get preferencesTheme;

  /// Theme option that follows the device's light or dark mode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme option: always light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option: always dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Short brand line on the green panel beside the sign-in forms (desktop).
  ///
  /// In en, this message translates to:
  /// **'Your finances, month by month.'**
  String get authTagline;

  /// Title of the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInTitle;

  /// Line under the sign-in title.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get authSignInSubtitle;

  /// Label of the email address field.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Label of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Help text under a new password field (sign-up, reset).
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get authNewPasswordHint;

  /// Accessible label of the eye button that reveals the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// Accessible label of the eye button that hides the password again.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// Link from the sign-in page to the password reset request.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotPasswordLink;

  /// Button that submits the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// Text before the link to sign up, on the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'New to Monthra?'**
  String get authNoAccount;

  /// Link from the sign-in page to the sign-up page.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccountLink;

  /// Text before the link to sign in, on the sign-up page.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// Notice on the sign-in page after the session ran out or was revoked.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get authNoticeSessionExpired;

  /// Notice on the sign-in page after a password reset (every session was signed out).
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one.'**
  String get authNoticePasswordReset;

  /// Notice on the sign-in page when the two-step challenge expired or ran out of attempts.
  ///
  /// In en, this message translates to:
  /// **'The verification step expired. Sign in again.'**
  String get authNoticeMfaExpired;

  /// Error when signing in with the right password on an unconfirmed address.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email before signing in. The link is in your inbox.'**
  String get authEmailNotVerified;

  /// Button that sends a new confirmation link.
  ///
  /// In en, this message translates to:
  /// **'Resend the email'**
  String get authResendVerification;

  /// Disabled resend button while waiting before another email can be sent.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String authResendIn(int seconds);

  /// Confirmation that a new confirmation link was sent.
  ///
  /// In en, this message translates to:
  /// **'We sent a new link to {email}.'**
  String authVerificationSent(String email);

  /// Title of the second sign-in step.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get authMfaTitle;

  /// Line under the two-step title when asking for an authenticator code.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get authMfaSubtitle;

  /// Label of the 6-digit code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get authMfaCodeLabel;

  /// Line under the two-step title when asking for a recovery code.
  ///
  /// In en, this message translates to:
  /// **'Enter one of your recovery codes. Each one works once.'**
  String get authMfaRecoverySubtitle;

  /// Label of the recovery code field.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get authMfaRecoveryLabel;

  /// Switches the two-step page to a recovery code.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get authMfaUseRecovery;

  /// Switches the two-step page back to an authenticator code.
  ///
  /// In en, this message translates to:
  /// **'Use the authenticator app'**
  String get authMfaUseApp;

  /// Button that submits the two-step code.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authMfaVerifyButton;

  /// Link back to the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// Title of the sign-up page.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// Line under the sign-up title.
  ///
  /// In en, this message translates to:
  /// **'Expenses, income and investments in one place.'**
  String get authRegisterSubtitle;

  /// Label of the display name field (sign-up).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authNameLabel;

  /// Button that submits the sign-up form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterButton;

  /// Title after signing up or asking for a reset link.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authCheckInboxTitle;

  /// Message after signing up.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. It works for 30 minutes. If it doesn\'t arrive, check the spam folder.'**
  String authCheckInboxMessage(String email);

  /// Title of the page that asks for a reset link.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotTitle;

  /// Line under the reset request title.
  ///
  /// In en, this message translates to:
  /// **'Enter your account\'s email and we\'ll send you a link.'**
  String get authForgotSubtitle;

  /// Button that asks for a reset link.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get authForgotButton;

  /// Message after asking for a reset link (the same whether or not the account exists).
  ///
  /// In en, this message translates to:
  /// **'If there is an account for {email}, a reset link is on its way. It works for 15 minutes.'**
  String authForgotSentMessage(String email);

  /// Title of the page opened from the reset link.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get authResetTitle;

  /// Line under the new password title.
  ///
  /// In en, this message translates to:
  /// **'Every device will be signed out.'**
  String get authResetSubtitle;

  /// Button that saves the new password.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get authResetButton;

  /// Title when a reset or confirmation link expired, was used or is broken.
  ///
  /// In en, this message translates to:
  /// **'This link no longer works'**
  String get authLinkInvalidTitle;

  /// Message for a reset link that no longer works.
  ///
  /// In en, this message translates to:
  /// **'It expired or was already used. Ask for a new one.'**
  String get authResetLinkInvalidMessage;

  /// Button from a dead reset link to the reset request page.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new link'**
  String get authRequestNewLink;

  /// Shown while the confirmation link is checked.
  ///
  /// In en, this message translates to:
  /// **'Confirming your email…'**
  String get authVerifyingTitle;

  /// Title after the confirmation link worked.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get authVerifiedTitle;

  /// Message after the confirmation link worked.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Sign in to start.'**
  String get authVerifiedMessage;

  /// Message for a confirmation link that no longer works, above the resend form.
  ///
  /// In en, this message translates to:
  /// **'It expired or was already used. Enter your email to get a new one.'**
  String get authVerifyLinkInvalidMessage;

  /// Button that moves on after a confirmation.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// Title at start-up when the API cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'We can\'t reach Monthra'**
  String get appUnavailableTitle;

  /// Button that tries a failed load again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get appRetry;

  /// Read by screen readers on a button whose request is running, before its label.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get appLoading;

  /// Title of the page for an unknown address.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// Message of the page for an unknown address.
  ///
  /// In en, this message translates to:
  /// **'The address may be wrong, or the page moved.'**
  String get notFoundMessage;

  /// Button from the unknown address page to the start page.
  ///
  /// In en, this message translates to:
  /// **'Go to the start'**
  String get notFoundHome;

  /// Title of the dashboard: a greeting with the person's name.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String dashboardGreeting(String name);

  /// Label of the dashboard button that shows the month before.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get dashboardPreviousMonth;

  /// Label of the dashboard button that shows the month after.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get dashboardNextMonth;

  /// Dashboard button back to the current month, shown while another month shows.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dashboardThisMonth;

  /// Label of the dashboard button that loads the numbers again.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get dashboardRefresh;

  /// Read by screen readers while the dashboard loads (placeholders show).
  ///
  /// In en, this message translates to:
  /// **'Loading the dashboard'**
  String get dashboardLoading;

  /// Title of the dashboard error state.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your dashboard'**
  String get dashboardLoadError;

  /// Title of the dashboard when the person has no account.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get dashboardEmptyTitle;

  /// Message of the dashboard when the person has no account.
  ///
  /// In en, this message translates to:
  /// **'Your month shows up here once you add an account.'**
  String get dashboardEmptyMessage;

  /// Dashboard tile: the net worth of the accounts on a day (a card's debt counts against it).
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get dashboardBalance;

  /// Line under the balance: the day it counts up to.
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String dashboardBalanceOn(String date);

  /// Dashboard tile and chart series: the month's income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get dashboardIncome;

  /// Dashboard tile and chart series: the month's expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get dashboardExpenses;

  /// Dashboard tile: the month's income minus its expenses.
  ///
  /// In en, this message translates to:
  /// **'Month result'**
  String get dashboardNet;

  /// Line under the month result tile.
  ///
  /// In en, this message translates to:
  /// **'Income minus expenses'**
  String get dashboardNetHint;

  /// Line under the income or expenses tile: what recurring entries still add this month.
  ///
  /// In en, this message translates to:
  /// **'{amount} still scheduled'**
  String dashboardScheduled(String amount);

  /// Line under the income or expenses tile when no recurring entry is still due this month.
  ///
  /// In en, this message translates to:
  /// **'Nothing else scheduled'**
  String get dashboardNothingScheduled;

  /// Title of the dashboard section listing the next entries: recurring ones still to be created and entries already saved for a later day.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get dashboardUpcomingTitle;

  /// Description of the coming-up section: how far ahead it looks.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String dashboardUpcomingDescription(int days);

  /// The coming-up section when no entry is due in its window.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up in the next {days} days.'**
  String dashboardUpcomingEmpty(int days);

  /// Link of the coming-up section that opens the transactions page.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardUpcomingSeeAll;

  /// The coming-up section when its entries could not be read; a retry button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load what\'s coming up'**
  String get dashboardUpcomingLoadError;

  /// Accessible label of the coming-up section while its entries load.
  ///
  /// In en, this message translates to:
  /// **'Loading what\'s coming up'**
  String get dashboardUpcomingLoading;

  /// Title of the dashboard card that splits the month by category.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get dashboardByCategory;

  /// Read by screen readers for the expenses/income switch of the category card.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get dashboardCategoryKind;

  /// Category card of the dashboard with no expense in the month.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get dashboardNoExpenses;

  /// Category card of the dashboard with no income in the month.
  ///
  /// In en, this message translates to:
  /// **'No income this month'**
  String get dashboardNoIncome;

  /// The smallest categories of the month together, in the category card.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get dashboardOtherCategories;

  /// Name shown for a category the app could not find (created or deleted meanwhile).
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get dashboardUnknownCategory;

  /// How many transactions a category has in the month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String dashboardEntries(int count);

  /// One part of the category chart, as screen readers read it.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}, {percent}'**
  String dashboardCategoryShare(String name, String amount, String percent);

  /// What screen readers read for the expenses chart; parts lists each category.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category: {parts}'**
  String dashboardExpensesChart(String parts);

  /// What screen readers read for the income chart; parts lists each category.
  ///
  /// In en, this message translates to:
  /// **'Income by category: {parts}'**
  String dashboardIncomeChart(String parts);

  /// Title of the dashboard card with 12 months of income and expenses.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get dashboardCashFlow;

  /// Description of the dashboard cards that show 12 months up to the one shown.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get dashboardLast12Months;

  /// What screen readers read for the 12-month income and expenses chart.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses from {first} to {last}. In {month}: income {income}, expenses {expense}.'**
  String dashboardCashFlowChart(
    String first,
    String last,
    String month,
    String income,
    String expense,
  );

  /// Title of the dashboard card with 12 months of the balance at each month's end.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get dashboardNetWorth;

  /// What screen readers read for the net worth chart: the first and last months with a value.
  ///
  /// In en, this message translates to:
  /// **'Net worth from {first} to {last}: from {start} to {end}.'**
  String dashboardNetWorthChart(
    String first,
    String last,
    String start,
    String end,
  );

  /// Net worth card when every month shown is still to come.
  ///
  /// In en, this message translates to:
  /// **'Months still to come have no net worth yet.'**
  String get dashboardNoNetWorth;

  /// Title of the dashboard card with each account's balance.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get dashboardAccounts;

  /// Badge of an archived account that still holds money (it counts in the balance).
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get dashboardArchived;

  /// Name shown for an account the app could not find (created meanwhile).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get dashboardUnknownAccount;

  /// Account type: a checking account.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get accountTypeChecking;

  /// Account type: a savings account.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get accountTypeSavings;

  /// Account type: a credit card.
  ///
  /// In en, this message translates to:
  /// **'Credit card'**
  String get accountTypeCreditCard;

  /// Account type: cash in hand.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// Account type: a brokerage account.
  ///
  /// In en, this message translates to:
  /// **'Brokerage'**
  String get accountTypeBrokerage;

  /// Account type this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTypeOther;

  /// Sign-in error: the email or the password is wrong (never says which).
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorInvalidCredentials;

  /// Error after too many attempts, with the wait the server asked for.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String errorRateLimited(int seconds);

  /// Error after too many attempts, when the server gave no wait.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a moment.'**
  String get errorRateLimitedSoon;

  /// Error when the server asks for a captcha after repeated failures and this build has no captcha to show (no site key).
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a row. Wait a few minutes and try again.'**
  String get errorCaptcha;

  /// Label above the Cloudflare Turnstile widget, also the frame title read by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Security check'**
  String get authCaptchaLabel;

  /// Alert when the server asks for a captcha; the form is sent again by itself once the check passes.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts in a row. Complete the security check below to go on.'**
  String get authCaptchaPrompt;

  /// Alert when the server refused the captcha token (captcha_invalid); a new check starts below.
  ///
  /// In en, this message translates to:
  /// **'The security check wasn\'t accepted. Try it again below.'**
  String get authCaptchaRejected;

  /// Error in place of the captcha widget when it failed to load, above a retry button.
  ///
  /// In en, this message translates to:
  /// **'The security check couldn\'t load. Check your connection and try again.'**
  String get authCaptchaFailed;

  /// Error in place of the captcha widget when the browser or webview cannot run Cloudflare Turnstile.
  ///
  /// In en, this message translates to:
  /// **'This browser can\'t run the security check. Update it or use another one.'**
  String get authCaptchaUnsupported;

  /// Note under the captcha widget while the form waits for it (the send button is off meanwhile).
  ///
  /// In en, this message translates to:
  /// **'Waiting for the security check…'**
  String get authCaptchaHint;

  /// Two-step error: the code is wrong or was already used.
  ///
  /// In en, this message translates to:
  /// **'Wrong or already used code. Wait for the next one.'**
  String get errorMfaCodeInvalid;

  /// Error when the API cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your internet.'**
  String get errorOffline;

  /// Error when the API answered too late.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Try again.'**
  String get errorTimeout;

  /// Error when the API is down or failed.
  ///
  /// In en, this message translates to:
  /// **'The service is unavailable right now. Try again in a moment.'**
  String get errorUnavailable;

  /// Error when the server refused some fields.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get errorCheckFields;

  /// Error for an unexpected failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// Support reference under an unexpected error (the request id).
  ///
  /// In en, this message translates to:
  /// **'Reference: {id}'**
  String errorReference(String id);

  /// Field error: the field is empty.
  ///
  /// In en, this message translates to:
  /// **'Required.'**
  String get errorFieldRequired;

  /// Field error: not an email address.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get errorEmailInvalid;

  /// Field error: the value is not accepted.
  ///
  /// In en, this message translates to:
  /// **'Invalid value.'**
  String get errorFieldInvalid;

  /// Field error: too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters.'**
  String errorTooShort(int min);

  /// Field error: too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most {max} characters.'**
  String errorTooLong(int max);

  /// Field error: the password is in a list of breached passwords.
  ///
  /// In en, this message translates to:
  /// **'This password appeared in data breaches. Choose another one.'**
  String get errorPasswordBreached;

  /// Field error: the authenticator code needs 6 digits.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits.'**
  String get errorMfaCodeFormat;

  /// Label of a button that closes a message or a panel (icon only, read by screen readers).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get appClose;

  /// Title of the settings page (also its menu entry).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Title of the profile card on the settings page.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfileTitle;

  /// Line under the profile card title.
  ///
  /// In en, this message translates to:
  /// **'How Monthra addresses you.'**
  String get settingsProfileDescription;

  /// Label of the display name field on the settings page.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsNameLabel;

  /// Button that saves the display name.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get settingsSaveName;

  /// Message after the display name was saved.
  ///
  /// In en, this message translates to:
  /// **'Name saved.'**
  String get settingsNameSaved;

  /// Label above the account's email address (read-only) on the settings page.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsEmailLabel;

  /// Line under the account's email address: it cannot be changed (no email change flow yet).
  ///
  /// In en, this message translates to:
  /// **'The address you sign in with. It can\'t be changed yet.'**
  String get settingsEmailHint;

  /// Title of the preferences card on the settings page.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferencesTitle;

  /// Line under the preferences card title: the choices sync between devices.
  ///
  /// In en, this message translates to:
  /// **'Saved to your account, on every device.'**
  String get settingsPreferencesDescription;

  /// Line under the language setting: it applies to the interface and the account emails.
  ///
  /// In en, this message translates to:
  /// **'The app and the emails you get.'**
  String get settingsLanguageDescription;

  /// Line under the theme setting.
  ///
  /// In en, this message translates to:
  /// **'System follows your device.'**
  String get settingsThemeDescription;

  /// Label of the default currency setting.
  ///
  /// In en, this message translates to:
  /// **'Default currency'**
  String get settingsCurrencyLabel;

  /// Line under the default currency setting: amounts are never converted.
  ///
  /// In en, this message translates to:
  /// **'Suggested when you add an account.'**
  String get settingsCurrencyDescription;

  /// Label of the switch that turns the budget alert emails on or off.
  ///
  /// In en, this message translates to:
  /// **'Budget alert emails'**
  String get settingsBudgetAlertsLabel;

  /// Line under the budget alerts switch.
  ///
  /// In en, this message translates to:
  /// **'An email when a budget reaches its warning level or its limit.'**
  String get settingsBudgetAlertsDescription;

  /// Title of the message shown when a preference could not be saved (it goes back to the saved value).
  ///
  /// In en, this message translates to:
  /// **'Your change wasn\'t saved'**
  String get settingsSaveFailed;

  /// Name of the currency BRL, with its code.
  ///
  /// In en, this message translates to:
  /// **'Brazilian real (BRL)'**
  String get currencyBrl;

  /// Name of the currency USD, with its code.
  ///
  /// In en, this message translates to:
  /// **'US dollar (USD)'**
  String get currencyUsd;

  /// Name of the currency EUR, with its code.
  ///
  /// In en, this message translates to:
  /// **'Euro (EUR)'**
  String get currencyEur;

  /// Menu entry of the dashboard (the start page).
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Menu entry of the settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Last entry of the phone's bottom bar: opens a list with the other pages and signing out.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// Name of the app's menu for screen readers (sidebar or bottom bar).
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get shellNavigationLabel;

  /// Button that signs out.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get shellSignOut;

  /// Title of the message shown when signing out failed on the web (the session stays).
  ///
  /// In en, this message translates to:
  /// **'You\'re still signed in'**
  String get shellSignOutFailed;

  /// Link to the design system catalog (development and staging builds only).
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get shellDesignSystem;

  /// Read by screen readers for the account avatar of the collapsed sidebar.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String shellSignedInAs(String name);

  /// Title of the settings card with the password and two-step verification.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurityTitle;

  /// Description of the security card in the settings.
  ///
  /// In en, this message translates to:
  /// **'Your password and two-step verification.'**
  String get settingsSecurityDescription;

  /// Title of the password row in the security settings.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get settingsPasswordLabel;

  /// Description of the password row: a change signs out the other devices.
  ///
  /// In en, this message translates to:
  /// **'Changing it signs out your other sessions.'**
  String get settingsPasswordDescription;

  /// Button of the password row, and title of the page that changes it.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsPasswordChange;

  /// Description under the title of the change password page.
  ///
  /// In en, this message translates to:
  /// **'Type your current password, then the new one.'**
  String get passwordPageDescription;

  /// Label of the field with the password in use now.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrentLabel;

  /// Label of the field with the password to set.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNewLabel;

  /// Button that sets the new password.
  ///
  /// In en, this message translates to:
  /// **'Save new password'**
  String get passwordSubmit;

  /// Message after the password was changed.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// Second line of the message after the password was changed.
  ///
  /// In en, this message translates to:
  /// **'Your other sessions were signed out.'**
  String get passwordChangedDescription;

  /// Error under a password field asked again before a sensitive change, when it is wrong.
  ///
  /// In en, this message translates to:
  /// **'That is not your current password.'**
  String get errorPasswordIncorrect;

  /// Title of the two-step verification row in the security settings.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get settingsMfaLabel;

  /// Badge beside the two-step verification title when it is on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsMfaOn;

  /// Badge beside the two-step verification title when it is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsMfaOff;

  /// Description of the two-step verification row while it is on.
  ///
  /// In en, this message translates to:
  /// **'Signing in also asks for a code from your authenticator app.'**
  String get settingsMfaOnDescription;

  /// Description of the two-step verification row while it is off.
  ///
  /// In en, this message translates to:
  /// **'Ask for a code from an authenticator app when signing in, besides the password.'**
  String get settingsMfaOffDescription;

  /// Button that starts turning two-step verification on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get settingsMfaTurnOn;

  /// Button that leads to turning two-step verification off.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get settingsMfaTurnOff;

  /// Title of the recovery codes row in the security settings.
  ///
  /// In en, this message translates to:
  /// **'Recovery codes'**
  String get settingsRecoveryCodesLabel;

  /// How many recovery codes are left, in the security settings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No codes left.} =1{1 code left.} other{{count} codes left.}} Each one signs you in once without the app.'**
  String settingsRecoveryCodesLeft(int count);

  /// Warning under the recovery codes when three or fewer are left.
  ///
  /// In en, this message translates to:
  /// **'Create new ones before they run out.'**
  String get settingsRecoveryCodesLow;

  /// Button that leads to replacing the recovery codes, and title of that page.
  ///
  /// In en, this message translates to:
  /// **'Create new codes'**
  String get settingsRecoveryCodesNew;

  /// Title of the page that turns two-step verification on.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-step verification'**
  String get mfaEnableTitle;

  /// Description of the first step of turning two-step verification on.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password to start.'**
  String get mfaEnablePasswordDescription;

  /// Button that moves to the next step of turning two-step verification on.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get mfaContinue;

  /// Description of the step where the person adds the account to the authenticator app.
  ///
  /// In en, this message translates to:
  /// **'Add Monthra to your authenticator app, then type the code it shows.'**
  String get mfaScanDescription;

  /// Instruction above the QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code with the app.'**
  String get mfaScanStep;

  /// Read by screen readers for the QR code image.
  ///
  /// In en, this message translates to:
  /// **'QR code to add Monthra to your authenticator app'**
  String get mfaQrLabel;

  /// Button (phones and tablets) that adds the account to an authenticator app on the same device.
  ///
  /// In en, this message translates to:
  /// **'Open in the authenticator app'**
  String get mfaOpenAuthenticator;

  /// Message when no app could open the authenticator link.
  ///
  /// In en, this message translates to:
  /// **'No authenticator app opened. Type the key instead.'**
  String get mfaNoAuthenticator;

  /// Label above the setup key, for an app that cannot scan.
  ///
  /// In en, this message translates to:
  /// **'Or type this key in the app'**
  String get mfaSecretLabel;

  /// Button that copies the setup key.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get mfaCopySecret;

  /// Message after the setup key was copied.
  ///
  /// In en, this message translates to:
  /// **'Key copied.'**
  String get mfaSecretCopied;

  /// Instruction above the field that confirms the setup with a first code.
  ///
  /// In en, this message translates to:
  /// **'Then type the 6-digit code the app shows.'**
  String get mfaConfirmStep;

  /// Button that confirms the setup with the code and turns two-step verification on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get mfaEnableSubmit;

  /// Notice when the 15 minutes to confirm the setup ran out.
  ///
  /// In en, this message translates to:
  /// **'The setup expired. Start again.'**
  String get mfaSetupExpired;

  /// Message on the turn-on page when it is already on (from another device, say).
  ///
  /// In en, this message translates to:
  /// **'Two-step verification is already on.'**
  String get mfaAlreadyOn;

  /// Message on the pages that need it on, when it is off.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification is off.'**
  String get mfaAlreadyOff;

  /// Message after two-step verification was turned on.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification turned on'**
  String get mfaEnabledToast;

  /// Title of the page that turns two-step verification off.
  ///
  /// In en, this message translates to:
  /// **'Turn off two-step verification'**
  String get mfaDisableTitle;

  /// Description of the page that turns two-step verification off.
  ///
  /// In en, this message translates to:
  /// **'Signing in will ask only for your email and password. Confirm with your password and a code.'**
  String get mfaDisableDescription;

  /// Button that turns two-step verification off.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get mfaDisableSubmit;

  /// Message after two-step verification was turned off.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification turned off'**
  String get mfaDisabledToast;

  /// Description of the page that replaces the recovery codes.
  ///
  /// In en, this message translates to:
  /// **'The codes you have now stop working. Confirm with your password and a code.'**
  String get recoveryRegenerateDescription;

  /// Button that replaces the recovery codes.
  ///
  /// In en, this message translates to:
  /// **'Create new codes'**
  String get recoveryRegenerateSubmit;

  /// Title of the card that shows new recovery codes.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery codes'**
  String get recoveryCodesTitle;

  /// Explanation above new recovery codes.
  ///
  /// In en, this message translates to:
  /// **'Each code signs you in once if you lose the authenticator app. They are shown only now: keep them somewhere safe, like a password manager.'**
  String get recoveryCodesDescription;

  /// Read by screen readers for the list of recovery codes.
  ///
  /// In en, this message translates to:
  /// **'Recovery codes'**
  String get recoveryCodesListLabel;

  /// Button that copies every recovery code, one per line.
  ///
  /// In en, this message translates to:
  /// **'Copy all'**
  String get recoveryCodesCopy;

  /// Message after the recovery codes were copied.
  ///
  /// In en, this message translates to:
  /// **'Codes copied.'**
  String get recoveryCodesCopied;

  /// Checkbox to tick before leaving new recovery codes.
  ///
  /// In en, this message translates to:
  /// **'I saved these codes somewhere safe'**
  String get recoveryCodesSaved;

  /// Button that leaves new recovery codes once saved.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get recoveryCodesDone;

  /// Title of the question when leaving new recovery codes unsaved.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving the codes?'**
  String get recoveryCodesLeaveTitle;

  /// Explanation of the question when leaving new recovery codes unsaved.
  ///
  /// In en, this message translates to:
  /// **'They will not be shown again. You can create new ones in Settings.'**
  String get recoveryCodesLeaveDescription;

  /// Button that leaves new recovery codes unsaved.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get recoveryCodesLeave;

  /// Button that stays with new recovery codes.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get recoveryCodesStay;

  /// Message after the recovery codes were replaced.
  ///
  /// In en, this message translates to:
  /// **'New recovery codes created'**
  String get recoveryCodesNewToast;

  /// Button that closes a question without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get appCancel;

  /// Title of the settings card listing the signed-in devices.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsTitle;

  /// Description of the sessions card.
  ///
  /// In en, this message translates to:
  /// **'Devices signed in to your account. Sign out any you don\'t recognize.'**
  String get sessionsDescription;

  /// Badge beside the session of the device in use.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sessionsThisDevice;

  /// Line under the session of the device in use.
  ///
  /// In en, this message translates to:
  /// **'In use now'**
  String get sessionsActiveNow;

  /// Line under another session: when it was last used.
  ///
  /// In en, this message translates to:
  /// **'Last active {date}'**
  String sessionsLastActive(String date);

  /// The network address a session was last seen from.
  ///
  /// In en, this message translates to:
  /// **'IP {ip}'**
  String sessionsIp(String ip);

  /// A session's device: a browser on a system (brand names, never translated).
  ///
  /// In en, this message translates to:
  /// **'{browser} on {os}'**
  String sessionsDevice(String browser, String os);

  /// A session of the Monthra phone app.
  ///
  /// In en, this message translates to:
  /// **'Monthra app on {os}'**
  String sessionsApp(String os);

  /// A session whose device could not be told.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get sessionsUnknownDevice;

  /// Button that signs out one session (another device).
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get sessionsRevoke;

  /// Read by screen readers for the button that signs out one session.
  ///
  /// In en, this message translates to:
  /// **'Sign out {device}'**
  String sessionsRevokeLabel(String device);

  /// Message after one session was signed out.
  ///
  /// In en, this message translates to:
  /// **'Session signed out.'**
  String get sessionsRevoked;

  /// Button that signs out every session but this one.
  ///
  /// In en, this message translates to:
  /// **'Sign out of all other sessions'**
  String get sessionsRevokeOthers;

  /// Question before signing out every other session.
  ///
  /// In en, this message translates to:
  /// **'Sign out of every other session?'**
  String get sessionsRevokeOthersTitle;

  /// Explanation of the question before signing out every other session.
  ///
  /// In en, this message translates to:
  /// **'The other devices will have to sign in again. This one stays signed in.'**
  String get sessionsRevokeOthersDescription;

  /// Button that confirms signing out every other session.
  ///
  /// In en, this message translates to:
  /// **'Sign out others'**
  String get sessionsRevokeOthersConfirm;

  /// Message after every other session was signed out.
  ///
  /// In en, this message translates to:
  /// **'Other sessions signed out.'**
  String get sessionsOthersRevoked;

  /// Line when this device is the only session.
  ///
  /// In en, this message translates to:
  /// **'No other device is signed in.'**
  String get sessionsNoOthers;

  /// Title when the session list could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the sessions'**
  String get sessionsLoadFailed;

  /// Title of the error message when signing out a session failed.
  ///
  /// In en, this message translates to:
  /// **'The session was not signed out'**
  String get sessionsRevokeFailed;

  /// Title of the data card in the settings.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsDataTitle;

  /// Description of the data card in the settings.
  ///
  /// In en, this message translates to:
  /// **'Take a copy of everything in your account, or delete it.'**
  String get settingsDataDescription;

  /// Title of the data export row in the settings.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExportLabel;

  /// Description of the data export row in the settings.
  ///
  /// In en, this message translates to:
  /// **'A ZIP file with your records in JSON. We email you after each export.'**
  String get settingsExportDescription;

  /// Button of the data export row: opens the export page.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get settingsExportOpen;

  /// Title of the account deletion row in the settings.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteLabel;

  /// Description of the account deletion row in the settings.
  ///
  /// In en, this message translates to:
  /// **'Erases the account and all its data. This cannot be undone.'**
  String get settingsDeleteDescription;

  /// Button of the account deletion row: opens the deletion page.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get settingsDeleteOpen;

  /// Title of the data export page.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get exportDataTitle;

  /// Description of the data export page.
  ///
  /// In en, this message translates to:
  /// **'Download a copy of everything your account holds, to keep or to take to another service.'**
  String get exportDataDescription;

  /// Title of the card that says what the export file holds.
  ///
  /// In en, this message translates to:
  /// **'What the file holds'**
  String get exportDataContentsTitle;

  /// What the data export holds.
  ///
  /// In en, this message translates to:
  /// **'Your profile, accounts, categories, transactions, recurrences, budgets, investments and their movements, sessions and security events, as JSON files.'**
  String get exportDataIncludes;

  /// What the data export never holds.
  ///
  /// In en, this message translates to:
  /// **'Never your password, the two-step verification key or the recovery codes.'**
  String get exportDataExcludes;

  /// Note on the export page: each export emails the owner, and exports are limited per hour.
  ///
  /// In en, this message translates to:
  /// **'Each export sends an email to {email}. You can export a few times per hour.'**
  String exportDataEmail(String email);

  /// Title of the card that asks the password (and a code) before exporting.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get exportDataConfirmTitle;

  /// Button that exports the data after the password (and a code).
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportDataSubmit;

  /// Button label while the export file is being prepared.
  ///
  /// In en, this message translates to:
  /// **'Preparing the file…'**
  String get exportDataBusy;

  /// Title once the export file has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Your file is ready'**
  String get exportDataReadyTitle;

  /// Description once the export file has been downloaded, with its file name.
  ///
  /// In en, this message translates to:
  /// **'{name}. Save it somewhere only you can open: it holds your financial records.'**
  String exportDataReadyDescription(String name);

  /// Button that saves the export file (again, without a new export).
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get exportDataSave;

  /// Toast once a file was saved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// The save dialog was cancelled: the export can be saved again.
  ///
  /// In en, this message translates to:
  /// **'The file was not saved. You can save it again without a new export.'**
  String get fileNotSaved;

  /// A file could not be saved on the device.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved. Try again.'**
  String get fileSaveFailed;

  /// Title of the account deletion page.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// Description of the account deletion page.
  ///
  /// In en, this message translates to:
  /// **'This erases your account and everything in it, on every device.'**
  String get deleteAccountDescription;

  /// Title of the card that says what deleting the account does.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get deleteAccountWhatTitle;

  /// What deleting the account erases.
  ///
  /// In en, this message translates to:
  /// **'Your accounts, transactions, categories, recurrences, budgets and investments are erased.'**
  String get deleteAccountErased;

  /// Deleting the account ends every session.
  ///
  /// In en, this message translates to:
  /// **'Every session ends, on this device and the others.'**
  String get deleteAccountSignedOut;

  /// What deleting the account keeps: the security log, without addresses, for its retention period.
  ///
  /// In en, this message translates to:
  /// **'Only the security log is kept, without addresses, for its retention period.'**
  String get deleteAccountKept;

  /// Deleting the account emails a confirmation to the owner.
  ///
  /// In en, this message translates to:
  /// **'We email {email} to confirm.'**
  String deleteAccountEmail(String email);

  /// Deleting the account cannot be undone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteAccountFinal;

  /// Button on the deletion page that opens the data export.
  ///
  /// In en, this message translates to:
  /// **'Export my data first'**
  String get deleteAccountExportFirst;

  /// Title of the card that asks the password (and a code) before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you'**
  String get deleteAccountConfirmTitle;

  /// Button that deletes the account after the password (and a code); a dialog asks once more.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountSubmit;

  /// Title of the dialog that asks before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Delete your account for good?'**
  String get deleteAccountDialogTitle;

  /// Description of the dialog that asks before deleting the account.
  ///
  /// In en, this message translates to:
  /// **'Your data is erased now and cannot be recovered.'**
  String get deleteAccountDialogDescription;

  /// Button of the dialog that deletes the account.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get deleteAccountDialogConfirm;

  /// Notice on the sign-in page after the account was deleted.
  ///
  /// In en, this message translates to:
  /// **'Your account and its data were deleted. We sent you a confirmation email.'**
  String get authNoticeAccountDeleted;

  /// Button that saves the recovery codes as a text file.
  ///
  /// In en, this message translates to:
  /// **'Download .txt'**
  String get recoveryCodesDownload;

  /// First line of the recovery codes text file.
  ///
  /// In en, this message translates to:
  /// **'Monthra recovery codes'**
  String get recoveryCodesFileTitle;

  /// Line of the recovery codes text file: the account they belong to.
  ///
  /// In en, this message translates to:
  /// **'Account: {email}'**
  String recoveryCodesFileAccount(String email);

  /// Line of the recovery codes text file: the day they were created.
  ///
  /// In en, this message translates to:
  /// **'Created: {date}'**
  String recoveryCodesFileCreated(DateTime date);

  /// Last line of the recovery codes text file.
  ///
  /// In en, this message translates to:
  /// **'Each code signs you in once, in place of a code from the authenticator app.'**
  String get recoveryCodesFileNote;

  /// Navigation entry of the accounts page.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get navAccounts;

  /// Title of the accounts page.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// Description under the title of the accounts page.
  ///
  /// In en, this message translates to:
  /// **'Bank accounts, cards, cash and brokers, with their balance today.'**
  String get accountsDescription;

  /// Button that opens the form of a new account; also the form's title.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get accountsNew;

  /// Title of the accounts page without any account.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get accountsEmptyTitle;

  /// Message of the accounts page without any account.
  ///
  /// In en, this message translates to:
  /// **'Add where your money is: a bank account, a card, cash or a broker.'**
  String get accountsEmptyMessage;

  /// Button of an empty accounts page or dashboard that opens the form of a new account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountsCreateFirst;

  /// Title shown when the accounts could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your accounts'**
  String get accountsLoadError;

  /// Read out while the accounts load again.
  ///
  /// In en, this message translates to:
  /// **'Loading the accounts'**
  String get accountsLoading;

  /// The sum of the open accounts of one currency, beside the amount. The currency is its ISO code (BRL).
  ///
  /// In en, this message translates to:
  /// **'Total in {currency}'**
  String accountsGroupTotal(String currency);

  /// Button that shows the archived accounts, with how many there are.
  ///
  /// In en, this message translates to:
  /// **'Show archived ({count})'**
  String accountsShowArchived(int count);

  /// Button that hides the archived accounts again.
  ///
  /// In en, this message translates to:
  /// **'Hide archived'**
  String get accountsHideArchived;

  /// Heading of the archived accounts on the accounts page.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountsArchivedTitle;

  /// Badge of an archived account (an account, feminine in pt/es).
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountsArchived;

  /// Badge of an account imported through a bank connection.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get accountsImported;

  /// What is left of a credit card's limit, in a list.
  ///
  /// In en, this message translates to:
  /// **'{amount} available'**
  String accountsCardAvailable(String amount);

  /// The day of the month a credit card's invoice falls due, in a list.
  ///
  /// In en, this message translates to:
  /// **'Due on day {day}'**
  String accountsCardDue(int day);

  /// Title of the form that changes an account.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountFormEditTitle;

  /// Description of the form of a new account.
  ///
  /// In en, this message translates to:
  /// **'Its type and currency can\'t change later.'**
  String get accountFormNewDescription;

  /// Label of an account's name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountFormName;

  /// Label of an account's type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get accountFormType;

  /// Label of an account's currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountFormCurrency;

  /// Hint under the type and currency shown read-only while an account is edited.
  ///
  /// In en, this message translates to:
  /// **'The type and currency of an account never change.'**
  String get accountFormFixed;

  /// Label of an account's initial balance.
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get accountFormInitialBalance;

  /// Hint under the initial balance of a new account.
  ///
  /// In en, this message translates to:
  /// **'What it holds today, before anything you record here.'**
  String get accountFormInitialBalanceHint;

  /// Hint under the initial balance while an account is edited.
  ///
  /// In en, this message translates to:
  /// **'The balance before the transactions recorded here: changing it moves every balance.'**
  String get accountFormInitialBalanceEditHint;

  /// Switch that makes an account's initial balance negative.
  ///
  /// In en, this message translates to:
  /// **'Negative balance (overdraft)'**
  String get accountFormNegative;

  /// Label of what a new credit card owes.
  ///
  /// In en, this message translates to:
  /// **'Debt today'**
  String get accountFormCardDebt;

  /// Hint under the debt of a new credit card.
  ///
  /// In en, this message translates to:
  /// **'What you owe on the card today, before anything you record here.'**
  String get accountFormCardDebtHint;

  /// Label of what a credit card owed before its transactions, while it is edited.
  ///
  /// In en, this message translates to:
  /// **'Opening debt'**
  String get accountFormCardDebtEdit;

  /// Hint under a credit card's opening debt while it is edited.
  ///
  /// In en, this message translates to:
  /// **'What the card owed before the transactions recorded here: changing it moves every invoice.'**
  String get accountFormCardDebtEditHint;

  /// Switch that turns a credit card's debt into a credit (the bank owes the person).
  ///
  /// In en, this message translates to:
  /// **'The card is in credit'**
  String get accountFormCardCredit;

  /// Label of the day a credit card's invoice closes.
  ///
  /// In en, this message translates to:
  /// **'Closing day'**
  String get accountFormClosingDay;

  /// Label of the day a credit card's invoice falls due.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get accountFormDueDay;

  /// Hint under the closing and due days of a card.
  ///
  /// In en, this message translates to:
  /// **'In shorter months, the last day.'**
  String get accountFormDayHint;

  /// An option of the closing and due day pickers.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String accountFormDay(int day);

  /// Label of a credit card's limit.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get accountFormLimit;

  /// Hint under a credit card's limit.
  ///
  /// In en, this message translates to:
  /// **'Optional.'**
  String get accountFormLimitHint;

  /// What the chosen closing and due days mean for the card's next invoice.
  ///
  /// In en, this message translates to:
  /// **'The next invoice closes on {closing} and is due on {due}.'**
  String accountFormCyclePreview(String closing, String due);

  /// Button that creates the account of the form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountFormCreate;

  /// Button that saves the changes of the account form.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get accountFormSave;

  /// Toast after an account was created.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get accountFormCreated;

  /// Toast after an account's changes were saved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get accountFormSaved;

  /// Alert of the account form when the person already holds as many accounts as the server allows.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of accounts. Archive or delete one first.'**
  String get accountFormLimitReached;

  /// Question asked before a changed form closes.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get formDiscardTitle;

  /// Button that closes a changed form and throws the changes away.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get formDiscard;

  /// Button that keeps a changed form open.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get formKeepEditing;

  /// Placeholder of the closing and due day pickers before a day is chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get accountFormDayPlaceholder;

  /// Label of an account's balance on the device's today.
  ///
  /// In en, this message translates to:
  /// **'Balance today'**
  String get accountDetailBalance;

  /// An account's balance counting the transactions dated after today.
  ///
  /// In en, this message translates to:
  /// **'With future transactions: {amount}'**
  String accountDetailProjected(String amount);

  /// Button that opens the form of the account shown.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get accountDetailEdit;

  /// Button that archives the account shown.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get accountDetailArchive;

  /// Button that brings an archived account back.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get accountDetailUnarchive;

  /// Button that deletes the account shown.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get accountDetailDelete;

  /// Toast after an account was archived.
  ///
  /// In en, this message translates to:
  /// **'Account archived'**
  String get accountDetailArchivedToast;

  /// Toast after an archived account was brought back.
  ///
  /// In en, this message translates to:
  /// **'Account unarchived'**
  String get accountDetailUnarchivedToast;

  /// Notice on the page of an archived account.
  ///
  /// In en, this message translates to:
  /// **'Archived: it keeps its history, out of your lists and new transactions.'**
  String get accountDetailArchivedNotice;

  /// Toast when archiving, unarchiving or deleting an account failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the account'**
  String get accountDetailActionFailed;

  /// Question asked before an account is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this account?'**
  String get accountDeleteTitle;

  /// Explanation under the question asked before an account is deleted.
  ///
  /// In en, this message translates to:
  /// **'It goes for good. Only an account without transactions can be deleted; archive one that has them.'**
  String get accountDeleteMessage;

  /// Toast after an account was deleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeletedToast;

  /// Title of the dialog offering to archive an account that cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'This account has transactions'**
  String get accountInUseTitle;

  /// Explanation of the dialog offering to archive an account that cannot be deleted.
  ///
  /// In en, this message translates to:
  /// **'Archive it instead: it keeps its history and leaves your lists.'**
  String get accountInUseMessage;

  /// Why an account a recurrence names cannot be archived or deleted.
  ///
  /// In en, this message translates to:
  /// **'A recurring transaction uses this account. End it or move it to another account first.'**
  String get accountUsedByRecurrence;

  /// Title of the page of an account that does not exist (deleted, or not the person's).
  ///
  /// In en, this message translates to:
  /// **'Account not found'**
  String get accountNotFoundTitle;

  /// Message of the page of an account that does not exist.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get accountNotFoundMessage;

  /// Button of a missing account's page that goes to the accounts page.
  ///
  /// In en, this message translates to:
  /// **'Back to accounts'**
  String get accountBackToAccounts;

  /// Title of a credit card's limit on its page.
  ///
  /// In en, this message translates to:
  /// **'Credit limit'**
  String get accountCardLimit;

  /// How much of a card's limit its debt takes, installments to come included.
  ///
  /// In en, this message translates to:
  /// **'{amount} used'**
  String accountCardUsed(String amount);

  /// How far a card's debt goes past its limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String accountCardOverLimit(String amount);

  /// A credit card without a limit.
  ///
  /// In en, this message translates to:
  /// **'No limit set'**
  String get accountCardNoLimit;

  /// A credit card's closing and due days.
  ///
  /// In en, this message translates to:
  /// **'Closes on day {closing}, due on day {due}'**
  String accountCardCycle(int closing, int due);

  /// Title of a credit card's invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// Button to the invoice of the month before.
  ///
  /// In en, this message translates to:
  /// **'Previous invoice'**
  String get invoicesPrevious;

  /// Button to the invoice of the month after.
  ///
  /// In en, this message translates to:
  /// **'Next invoice'**
  String get invoicesNext;

  /// Button back to the invoice open today.
  ///
  /// In en, this message translates to:
  /// **'Open invoice'**
  String get invoicesOpen;

  /// Heading of the list of the invoices before and after the one shown.
  ///
  /// In en, this message translates to:
  /// **'Months around it'**
  String get invoicesAround;

  /// Title shown when a card's invoices could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the invoices'**
  String get invoicesLoadError;

  /// Read out while a card's invoices load.
  ///
  /// In en, this message translates to:
  /// **'Loading the invoices'**
  String get invoicesLoading;

  /// Status of an invoice that has not started.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get invoiceStatusUpcoming;

  /// Status of the invoice taking the purchases now.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get invoiceStatusOpen;

  /// Status of an invoice that closed and is not yet due.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get invoiceStatusClosed;

  /// Status of an invoice with nothing left to pay.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoiceStatusPaid;

  /// Status of an invoice past its due day with something left to pay.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get invoiceStatusOverdue;

  /// Status of an invoice whose unpaid part went into the next invoice.
  ///
  /// In en, this message translates to:
  /// **'Carried over'**
  String get invoiceStatusCarriedOver;

  /// Status of an invoice this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get invoiceStatusUnknown;

  /// The closing and due dates of an invoice.
  ///
  /// In en, this message translates to:
  /// **'Closes {closing} · due {due}'**
  String invoiceDates(String closing, String due);

  /// What the invoices before left unpaid (or in credit).
  ///
  /// In en, this message translates to:
  /// **'Previous balance'**
  String get invoicePreviousBalance;

  /// The expenses and transfers out of the card in an invoice.
  ///
  /// In en, this message translates to:
  /// **'Purchases and charges'**
  String get invoiceCharges;

  /// The income on the card in an invoice (refunds, cashback).
  ///
  /// In en, this message translates to:
  /// **'Refunds and credits'**
  String get invoiceCredits;

  /// What an invoice asks: the previous balance plus charges minus credits.
  ///
  /// In en, this message translates to:
  /// **'Invoice total'**
  String get invoiceTotal;

  /// Line under an invoice's total: card charges its recurring entries will still add to this invoice (not in the total yet).
  ///
  /// In en, this message translates to:
  /// **'+ {amount} projected'**
  String invoiceScheduled(String amount);

  /// What the payments to an invoice brought.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicePaid;

  /// What is left to pay of an invoice; it goes into the next one.
  ///
  /// In en, this message translates to:
  /// **'Left to pay'**
  String get invoiceRemaining;

  /// What was paid beyond an invoice's total; the next invoice starts with it.
  ///
  /// In en, this message translates to:
  /// **'Credit for the next invoice'**
  String get invoiceCredit;

  /// Button that opens a transfer to the card paying what is left of the invoice.
  ///
  /// In en, this message translates to:
  /// **'Pay invoice'**
  String get invoicePay;

  /// Title of the list of an invoice's purchases, credits and payments.
  ///
  /// In en, this message translates to:
  /// **'Invoice entries'**
  String get invoiceEntriesTitle;

  /// Title shown when an invoice has no entries.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this invoice'**
  String get invoiceEntriesEmptyTitle;

  /// Text under the title of an invoice without entries.
  ///
  /// In en, this message translates to:
  /// **'Purchases, credits and payments of this invoice show up here.'**
  String get invoiceEntriesEmptyMessage;

  /// Title of an account's transactions in a month, on the account page.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get accountStatementTitle;

  /// The account's balance at the end of the month before.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get accountStatementOpening;

  /// The account's balance on the month's last day, scheduled transactions of the month included.
  ///
  /// In en, this message translates to:
  /// **'Closing balance'**
  String get accountStatementClosing;

  /// Beside a day's heading in the statement: the account's balance at the end of that day.
  ///
  /// In en, this message translates to:
  /// **'Balance {amount}'**
  String accountStatementDayBalance(String amount);

  /// What a screen reader says for the balance beside a day's heading.
  ///
  /// In en, this message translates to:
  /// **'Balance at the end of the day: {amount}'**
  String accountStatementDayBalanceSemantics(String amount);

  /// Text under the title of a month without transactions in the statement.
  ///
  /// In en, this message translates to:
  /// **'This account\'s transactions in the month show up here.'**
  String get accountStatementEmptyMessage;

  /// Link to the transactions page filtered by the account (and the month or the invoice), to search and filter.
  ///
  /// In en, this message translates to:
  /// **'See in Transactions'**
  String get accountStatementSeeAll;

  /// Said while the statement loads.
  ///
  /// In en, this message translates to:
  /// **'Loading the statement'**
  String get accountStatementLoading;

  /// Title when the statement could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the statement'**
  String get accountStatementLoadError;

  /// Navigation entry of the categories page.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get navCategories;

  /// Title of the categories page.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Description under the categories page title.
  ///
  /// In en, this message translates to:
  /// **'Sort your expenses and income, each category with an icon and a color.'**
  String get categoriesDescription;

  /// How many categories the person holds out of the most allowed.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} categories'**
  String categoriesCount(int count, int max);

  /// Button that opens the form of a new category.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoriesNew;

  /// Title of the section listing the expense categories.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get categoriesExpenses;

  /// Title of the section listing the income categories.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoriesIncome;

  /// Shown in the expenses section when it has no category.
  ///
  /// In en, this message translates to:
  /// **'No expense categories.'**
  String get categoriesNoExpense;

  /// Shown in the income section when it has no category.
  ///
  /// In en, this message translates to:
  /// **'No income categories.'**
  String get categoriesNoIncome;

  /// Title of the empty categories page.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get categoriesEmptyTitle;

  /// Message of the empty categories page.
  ///
  /// In en, this message translates to:
  /// **'Create categories to sort your expenses and income.'**
  String get categoriesEmptyMessage;

  /// Button of the empty categories page.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get categoriesCreateFirst;

  /// Title shown when the categories could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your categories'**
  String get categoriesLoadError;

  /// Read by screen readers while the categories load.
  ///
  /// In en, this message translates to:
  /// **'Loading the categories'**
  String get categoriesLoading;

  /// Shown when the person holds the most categories allowed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of {max} categories. Delete one to create another.'**
  String categoriesLimitReached(int max);

  /// A category that sorts expenses.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryKindExpense;

  /// A category that sorts income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryKindIncome;

  /// Description of the new category form.
  ///
  /// In en, this message translates to:
  /// **'Choose a name, an icon and a color.'**
  String get categoryFormNewDescription;

  /// Title of the form that changes a category.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categoryFormEditTitle;

  /// Label of the category name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get categoryFormName;

  /// Label of the expense/income choice of a new category.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get categoryFormKind;

  /// Shown under the type of a category being changed.
  ///
  /// In en, this message translates to:
  /// **'A category\'s type can\'t change.'**
  String get categoryFormKindFixed;

  /// Label of the category icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get categoryFormIcon;

  /// Button that opens the icon picker.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get categoryFormChangeIcon;

  /// Label of the category colors.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoryFormColor;

  /// Shown under the name of a default category (the API does not tell whether it was renamed, so it fits both).
  ///
  /// In en, this message translates to:
  /// **'Default categories are named in the app\'s language until renamed; a name you give stays the same in every language.'**
  String get categoryFormDefaultHint;

  /// Button that creates the category.
  ///
  /// In en, this message translates to:
  /// **'Create category'**
  String get categoryFormCreate;

  /// Button that saves the category changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get categoryFormSave;

  /// Toast after a category was created.
  ///
  /// In en, this message translates to:
  /// **'Category created'**
  String get categoryFormCreated;

  /// Toast after a category was changed.
  ///
  /// In en, this message translates to:
  /// **'Category saved'**
  String get categoryFormSaved;

  /// Button in the form that deletes the category.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categoryFormDelete;

  /// Title of the dialog confirming a deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get categoryDeleteTitle;

  /// Message of the dialog confirming a deletion.
  ///
  /// In en, this message translates to:
  /// **'It\'s deleted for good, together with its budgets in every month.'**
  String get categoryDeleteMessage;

  /// Confirm button of the deletion dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get categoryDeleteConfirm;

  /// Toast after a category was deleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categoryDeletedToast;

  /// Title of the step that moves the records of a category in use before deleting it.
  ///
  /// In en, this message translates to:
  /// **'Move its records'**
  String get categoryReassignTitle;

  /// Explains why a category in use needs another one before it is deleted.
  ///
  /// In en, this message translates to:
  /// **'“{name}” has transactions or recurrences. Choose the category that takes them; then “{name}” is deleted with its budgets.'**
  String categoryReassignMessage(String name);

  /// Label of the category that takes the records.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get categoryReassignTarget;

  /// Placeholder of the target category select.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get categoryReassignPlaceholder;

  /// Button that moves the records and deletes the category.
  ///
  /// In en, this message translates to:
  /// **'Move and delete'**
  String get categoryReassignConfirm;

  /// Shown when a category in use has no other category of its kind (income or expense) to take its records.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, income{There is no other income category to take them. Create one first.} other{There is no other expense category to take them. Create one first.}}'**
  String categoryReassignNoTarget(String kind);

  /// Shown when the target category was deleted meanwhile.
  ///
  /// In en, this message translates to:
  /// **'The category you chose no longer exists. Choose another one.'**
  String get categoryReassignGone;

  /// Title of the icon picker.
  ///
  /// In en, this message translates to:
  /// **'Choose an icon'**
  String get categoryIconPickerTitle;

  /// Title of a theme of the icon picker (home, food, ...).
  ///
  /// In en, this message translates to:
  /// **'{group, select, home{Home} food{Food and drink} transport{Transport} health{Health and care} leisure{Leisure} shopping{Shopping} work{Work and study} finance{Money} other{Other}}'**
  String categoryIconGroup(String group);

  /// Accessible name of a category icon (a Lucide name, hyphens as underscores).
  ///
  /// In en, this message translates to:
  /// **'{name, select, house{House} sofa{Sofa} lamp{Lamp} bed{Bed} key_round{Key} hammer{Hammer} wrench{Wrench} plug{Plug} droplets{Water drops} flame{Flame} wifi{Wi-Fi} zap{Lightning bolt} shopping_cart{Shopping cart} utensils{Cutlery} coffee{Coffee} pizza{Pizza} apple{Apple} beer{Beer} wine{Wine} croissant{Croissant} car{Car} bus{Bus} train_front{Train} bike{Bicycle} fuel{Fuel pump} plane{Plane} ship{Ship} square_parking{Parking} heart_pulse{Heartbeat} pill{Pill} stethoscope{Stethoscope} dumbbell{Dumbbell} sparkles{Sparkles} scissors{Scissors} baby{Baby} party_popper{Party} film{Film} music{Music} gamepad_2{Game controller} ticket{Ticket} book_open{Book} tv{TV} palette{Paint palette} camera{Camera} shopping_bag{Shopping bag} shirt{Shirt} gift{Gift} smartphone{Phone} watch{Watch} gem{Gem} briefcase{Briefcase} laptop{Laptop} graduation_cap{Graduation cap} pencil{Pencil} building_2{Office building} landmark{Bank building} wallet{Wallet} piggy_bank{Piggy bank} credit_card{Credit card} banknote{Banknote} coins{Coins} trending_up{Rising chart} receipt{Receipt} percent{Percent} rotate_ccw{Arrow turning back} hand_heart{Hand with a heart} circle_plus{Plus sign} paw_print{Paw print} repeat{Repeat} circle_ellipsis{Ellipsis} tag{Tag} globe{Globe} heart{Heart} star{Star} users{People} leaf{Leaf} other{Icon}}'**
  String categoryIconName(String name);

  /// Accessible name of a category color.
  ///
  /// In en, this message translates to:
  /// **'{color, select, red{Red} orange{Orange} amber{Amber} brown{Brown} yellow{Yellow} lime{Lime} green{Green} emerald{Emerald} forest{Forest green} teal{Teal} cyan{Cyan} sky{Sky blue} blue{Blue} indigo{Indigo} violet{Violet} purple{Purple} fuchsia{Fuchsia} pink{Pink} rose{Raspberry} slate{Slate} stone{Stone} gray{Gray} other{Custom color}}'**
  String categoryColorName(String color);

  /// A field error: the value is outside the bounds the server takes (a date, an invoice month).
  ///
  /// In en, this message translates to:
  /// **'Out of the allowed range.'**
  String get errorFieldOutOfRange;

  /// A field error: the account picked is archived.
  ///
  /// In en, this message translates to:
  /// **'Archived: pick another one.'**
  String get errorFieldArchived;

  /// A field error: the category picked is of another type (income for an expense).
  ///
  /// In en, this message translates to:
  /// **'Of another type: pick another one.'**
  String get errorFieldKindMismatch;

  /// Label of the tags field.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// Placeholder of the tags input.
  ///
  /// In en, this message translates to:
  /// **'Add a tag'**
  String get tagsPlaceholder;

  /// Help under the tags input.
  ///
  /// In en, this message translates to:
  /// **'Enter or a comma adds it. Up to {max} tags.'**
  String tagsHelp(int max);

  /// Placeholder of the tags input once it holds the most tags.
  ///
  /// In en, this message translates to:
  /// **'Limit of {max} tags reached'**
  String tagsFull(int max);

  /// Accessible name of a chosen tag, a button that removes it.
  ///
  /// In en, this message translates to:
  /// **'Remove tag {tag}'**
  String tagsRemove(String tag);

  /// Accessible name of a suggested tag, a button that adds it.
  ///
  /// In en, this message translates to:
  /// **'Add tag {tag}'**
  String tagsAdd(String tag);

  /// Title above the suggested tags (the ones the person already uses).
  ///
  /// In en, this message translates to:
  /// **'Your tags'**
  String get tagsSuggested;

  /// A list heading for the current day.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dayToday;

  /// A list heading for the day before today.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dayYesterday;

  /// A list heading for the day after today.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dayTomorrow;

  /// Menu entry and title of the transactions page.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// The button that opens the form of a new transaction (the phone bar, the sidebar, the transactions page).
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get shellNewTransaction;

  /// The type of one transaction.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, expense{Expense} income{Income} transfer{Transfer} other{Transaction}}'**
  String transactionKind(String kind);

  /// A type of transaction as a filter ("other" is every type).
  ///
  /// In en, this message translates to:
  /// **'{kind, select, expense{Expenses} income{Income} transfer{Transfers} other{All}}'**
  String transactionKindPlural(String kind);

  /// Accessible name and placeholder of the search field of the transactions page.
  ///
  /// In en, this message translates to:
  /// **'Search descriptions'**
  String get transactionsSearch;

  /// Accessible name of the button that empties the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get transactionsClearSearch;

  /// The button that opens the filters, and the filters sheet title.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get transactionsFilters;

  /// Accessible name of the filters button with how many filters are on.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filters} =1{Filters, 1 on} other{Filters, {count} on}}'**
  String transactionsFiltersActive(int count);

  /// Label of the type filter.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get transactionsFilterKind;

  /// Label of the account filter.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get transactionsFilterAccount;

  /// The account filter when off.
  ///
  /// In en, this message translates to:
  /// **'Any account'**
  String get transactionsFilterAnyAccount;

  /// Label of the category filter.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionsFilterCategory;

  /// The category filter when off.
  ///
  /// In en, this message translates to:
  /// **'Any category'**
  String get transactionsFilterAnyCategory;

  /// Why the category filter is off while the type filter says transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers have no category.'**
  String get transactionsFilterNoCategory;

  /// Label of the tag filter.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get transactionsFilterTag;

  /// The tag filter when off.
  ///
  /// In en, this message translates to:
  /// **'Any tag'**
  String get transactionsFilterAnyTag;

  /// An archived account among the filter choices.
  ///
  /// In en, this message translates to:
  /// **'{name} (archived)'**
  String transactionsFilterArchived(String name);

  /// The button that applies the filters.
  ///
  /// In en, this message translates to:
  /// **'Show results'**
  String get transactionsFiltersApply;

  /// The button that turns every filter off.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get transactionsFiltersClear;

  /// Accessible name of an active filter chip, a button that turns it off.
  ///
  /// In en, this message translates to:
  /// **'Remove filter: {filter}'**
  String transactionsFilterRemove(String filter);

  /// The chip of the text searched for.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String transactionsSearchChip(String text);

  /// Read while another month or filter loads (the last list stays, dimmed).
  ///
  /// In en, this message translates to:
  /// **'Loading transactions'**
  String get transactionsLoading;

  /// Title of the error state of the transactions page, and the toast of a refresh that failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the transactions'**
  String get transactionsLoadError;

  /// The button at the end of the list that reads the next page.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get transactionsLoadMore;

  /// Shown above the retry button when the next page failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more transactions.'**
  String get transactionsLoadMoreError;

  /// Title of the empty month (the month name, sentence case).
  ///
  /// In en, this message translates to:
  /// **'Nothing in {month}'**
  String transactionsEmptyTitle(String month);

  /// Message of the empty month.
  ///
  /// In en, this message translates to:
  /// **'Record an expense, an income or a transfer and it shows up here.'**
  String get transactionsEmptyMessage;

  /// Title when the filters leave nothing in the month.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get transactionsNoMatchTitle;

  /// Message when the filters leave nothing in the month.
  ///
  /// In en, this message translates to:
  /// **'Change or clear the filters, or look at another month.'**
  String get transactionsNoMatchMessage;

  /// Title when there is no account to record a transaction in.
  ///
  /// In en, this message translates to:
  /// **'Create an account first'**
  String get transactionsNoAccountsTitle;

  /// Message when there is no account to record a transaction in.
  ///
  /// In en, this message translates to:
  /// **'Every transaction belongs to an account or a wallet.'**
  String get transactionsNoAccountsMessage;

  /// Badge of a transaction dated after today.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get transactionsScheduled;

  /// The accounts of a transfer, from one to the other.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String transactionsTransferRoute(String from, String to);

  /// Which installment a row is, short ("3/10").
  ///
  /// In en, this message translates to:
  /// **'{number}/{count}'**
  String transactionsInstallmentShort(int number, int count);

  /// Detail of a transaction a recurrence created.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get transactionsRepeats;

  /// What a transfer between currencies added to its destination.
  ///
  /// In en, this message translates to:
  /// **'{amount} received'**
  String transactionsReceived(String amount);

  /// On the receiving account's statement: what a transfer between currencies took from its source.
  ///
  /// In en, this message translates to:
  /// **'{amount} sent'**
  String transactionsSent(String amount);

  /// Filter chip of a card's invoice (the month abbreviated, e.g. Dec 2026); pressing it turns the filter off.
  ///
  /// In en, this message translates to:
  /// **'{month} invoice'**
  String transactionsInvoiceChip(String month);

  /// Title of an empty list filtered by a card's invoice (the month abbreviated).
  ///
  /// In en, this message translates to:
  /// **'Nothing on the {month} invoice'**
  String transactionsInvoiceEmptyTitle(String month);

  /// Title of an expense or income without description whose category is gone.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get transactionsUncategorized;

  /// An account the list no longer knows.
  ///
  /// In en, this message translates to:
  /// **'Account removed'**
  String get transactionsUnknownAccount;

  /// Title of the form of an existing transaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactionFormEditTitle;

  /// Accessible name of the type options of a new transaction.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get transactionFormKind;

  /// Label of the amount field.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get transactionFormAmount;

  /// Label of the amount field of a purchase in installments.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get transactionFormTotal;

  /// Label of the description field.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get transactionFormDescription;

  /// Help under the description field.
  ///
  /// In en, this message translates to:
  /// **'Optional. What it was, where.'**
  String get transactionFormDescriptionHint;

  /// Label of the category select.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get transactionFormCategory;

  /// The category select before a choice.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get transactionFormCategoryPlaceholder;

  /// Shown instead of the category select when no category has the type.
  ///
  /// In en, this message translates to:
  /// **'You have no category of this type yet.'**
  String get transactionFormNoCategories;

  /// Link from the form to the categories page.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get transactionFormManageCategories;

  /// Label of the account select.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get transactionFormAccount;

  /// Label of the account a transfer leaves.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transactionFormFromAccount;

  /// Label of the account a transfer reaches.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transactionFormToAccount;

  /// The account select before a choice.
  ///
  /// In en, this message translates to:
  /// **'Choose an account'**
  String get transactionFormAccountPlaceholder;

  /// Error when a transfer goes to the account it leaves.
  ///
  /// In en, this message translates to:
  /// **'Choose another account.'**
  String get transactionFormSameAccount;

  /// Label of what a transfer between currencies adds to its destination.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get transactionFormToAmount;

  /// Help under the amount received.
  ///
  /// In en, this message translates to:
  /// **'The accounts use different currencies: enter what arrived.'**
  String get transactionFormToAmountHint;

  /// Label of the date field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionFormDate;

  /// Label of the installments select of a new expense.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get transactionFormInstallments;

  /// The installments option of a purchase not split.
  ///
  /// In en, this message translates to:
  /// **'Paid at once'**
  String get transactionFormInstallmentsOne;

  /// An installments option.
  ///
  /// In en, this message translates to:
  /// **'{count} installments'**
  String transactionFormInstallmentsCount(int count);

  /// Preview of a purchase split evenly.
  ///
  /// In en, this message translates to:
  /// **'{count} installments of {each}'**
  String transactionFormPlanEven(int count, String each);

  /// Preview of a purchase whose first installment takes the leftover cents.
  ///
  /// In en, this message translates to:
  /// **'The 1st of {first}, then {rest} of {each}'**
  String transactionFormPlanUneven(String first, int rest, String each);

  /// When the last installment falls.
  ///
  /// In en, this message translates to:
  /// **'The last one on {date}.'**
  String transactionFormPlanLast(String date);

  /// Error when the total is smaller than the number of installments.
  ///
  /// In en, this message translates to:
  /// **'The amount must have at least one cent per installment.'**
  String get transactionFormPlanTooSmall;

  /// Label of the card invoice select.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get transactionFormInvoice;

  /// Label of the card invoice select of a purchase in installments.
  ///
  /// In en, this message translates to:
  /// **'First invoice'**
  String get transactionFormFirstInvoice;

  /// Help under the card invoice select.
  ///
  /// In en, this message translates to:
  /// **'Picked by the date. Change it if the bank put it in another one.'**
  String get transactionFormInvoiceHint;

  /// Label of the invoice a transfer to a card pays.
  ///
  /// In en, this message translates to:
  /// **'Invoice paid'**
  String get transactionFormToInvoice;

  /// Help under the invoice a transfer to a card pays.
  ///
  /// In en, this message translates to:
  /// **'The last one closed by the date, unless you choose another.'**
  String get transactionFormToInvoiceHint;

  /// Banner of an installment being edited.
  ///
  /// In en, this message translates to:
  /// **'Installment {number} of {count}'**
  String transactionFormInstallmentOf(int number, int count);

  /// Under the installment banner.
  ///
  /// In en, this message translates to:
  /// **'When you save, you choose which installments change.'**
  String get transactionFormInstallmentHint;

  /// Banner of an occurrence of a recurrence being edited.
  ///
  /// In en, this message translates to:
  /// **'A repeating transaction'**
  String get transactionFormRecurring;

  /// Under the recurrence banner.
  ///
  /// In en, this message translates to:
  /// **'When you save, you choose which occurrences change.'**
  String get transactionFormRecurringHint;

  /// Banner of a transaction imported through Open Finance.
  ///
  /// In en, this message translates to:
  /// **'Imported from your bank: the amount and the date stay as the bank sent them.'**
  String get transactionFormImported;

  /// Under the type of a transaction being edited.
  ///
  /// In en, this message translates to:
  /// **'A transaction’s type can’t change.'**
  String get transactionFormKindFixed;

  /// The button that creates the transaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get transactionFormCreate;

  /// The button that saves the changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get transactionFormSave;

  /// The button that deletes the transaction.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get transactionFormDelete;

  /// The form when there is no open account.
  ///
  /// In en, this message translates to:
  /// **'Create an account to record transactions in it.'**
  String get transactionFormNoAccounts;

  /// Toast after a transaction is created.
  ///
  /// In en, this message translates to:
  /// **'Transaction added'**
  String get transactionCreated;

  /// Toast after a purchase in installments is created.
  ///
  /// In en, this message translates to:
  /// **'Purchase added in {count} installments'**
  String transactionCreatedInstallments(int count);

  /// Toast after a transaction is changed.
  ///
  /// In en, this message translates to:
  /// **'Transaction saved'**
  String get transactionSaved;

  /// Toast after a transaction is deleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// Title of the question before deleting a transaction.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get transactionDeleteTitle;

  /// Message of the question before deleting a transaction.
  ///
  /// In en, this message translates to:
  /// **'Balances and invoices are worked out again without it.'**
  String get transactionDeleteMessage;

  /// The button that confirms a deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get transactionDeleteConfirm;

  /// Title of the question of how far a change to a series goes.
  ///
  /// In en, this message translates to:
  /// **'Which ones change?'**
  String get transactionScopeEditTitle;

  /// Title of the question of how far a deletion in a series goes.
  ///
  /// In en, this message translates to:
  /// **'Which ones to delete?'**
  String get transactionScopeDeleteTitle;

  /// Message of the scope question for an installment.
  ///
  /// In en, this message translates to:
  /// **'This is installment {number} of {count}.'**
  String transactionScopeInstallment(int number, int count);

  /// Message of the scope question for an occurrence.
  ///
  /// In en, this message translates to:
  /// **'This transaction repeats.'**
  String get transactionScopeRecurring;

  /// Why moving an installment to another account reaches every installment.
  ///
  /// In en, this message translates to:
  /// **'A purchase in installments stays on one account: changing it changes every installment.'**
  String get transactionScopeAccountMoves;

  /// How far a change or a deletion in a series goes.
  ///
  /// In en, this message translates to:
  /// **'{scope, select, this{Only this one} future{This one and the next} all{All of them} other{Only this one}}'**
  String transactionScope(String scope);

  /// Navigation entry of the recurring transactions page.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get navRecurrences;

  /// Title of the recurring transactions page.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurrencesTitle;

  /// Description under the recurring transactions page title.
  ///
  /// In en, this message translates to:
  /// **'Rent, salary, subscriptions: what repeats is recorded by itself on its day.'**
  String get recurrencesDescription;

  /// Button that opens the form of a new recurring transaction, and that form's title.
  ///
  /// In en, this message translates to:
  /// **'New recurring'**
  String get recurrencesNew;

  /// Title of the empty recurring transactions page.
  ///
  /// In en, this message translates to:
  /// **'Nothing repeats yet'**
  String get recurrencesEmptyTitle;

  /// Message of the empty recurring transactions page.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction that repeats, such as the rent or the salary, and each one is recorded on its day.'**
  String get recurrencesEmptyMessage;

  /// Notice when the recurring transactions cap is reached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of {max} recurring transactions, ended ones included. Delete one to create another.'**
  String recurrencesLimitReached(int max);

  /// Error title of the recurring transactions page.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the recurring transactions'**
  String get recurrencesLoadError;

  /// Heading of the active recurring transactions of one type.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, expense{Expenses} income{Income} transfer{Transfers} other{Others}}'**
  String recurrencesSection(String kind);

  /// Heading of the recurring transactions that ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get recurrencesEndedSection;

  /// Label of the monthly total of the active recurring expenses.
  ///
  /// In en, this message translates to:
  /// **'Recurring expenses'**
  String get recurrencesTotalsExpense;

  /// Label of the monthly total of the active recurring income.
  ///
  /// In en, this message translates to:
  /// **'Recurring income'**
  String get recurrencesTotalsIncome;

  /// A monthly average amount (weekly ones count about 4.35 times, yearly ones a twelfth).
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String recurrencesPerMonth(String amount);

  /// Screen reader form of a monthly average amount.
  ///
  /// In en, this message translates to:
  /// **'About {amount} a month'**
  String recurrencesPerMonthSemantics(String amount);

  /// Note under the monthly totals of recurring transactions.
  ///
  /// In en, this message translates to:
  /// **'Monthly average of the active ones.'**
  String get recurrencesTotalsHint;

  /// Heading of the occurrences the recurring transactions will record soon.
  ///
  /// In en, this message translates to:
  /// **'Next {days} days'**
  String recurrencesUpcomingTitle(int days);

  /// Shown when no occurrence comes soon.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled in the next {days} days.'**
  String recurrencesUpcomingEmpty(int days);

  /// Button that shows every upcoming occurrence.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count})'**
  String recurrencesUpcomingShowAll(int count);

  /// Badge of an occurrence a recurring transaction will record (not recorded yet).
  ///
  /// In en, this message translates to:
  /// **'Projected'**
  String get recurrencesProjected;

  /// The day of a recurring transaction's next occurrence.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurrencesNext(String date);

  /// A recurring transaction that records nothing else.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get recurrencesEnded;

  /// The last day of a recurring transaction that ended.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String recurrencesEndedOn(String date);

  /// Name of a recurring transfer without a description.
  ///
  /// In en, this message translates to:
  /// **'Transfer to {account}'**
  String recurrenceTransferTitle(String account);

  /// How often a daily rule repeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String recurrenceEveryDay(int count);

  /// How often a weekly rule repeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String recurrenceEveryWeek(int count);

  /// How often a monthly rule repeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String recurrenceEveryMonth(int count);

  /// How often a yearly rule repeats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every year} other{Every {count} years}}'**
  String recurrenceEveryYear(int count);

  /// The day of the month a monthly rule falls on, after the frequency (Every month · day 10).
  ///
  /// In en, this message translates to:
  /// **'day {day}'**
  String recurrenceOnDay(int day);

  /// A frequency option of the recurrence form.
  ///
  /// In en, this message translates to:
  /// **'{frequency, select, daily{Daily} weekly{Weekly} monthly{Monthly} yearly{Yearly} other{Other}}'**
  String recurrenceFrequency(String frequency);

  /// Unit after the interval field of a daily rule (Every 2 days).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String recurrenceUnitDays(int count);

  /// Unit after the interval field of a weekly rule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{week} other{weeks}}'**
  String recurrenceUnitWeeks(int count);

  /// Unit after the interval field of a monthly rule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{month} other{months}}'**
  String recurrenceUnitMonths(int count);

  /// Unit after the interval field of a yearly rule.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{year} other{years}}'**
  String recurrenceUnitYears(int count);

  /// Button that opens the form of a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get recurrenceEdit;

  /// Button that ends a recurring transaction today.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get recurrenceStop;

  /// Title of the dialog before ending a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'End this recurring transaction?'**
  String get recurrenceStopTitle;

  /// Message of the dialog before ending a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Nothing new is recorded from tomorrow on; what\'s already recorded stays. You can start it again by editing its end.'**
  String get recurrenceStopMessage;

  /// Toast after a recurring transaction is ended.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction ended'**
  String get recurrenceStoppedToast;

  /// Button that deletes a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get recurrenceDelete;

  /// Title of the dialog before deleting a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Delete this recurring transaction?'**
  String get recurrenceDeleteTitle;

  /// Message of the dialog before deleting a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'It leaves your list and records nothing else. The transactions it already recorded stay.'**
  String get recurrenceDeleteMessage;

  /// Toast after a recurring transaction is deleted.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction deleted'**
  String get recurrenceDeletedToast;

  /// Toast title when ending or deleting a recurring transaction fails; the reason follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the recurring transaction'**
  String get recurrenceActionFailed;

  /// Toast after a recurring transaction is created.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction added'**
  String get recurrenceCreatedToast;

  /// Toast after a recurring transaction's changes are saved.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction saved'**
  String get recurrenceSavedToast;

  /// Label of a recurring transaction's rule on its page.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get recurrenceDetailRule;

  /// Label of a recurring transaction's first day on its page.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get recurrenceDetailStart;

  /// Label of a recurring transaction's last day on its page.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get recurrenceDetailEnd;

  /// A recurring transaction with no last day.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get recurrenceDetailNoEnd;

  /// Label of a recurring transaction's next occurrence on its page.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get recurrenceDetailNext;

  /// Heading of the next days a recurring transaction will record.
  ///
  /// In en, this message translates to:
  /// **'Next occurrences'**
  String get recurrenceDetailUpcoming;

  /// Shown when a recurring transaction records nothing in the coming year.
  ///
  /// In en, this message translates to:
  /// **'No occurrence in the next year.'**
  String get recurrenceDetailUpcomingEmpty;

  /// Heading of the transactions a recurring transaction recorded.
  ///
  /// In en, this message translates to:
  /// **'Already recorded'**
  String get recurrenceDetailCreated;

  /// Shown when a recurring transaction recorded nothing yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get recurrenceDetailCreatedEmpty;

  /// Title when the recurring transaction of a page no longer exists.
  ///
  /// In en, this message translates to:
  /// **'Recurring transaction not found'**
  String get recurrenceNotFoundTitle;

  /// Message when the recurring transaction of a page no longer exists.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get recurrenceNotFoundMessage;

  /// Switch of the new transaction form that makes it a recurring one.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get transactionFormRepeat;

  /// Under the repeat switch.
  ///
  /// In en, this message translates to:
  /// **'Recorded by itself on each day of the rule.'**
  String get transactionFormRepeatHint;

  /// Label of the first day of a new recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Starts on'**
  String get transactionFormStartsOn;

  /// Label of the day of a recurring transaction's next occurrence while it is edited.
  ///
  /// In en, this message translates to:
  /// **'Next occurrence'**
  String get transactionFormNextOccurrence;

  /// Label of the frequency of a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get transactionFormFrequency;

  /// Label of the interval of a recurring transaction (every 2 months).
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get transactionFormEvery;

  /// Label of how a recurring transaction ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get transactionFormEnds;

  /// An option of how a recurring transaction ends.
  ///
  /// In en, this message translates to:
  /// **'{end, select, never{Never} onDay{On a day} afterCount{After a number of times} other{Never}}'**
  String transactionFormEnd(String end);

  /// Label of the last day a recurring transaction may record on.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get transactionFormEndDate;

  /// Label of how many times a recurring transaction records before it ends.
  ///
  /// In en, this message translates to:
  /// **'Number of times'**
  String get transactionFormCount;

  /// Error when a recurring transaction ends before it starts.
  ///
  /// In en, this message translates to:
  /// **'The last day can\'t come before the start.'**
  String get transactionFormEndBeforeStart;

  /// The next days a rule gives, as a list.
  ///
  /// In en, this message translates to:
  /// **'Next: {dates}'**
  String transactionFormRulePreview(String dates);

  /// The last day a rule with an end gives (the preview ends the sentence).
  ///
  /// In en, this message translates to:
  /// **'The last one on {date}'**
  String transactionFormRuleLast(String date);

  /// When a rule gives no day from the start shown.
  ///
  /// In en, this message translates to:
  /// **'No occurrence is left with these choices.'**
  String get transactionFormRuleNone;

  /// Note of a monthly or yearly rule on a day past the 28th.
  ///
  /// In en, this message translates to:
  /// **'In shorter months, on the last day.'**
  String get transactionFormShortMonths;

  /// Error when the next occurrence picked is not after the last one recorded.
  ///
  /// In en, this message translates to:
  /// **'Pick a day after {date}, the last one recorded.'**
  String transactionFormAfterLast(String date);

  /// Banner of the recurring transaction form while editing.
  ///
  /// In en, this message translates to:
  /// **'Changes reach the next occurrences; the ones already recorded stay as they are.'**
  String get transactionFormRecurrenceHint;

  /// Banner of the form of a recurring transaction that ended.
  ///
  /// In en, this message translates to:
  /// **'This recurring transaction ended. Pick a later last day, or Never, to start it again.'**
  String get transactionFormRecurrenceEnded;

  /// Title of the form of a recurring transaction being edited.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring'**
  String get transactionFormEditRecurrence;

  /// Button that creates a recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'Add recurring'**
  String get transactionFormCreateRecurrence;

  /// Link from an occurrence's form to its recurring transaction.
  ///
  /// In en, this message translates to:
  /// **'See recurring'**
  String get transactionFormSeeRecurrence;

  /// Navigation label of the budgets page.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// Title of the budgets page.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get budgetsTitle;

  /// Description under the budgets page title.
  ///
  /// In en, this message translates to:
  /// **'A monthly limit for each expense category, with a warning before it runs out.'**
  String get budgetsDescription;

  /// Button that opens the form of a new budget, and that form's title.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get budgetsNew;

  /// What an edit of the current month's budgets reaches: each month gets a copy of the previous month's budgets when it starts.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to this month and the next ones.'**
  String get budgetsScopeCurrent;

  /// What an edit of a past month's budgets reaches: that month alone.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to {month} only.'**
  String budgetsScopePast(String month);

  /// Notice on a future month, which shows the current month's budgets read-only. {month} is the current month.
  ///
  /// In en, this message translates to:
  /// **'A projection: {month}\'s budgets are copied here when this month starts.'**
  String budgetsScopeProjected(String month);

  /// Title of the empty state of a month without budgets.
  ///
  /// In en, this message translates to:
  /// **'No budgets in {month}'**
  String budgetsEmptyTitle(String month);

  /// Message of the empty state of a month without budgets.
  ///
  /// In en, this message translates to:
  /// **'Set a limit for a category and see how much of it the month\'s expenses take.'**
  String get budgetsEmptyMessage;

  /// Title of the empty state of a future month when the current month has no budgets to copy.
  ///
  /// In en, this message translates to:
  /// **'Nothing to copy yet'**
  String get budgetsEmptyProjectedTitle;

  /// Message of the empty state of a future month. {month} is the current month.
  ///
  /// In en, this message translates to:
  /// **'Budgets created in {month} carry over to the next months.'**
  String budgetsEmptyProjectedMessage(String month);

  /// Why there is no New budget button: each category takes one budget per month.
  ///
  /// In en, this message translates to:
  /// **'Every expense category has a budget this month.'**
  String get budgetsAllBudgeted;

  /// Title of the error state of the budgets page.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your budgets'**
  String get budgetsLoadError;

  /// Read by screen readers while the budgets load.
  ///
  /// In en, this message translates to:
  /// **'Loading the budgets'**
  String get budgetsLoading;

  /// Heading of a month's budgets added up (one currency).
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get budgetsTotal;

  /// A budget's expenses so far out of its limit.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetsSpentOf(String spent, String limit);

  /// What a budget still allows this month.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetsRemaining(String amount);

  /// How much a budget's expenses passed its limit.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the limit'**
  String budgetsOver(String amount);

  /// Expenses the recurring entries will still add to a budget this month (not counted in its status).
  ///
  /// In en, this message translates to:
  /// **'+ {amount} projected'**
  String budgetsScheduled(String amount);

  /// Badge of a budget whose expenses reached its warning share.
  ///
  /// In en, this message translates to:
  /// **'Near the limit'**
  String get budgetStatusWarning;

  /// Badge of a budget whose expenses passed its limit.
  ///
  /// In en, this message translates to:
  /// **'Over the limit'**
  String get budgetStatusExceeded;

  /// Name shown for a budget whose category is not in the list.
  ///
  /// In en, this message translates to:
  /// **'Deleted category'**
  String get budgetsCategoryGone;

  /// Link in the budget form to the month's transactions of its category.
  ///
  /// In en, this message translates to:
  /// **'See entries'**
  String get budgetSeeTransactions;

  /// Title of the budget form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetFormEditTitle;

  /// First sentence of the budget form's description: the month it is for.
  ///
  /// In en, this message translates to:
  /// **'For {month}.'**
  String budgetFormMonth(String month);

  /// Label of the budget form's category field.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get budgetFormCategory;

  /// Placeholder of the budget form's category field.
  ///
  /// In en, this message translates to:
  /// **'Pick an expense category'**
  String get budgetFormCategoryPlaceholder;

  /// Label of the budget form's currency field.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get budgetFormCurrency;

  /// Under the budget form's currency field: nothing is converted.
  ///
  /// In en, this message translates to:
  /// **'Only expenses in this currency count.'**
  String get budgetFormCurrencyHint;

  /// Label of the budget form's limit field.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit'**
  String get budgetFormLimit;

  /// Label of the budget form's warning share field.
  ///
  /// In en, this message translates to:
  /// **'Warn at'**
  String get budgetFormWarnAt;

  /// Under the budget form's warning share field.
  ///
  /// In en, this message translates to:
  /// **'From this share of the limit the budget reads “Near the limit”, and one email goes out if budget alerts are on.'**
  String get budgetFormWarnAtHint;

  /// One choice of the warning share.
  ///
  /// In en, this message translates to:
  /// **'{percent} of the limit'**
  String budgetFormWarnAtOption(String percent);

  /// Button that creates a budget (form and empty state).
  ///
  /// In en, this message translates to:
  /// **'Create budget'**
  String get budgetFormCreate;

  /// Button that saves a budget's changes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get budgetFormSave;

  /// Button that deletes a budget.
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get budgetFormDelete;

  /// Title of the question before a budget is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this budget?'**
  String get budgetDeleteTitle;

  /// Before deleting a budget of the current month.
  ///
  /// In en, this message translates to:
  /// **'It leaves this month and the next ones. Its expenses stay.'**
  String get budgetDeleteMessageCurrent;

  /// Before deleting a budget of a past month.
  ///
  /// In en, this message translates to:
  /// **'It leaves {month} only. Its expenses stay.'**
  String budgetDeleteMessagePast(String month);

  /// Confirms a budget's deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get budgetDeleteConfirm;

  /// Toast after a budget is created.
  ///
  /// In en, this message translates to:
  /// **'Budget created'**
  String get budgetCreatedToast;

  /// Toast after a budget's changes are saved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSavedToast;

  /// Toast after a budget is deleted.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetDeletedToast;

  /// The server refused a second budget for a category in the same month.
  ///
  /// In en, this message translates to:
  /// **'This category already has a budget this month. Change its limit instead.'**
  String get budgetExists;

  /// Toast when a budget was deleted elsewhere while its form was open.
  ///
  /// In en, this message translates to:
  /// **'This budget no longer exists.'**
  String get budgetGone;

  /// Title of the dashboard section listing the budgets near or over their limit.
  ///
  /// In en, this message translates to:
  /// **'Budgets on alert'**
  String get dashboardBudgetsTitle;

  /// Link from the dashboard's budgets section to the budgets page.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardBudgetsSeeAll;

  /// Navigation label of the investments page.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get navInvestments;

  /// Title of the investments page.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get investmentsTitle;

  /// Description under the investments page title.
  ///
  /// In en, this message translates to:
  /// **'Your portfolio by type, with what you put in and what it returned.'**
  String get investmentsDescription;

  /// Button that opens the form of a new investment, and that form's title.
  ///
  /// In en, this message translates to:
  /// **'New investment'**
  String get investmentsNew;

  /// Error state of the investments page.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your investments.'**
  String get investmentsLoadError;

  /// Empty state title of the investments page.
  ///
  /// In en, this message translates to:
  /// **'No investments yet'**
  String get investmentsEmptyTitle;

  /// Empty state message of the investments page.
  ///
  /// In en, this message translates to:
  /// **'Add a stock, a fund, a CDB or any other investment, then record its buys, sales, payouts and quotes.'**
  String get investmentsEmptyMessage;

  /// Shown when the portfolio holds the server's maximum of investments.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit of 200 investments. Delete one to add another.'**
  String get investmentsLimitReached;

  /// Label of what a portfolio or an investment is worth now.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get investmentsValue;

  /// Label of everything put into an investment or portfolio (buys with their fees).
  ///
  /// In en, this message translates to:
  /// **'Put in'**
  String get investmentsContributed;

  /// Label of the total return (gains, payouts, less fees), as an amount and a percentage.
  ///
  /// In en, this message translates to:
  /// **'Total return'**
  String get investmentsReturn;

  /// Label of the dividends and interest received.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get investmentsIncome;

  /// Allocation legend entry gathering the smallest investment types.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get investmentsAllocationOthers;

  /// Investment type: fixed income (CDB, bonds).
  ///
  /// In en, this message translates to:
  /// **'Fixed income'**
  String get investmentTypeFixedIncome;

  /// Investment type: stocks.
  ///
  /// In en, this message translates to:
  /// **'Stocks'**
  String get investmentTypeStock;

  /// Investment type: real estate investment funds (FIIs in Brazil).
  ///
  /// In en, this message translates to:
  /// **'Real estate funds'**
  String get investmentTypeRealEstateFund;

  /// Investment type: exchange-traded funds.
  ///
  /// In en, this message translates to:
  /// **'ETFs'**
  String get investmentTypeEtf;

  /// Investment type: crypto assets.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get investmentTypeCrypto;

  /// Investment type: investment funds.
  ///
  /// In en, this message translates to:
  /// **'Funds'**
  String get investmentTypeFund;

  /// Investment type: private pension plans.
  ///
  /// In en, this message translates to:
  /// **'Pension'**
  String get investmentTypePension;

  /// Investment type: anything else.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get investmentTypeOther;

  /// How an investment is tracked: quantities at a unit price.
  ///
  /// In en, this message translates to:
  /// **'By units'**
  String get investmentModeUnits;

  /// How an investment is tracked: by its amount alone.
  ///
  /// In en, this message translates to:
  /// **'By value'**
  String get investmentModeValue;

  /// Row detail of an investment whose units were all sold.
  ///
  /// In en, this message translates to:
  /// **'Position closed'**
  String get investmentClosed;

  /// Row detail: units held times the last quote.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String investmentUnitsAt(String quantity, String price);

  /// Row detail: units held when there is no quote yet.
  ///
  /// In en, this message translates to:
  /// **'{quantity} units'**
  String investmentUnits(String quantity);

  /// Row detail of an investment tracked by value: the day of its last valuation.
  ///
  /// In en, this message translates to:
  /// **'Value as of {day}'**
  String investmentValuedOn(String day);

  /// Shown when an investment tracked by value has no valuation yet.
  ///
  /// In en, this message translates to:
  /// **'No valuation yet'**
  String get investmentNoValuation;

  /// Shown when an investment tracked by units has no quote yet.
  ///
  /// In en, this message translates to:
  /// **'No quote yet'**
  String get investmentNoQuote;

  /// Title of an investment page whose investment does not exist.
  ///
  /// In en, this message translates to:
  /// **'Investment not found'**
  String get investmentNotFoundTitle;

  /// Message of an investment page whose investment does not exist.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get investmentNotFoundMessage;

  /// Button recording a quote of an investment tracked by units.
  ///
  /// In en, this message translates to:
  /// **'Update quote'**
  String get investmentUpdateQuote;

  /// Button recording the current value of an investment tracked by value.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get investmentUpdateValue;

  /// Button opening an investment's form.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get investmentEdit;

  /// Label of the cost of what an investment still holds.
  ///
  /// In en, this message translates to:
  /// **'Cost of holdings'**
  String get investmentInvested;

  /// Label of the units held.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get investmentQuantity;

  /// Label of the average cost of a unit held.
  ///
  /// In en, this message translates to:
  /// **'Average price'**
  String get investmentAveragePrice;

  /// Label of the last quote of an investment tracked by units.
  ///
  /// In en, this message translates to:
  /// **'Last quote'**
  String get investmentLastQuote;

  /// The last quote and its day.
  ///
  /// In en, this message translates to:
  /// **'{price} on {day}'**
  String investmentQuoteOn(String price, String day);

  /// Label of the day of the last valuation of an investment tracked by value.
  ///
  /// In en, this message translates to:
  /// **'Last valuation'**
  String get investmentLastValuation;

  /// Label of the gain on what is still held.
  ///
  /// In en, this message translates to:
  /// **'Unrealized gain'**
  String get investmentUnrealizedGain;

  /// Label of the gain made on sales.
  ///
  /// In en, this message translates to:
  /// **'Realized gain'**
  String get investmentRealizedGain;

  /// Label of the fees paid on an investment.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get investmentFees;

  /// Title of the investment form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit investment'**
  String get investmentFormEditTitle;

  /// Description of the new investment form.
  ///
  /// In en, this message translates to:
  /// **'Record its movements on its page once it is created.'**
  String get investmentFormDescription;

  /// Label of the investment's name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get investmentFormName;

  /// Placeholder of the investment's name field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Petrobras, CDB Banco X'**
  String get investmentFormNamePlaceholder;

  /// Label of the investment's type field.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get investmentFormType;

  /// Placeholder of the investment's type field.
  ///
  /// In en, this message translates to:
  /// **'Pick a type'**
  String get investmentFormTypePlaceholder;

  /// Label of the choice between tracking by units and by value.
  ///
  /// In en, this message translates to:
  /// **'Track it'**
  String get investmentFormMode;

  /// Hint under the mode choice when tracking by units.
  ///
  /// In en, this message translates to:
  /// **'Quantities at a unit price, as on a brokerage note.'**
  String get investmentFormModeUnitsHint;

  /// Hint under the mode choice when tracking by value.
  ///
  /// In en, this message translates to:
  /// **'By the amount alone, as on a bank statement.'**
  String get investmentFormModeValueHint;

  /// Label of the investment's currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get investmentFormCurrency;

  /// Hint saying an investment's mode and currency are fixed after creation.
  ///
  /// In en, this message translates to:
  /// **'How it is tracked and its currency can’t change later.'**
  String get investmentFormFixedHint;

  /// Line of the edit form naming the fixed mode and currency.
  ///
  /// In en, this message translates to:
  /// **'{mode} · {currency}. The mode and currency can’t change once created.'**
  String investmentFormFixed(String mode, String currency);

  /// Label of the investment's ticker field.
  ///
  /// In en, this message translates to:
  /// **'Ticker (optional)'**
  String get investmentFormTicker;

  /// Placeholder of the ticker field.
  ///
  /// In en, this message translates to:
  /// **'e.g. PETR4'**
  String get investmentFormTickerPlaceholder;

  /// Hint under the ticker field.
  ///
  /// In en, this message translates to:
  /// **'Letters, digits, dots and hyphens.'**
  String get investmentFormTickerHint;

  /// Error of a ticker with other characters.
  ///
  /// In en, this message translates to:
  /// **'Use letters, digits, dots and hyphens, starting with a letter or digit.'**
  String get investmentTickerInvalid;

  /// Label of the account an investment is grouped under.
  ///
  /// In en, this message translates to:
  /// **'Account (optional)'**
  String get investmentFormAccount;

  /// Hint under the investment's account field.
  ///
  /// In en, this message translates to:
  /// **'Only for grouping: movements never change its balance.'**
  String get investmentFormAccountHint;

  /// Choice of no account for an investment.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get investmentFormNoAccount;

  /// Error when the linked account has another currency.
  ///
  /// In en, this message translates to:
  /// **'Pick an account in the investment’s currency.'**
  String get investmentAccountCurrencyMismatch;

  /// Submit button of the new investment form.
  ///
  /// In en, this message translates to:
  /// **'Create investment'**
  String get investmentFormCreate;

  /// Submit button of the investment form when editing.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get investmentFormSave;

  /// Button deleting an investment.
  ///
  /// In en, this message translates to:
  /// **'Delete investment'**
  String get investmentFormDelete;

  /// Title of the confirmation before deleting an investment.
  ///
  /// In en, this message translates to:
  /// **'Delete this investment?'**
  String get investmentDeleteTitle;

  /// Message of the confirmation before deleting an investment.
  ///
  /// In en, this message translates to:
  /// **'All its movements go too, and its payouts leave your income.'**
  String get investmentDeleteMessage;

  /// Confirm button of the investment deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get investmentDeleteConfirm;

  /// Toast after creating an investment.
  ///
  /// In en, this message translates to:
  /// **'Investment created.'**
  String get investmentCreatedToast;

  /// Toast after saving an investment.
  ///
  /// In en, this message translates to:
  /// **'Investment saved.'**
  String get investmentSavedToast;

  /// Toast after deleting an investment.
  ///
  /// In en, this message translates to:
  /// **'Investment deleted.'**
  String get investmentDeletedToast;

  /// Toast when an investment was deleted elsewhere while its form was open.
  ///
  /// In en, this message translates to:
  /// **'This investment no longer exists.'**
  String get investmentGone;

  /// Title of an investment's movements section.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get movementsTitle;

  /// Button opening the form of a new movement, and that form's title.
  ///
  /// In en, this message translates to:
  /// **'New movement'**
  String get movementsNew;

  /// Label of the movements' type filter.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get movementsFilter;

  /// Choice of every type in the movements filter.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get movementsFilterAll;

  /// Empty text of an investment's movements.
  ///
  /// In en, this message translates to:
  /// **'No movements yet. Record a buy or a valuation to start.'**
  String get movementsEmpty;

  /// Empty text of an investment's movements with a type filter.
  ///
  /// In en, this message translates to:
  /// **'No movements of this type.'**
  String get movementsEmptyFiltered;

  /// Error state of an investment's movements.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the movements.'**
  String get movementsLoadError;

  /// Shown when a next page of movements failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more movements.'**
  String get movementsLoadMoreError;

  /// Movement type: a buy or a deposit.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get movementTypeBuy;

  /// Movement type: a sale or a withdrawal.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get movementTypeSell;

  /// Movement type: dividends or interest received.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get movementTypeIncome;

  /// Movement type: a fee charged.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get movementTypeFee;

  /// Movement type: a valuation of an investment tracked by units (a quote).
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get movementTypeQuote;

  /// Movement type: a valuation of an investment tracked by value.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get movementTypeValuation;

  /// A movement of a type this version does not know.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get movementTypeUnknown;

  /// Movement row detail: units traded times the unit price.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String movementUnitsAt(String quantity, String price);

  /// Movement row detail: the fees of a trade.
  ///
  /// In en, this message translates to:
  /// **'fees {amount}'**
  String movementFees(String amount);

  /// Hint of the buy movement type.
  ///
  /// In en, this message translates to:
  /// **'Money put in. It doesn’t leave any account.'**
  String get movementHintBuy;

  /// Hint of the sale movement type.
  ///
  /// In en, this message translates to:
  /// **'Money taken out, with the gain or loss it made.'**
  String get movementHintSell;

  /// Hint of the payout movement type.
  ///
  /// In en, this message translates to:
  /// **'Dividends or interest: they count as income of the month.'**
  String get movementHintIncome;

  /// Hint of the fee movement type.
  ///
  /// In en, this message translates to:
  /// **'A custody or management fee, which lowers the return.'**
  String get movementHintFee;

  /// Hint of the quote movement type.
  ///
  /// In en, this message translates to:
  /// **'The price of one unit that day: it updates the current value.'**
  String get movementHintQuote;

  /// Hint of the valuation movement type.
  ///
  /// In en, this message translates to:
  /// **'What the statement shows that day: it updates the current value.'**
  String get movementHintValuation;

  /// Title of the movement form when editing; the type in lower case is not guaranteed.
  ///
  /// In en, this message translates to:
  /// **'Edit {type}'**
  String movementFormEditTitle(String type);

  /// Label of the movement type field.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get movementFormType;

  /// Label of the movement date field.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get movementFormDate;

  /// Error of a movement dated after today.
  ///
  /// In en, this message translates to:
  /// **'Pick today or an earlier day.'**
  String get movementFormDateFuture;

  /// Label of the units traded.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get movementFormQuantity;

  /// Hint under the quantity of a sale: the units held now.
  ///
  /// In en, this message translates to:
  /// **'You hold {quantity}.'**
  String movementFormHeld(String quantity);

  /// Label of the price per unit of a trade.
  ///
  /// In en, this message translates to:
  /// **'Unit price ({currency})'**
  String movementFormUnitPrice(String currency);

  /// Label of a quote's price per unit.
  ///
  /// In en, this message translates to:
  /// **'Unit quote ({currency})'**
  String movementFormQuote(String currency);

  /// Live total of a trade (quantity times unit price).
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String movementFormTotal(String total);

  /// Live total of a trade and the total with its fees (added on a buy, taken on a sale).
  ///
  /// In en, this message translates to:
  /// **'Total: {total} · with fees: {net}'**
  String movementFormTotalWithFees(String total, String net);

  /// Shown before a trade's total can be computed.
  ///
  /// In en, this message translates to:
  /// **'Type the quantity and the unit price to see the total.'**
  String get movementFormTotalPending;

  /// Label of the amount of a buy in value mode.
  ///
  /// In en, this message translates to:
  /// **'Amount put in'**
  String get movementFormAmountBuy;

  /// Label of the amount of a sale in value mode.
  ///
  /// In en, this message translates to:
  /// **'Amount taken out'**
  String get movementFormAmountSell;

  /// Label of the amount of a payout.
  ///
  /// In en, this message translates to:
  /// **'Amount received'**
  String get movementFormAmountIncome;

  /// Label of the amount of a fee.
  ///
  /// In en, this message translates to:
  /// **'Fee amount'**
  String get movementFormAmountFee;

  /// Label of the amount of a valuation.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get movementFormAmountValuation;

  /// Hint under the amount of a valuation.
  ///
  /// In en, this message translates to:
  /// **'The whole position’s value that day, which may be zero.'**
  String get movementFormValueHint;

  /// Label of a trade's fees.
  ///
  /// In en, this message translates to:
  /// **'Fees (optional)'**
  String get movementFormFees;

  /// Hint under a trade's fees.
  ///
  /// In en, this message translates to:
  /// **'Brokerage and other costs of this trade.'**
  String get movementFormFeesHint;

  /// Label of a payout's category.
  ///
  /// In en, this message translates to:
  /// **'Income category'**
  String get movementFormCategory;

  /// Hint under a payout's category.
  ///
  /// In en, this message translates to:
  /// **'Payouts show in this category on the dashboard.'**
  String get movementFormCategoryHint;

  /// Placeholder of a payout's category.
  ///
  /// In en, this message translates to:
  /// **'Pick a category'**
  String get movementFormCategoryPlaceholder;

  /// Submit button of the new movement form.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get movementFormCreate;

  /// Submit button of the movement form when editing.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get movementFormSave;

  /// Button deleting a movement.
  ///
  /// In en, this message translates to:
  /// **'Delete movement'**
  String get movementFormDelete;

  /// Error of a sale of more units than held on its day.
  ///
  /// In en, this message translates to:
  /// **'More than you held that day. You hold {quantity} now.'**
  String movementExceedsPosition(String quantity);

  /// Error of a sale of more units than held, when the units held are unknown.
  ///
  /// In en, this message translates to:
  /// **'More than you held that day.'**
  String get movementExceedsPositionUnknown;

  /// Alert when deleting or changing a movement would leave a later sale without enough units.
  ///
  /// In en, this message translates to:
  /// **'A later sale would sell more than you hold. Change or delete that sale first.'**
  String get movementDeleteUncovers;

  /// Alert when an investment holds the server's maximum of movements.
  ///
  /// In en, this message translates to:
  /// **'This investment reached the limit of 5,000 movements.'**
  String get movementLimitReached;

  /// Title of the confirmation before deleting a movement.
  ///
  /// In en, this message translates to:
  /// **'Delete this movement?'**
  String get movementDeleteTitle;

  /// Message of the confirmation before deleting a movement.
  ///
  /// In en, this message translates to:
  /// **'The position is recalculated without it.'**
  String get movementDeleteMessage;

  /// Confirm button of the movement deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get movementDeleteConfirm;

  /// Toast after recording a movement.
  ///
  /// In en, this message translates to:
  /// **'Movement recorded.'**
  String get movementCreatedToast;

  /// Toast after saving a movement.
  ///
  /// In en, this message translates to:
  /// **'Movement saved.'**
  String get movementSavedToast;

  /// Toast after deleting a movement.
  ///
  /// In en, this message translates to:
  /// **'Movement deleted.'**
  String get movementDeletedToast;

  /// Toast when a movement or its investment was deleted elsewhere.
  ///
  /// In en, this message translates to:
  /// **'This movement no longer exists.'**
  String get movementGone;

  /// Title of the settings card with the connected AI assistants.
  ///
  /// In en, this message translates to:
  /// **'Assistants'**
  String get assistantsTitle;

  /// Line under the title of the assistants card.
  ///
  /// In en, this message translates to:
  /// **'AI assistants that read your finances. Changing your password disconnects them all.'**
  String get assistantsDescription;

  /// The permission to read, on the page that connects an assistant and in the settings.
  ///
  /// In en, this message translates to:
  /// **'See your finances: accounts, transactions, budgets and investments. It changes nothing.'**
  String get assistantsScopeRead;

  /// A permission this version of the app does not know, by its technical name.
  ///
  /// In en, this message translates to:
  /// **'Another permission: {scope}'**
  String assistantsScopeUnknown(String scope);

  /// Badge of an assistant that reads nothing for now.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get assistantsPaused;

  /// Line under an assistant that was connected and never used.
  ///
  /// In en, this message translates to:
  /// **'Has not read anything yet'**
  String get assistantsNeverUsed;

  /// Line under an assistant: when it last read something.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String assistantsLastUsed(String date);

  /// Button that pauses an assistant.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get assistantsPause;

  /// Read by screen readers for the button that pauses an assistant.
  ///
  /// In en, this message translates to:
  /// **'Pause {name}'**
  String assistantsPauseLabel(String name);

  /// Button that lets a paused assistant read again.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get assistantsResume;

  /// Read by screen readers for the button that resumes an assistant.
  ///
  /// In en, this message translates to:
  /// **'Resume {name}'**
  String assistantsResumeLabel(String name);

  /// Button that disconnects an assistant, on the card and in the question asked first.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get assistantsDisconnect;

  /// Read by screen readers for the button that disconnects an assistant.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {name}'**
  String assistantsDisconnectLabel(String name);

  /// Title of the question before disconnecting an assistant.
  ///
  /// In en, this message translates to:
  /// **'Disconnect {name}?'**
  String assistantsDisconnectTitle(String name);

  /// Text of the question before disconnecting an assistant.
  ///
  /// In en, this message translates to:
  /// **'Its access ends now. To use it again, connect it again from the assistant.'**
  String get assistantsDisconnectDescription;

  /// Toast after pausing an assistant.
  ///
  /// In en, this message translates to:
  /// **'{name} is paused.'**
  String assistantsPausedToast(String name);

  /// Toast after resuming an assistant.
  ///
  /// In en, this message translates to:
  /// **'{name} can read again.'**
  String assistantsResumedToast(String name);

  /// Toast after disconnecting an assistant.
  ///
  /// In en, this message translates to:
  /// **'{name} was disconnected.'**
  String assistantsDisconnectedToast(String name);

  /// Toast when the assistant to pause or resume was disconnected elsewhere.
  ///
  /// In en, this message translates to:
  /// **'{name} had already been disconnected.'**
  String assistantsGone(String name);

  /// Title of the error when pausing, resuming or disconnecting an assistant fails.
  ///
  /// In en, this message translates to:
  /// **'Nothing changed for {name}'**
  String assistantsChangeFailed(String name);

  /// Error title on the assistants card.
  ///
  /// In en, this message translates to:
  /// **'The assistants could not be loaded'**
  String get assistantsLoadFailed;

  /// Title of the part that explains how to connect an assistant.
  ///
  /// In en, this message translates to:
  /// **'Connect an assistant'**
  String get assistantsConnectTitle;

  /// How to connect an assistant, above the address of the MCP server.
  ///
  /// In en, this message translates to:
  /// **'In Claude or ChatGPT, add a custom connector with this address. You come back here to allow it.'**
  String get assistantsConnectHelp;

  /// Button that copies the address of the MCP server.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get assistantsCopyAddress;

  /// Toast after copying the address of the MCP server.
  ///
  /// In en, this message translates to:
  /// **'Address copied.'**
  String get assistantsAddressCopied;

  /// Title of the page that connects an assistant while it reads who is asking.
  ///
  /// In en, this message translates to:
  /// **'Connect an assistant'**
  String get connectAssistantLoadingTitle;

  /// Title of the page where the person allows an assistant. {name} is the name the assistant gives itself.
  ///
  /// In en, this message translates to:
  /// **'Connect {name} to Monthra?'**
  String connectAssistantTitle(String name);

  /// Line under the title of the page that connects an assistant.
  ///
  /// In en, this message translates to:
  /// **'Continue only if you started this connection.'**
  String get connectAssistantSubtitle;

  /// The domain the server checked the assistant against.
  ///
  /// In en, this message translates to:
  /// **'Verified domain: {host}'**
  String connectAssistantHost(String host);

  /// The signed-in account the assistant would read.
  ///
  /// In en, this message translates to:
  /// **'Account: {email}'**
  String connectAssistantAccount(String email);

  /// Warning that the data read leaves Monthra.
  ///
  /// In en, this message translates to:
  /// **'What {name} looks up is sent to the company behind it.'**
  String connectAssistantSharing(String name);

  /// How to take the access back.
  ///
  /// In en, this message translates to:
  /// **'You can pause or disconnect it at any time, in Settings.'**
  String get connectAssistantControl;

  /// Button that allows the assistant, after the password.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectAssistantApprove;

  /// Button that refuses the assistant.
  ///
  /// In en, this message translates to:
  /// **'Don\'t connect'**
  String get connectAssistantDeny;

  /// Title once the assistant was allowed.
  ///
  /// In en, this message translates to:
  /// **'{name} is connected'**
  String connectAssistantDoneTitle(String name);

  /// Title once the assistant was refused.
  ///
  /// In en, this message translates to:
  /// **'Nothing was connected'**
  String get connectAssistantDeniedTitle;

  /// Shown while the browser goes back to the assistant.
  ///
  /// In en, this message translates to:
  /// **'Taking you back to {name}. If nothing happens, use the button.'**
  String connectAssistantLeaving(String name);

  /// Button that goes back to the assistant.
  ///
  /// In en, this message translates to:
  /// **'Back to {name}'**
  String connectAssistantReturn(String name);

  /// Title when the request expired, was answered or belongs to another account.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer valid'**
  String get connectAssistantGoneTitle;

  /// Explains a request that can no longer be answered.
  ///
  /// In en, this message translates to:
  /// **'It expired, was already answered or was opened with another account. Start again from the assistant.'**
  String get connectAssistantGone;

  /// Title when the server could not take the assistant's request.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get connectAssistantRefusedTitle;

  /// The server could not read who the assistant is.
  ///
  /// In en, this message translates to:
  /// **'The assistant did not answer the check. Try again in a few minutes.'**
  String get connectAssistantUnavailable;

  /// The assistant is not one of those the server allows.
  ///
  /// In en, this message translates to:
  /// **'Monthra does not recognize this assistant. Claude and ChatGPT work today.'**
  String get connectAssistantUnknownClient;

  /// The assistant's request was malformed, or any other reason.
  ///
  /// In en, this message translates to:
  /// **'The assistant\'s request arrived incomplete. Start again from it.'**
  String get connectAssistantInvalid;

  /// Title when the account holds as many assistants as it can.
  ///
  /// In en, this message translates to:
  /// **'Assistant limit reached'**
  String get connectAssistantFullTitle;

  /// What to do when the account holds as many assistants as it can.
  ///
  /// In en, this message translates to:
  /// **'Disconnect one in Settings and start again from the assistant.'**
  String get connectAssistantFull;

  /// Button that leaves the page when there is nothing to answer.
  ///
  /// In en, this message translates to:
  /// **'Go to the dashboard'**
  String get connectAssistantHome;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
