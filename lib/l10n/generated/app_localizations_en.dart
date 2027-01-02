// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get preferencesLanguage => 'Language';

  @override
  String get preferencesTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get authTagline => 'Your finances, month by month.';

  @override
  String get authSignInTitle => 'Sign in';

  @override
  String get authSignInSubtitle => 'Welcome back.';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authNewPasswordHint => 'At least 10 characters.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPasswordLink => 'Forgot your password?';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authNoAccount => 'New to Monthra?';

  @override
  String get authCreateAccountLink => 'Create an account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authNoticeSessionExpired => 'Your session ended. Sign in again.';

  @override
  String get authNoticePasswordReset =>
      'Password changed. Sign in with the new one.';

  @override
  String get authNoticeMfaExpired =>
      'The verification step expired. Sign in again.';

  @override
  String get authEmailNotVerified =>
      'Confirm your email before signing in. The link is in your inbox.';

  @override
  String get authResendVerification => 'Resend the email';

  @override
  String authResendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String authVerificationSent(String email) {
    return 'We sent a new link to $email.';
  }

  @override
  String get authMfaTitle => 'Two-step verification';

  @override
  String get authMfaSubtitle =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get authMfaCodeLabel => 'Code';

  @override
  String get authMfaRecoverySubtitle =>
      'Enter one of your recovery codes. Each one works once.';

  @override
  String get authMfaRecoveryLabel => 'Recovery code';

  @override
  String get authMfaUseRecovery => 'Use a recovery code';

  @override
  String get authMfaUseApp => 'Use the authenticator app';

  @override
  String get authMfaVerifyButton => 'Verify';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterSubtitle =>
      'Expenses, income and investments in one place.';

  @override
  String get authNameLabel => 'Name';

  @override
  String get authRegisterButton => 'Create account';

  @override
  String get authCheckInboxTitle => 'Check your inbox';

  @override
  String authCheckInboxMessage(String email) {
    return 'We sent a confirmation link to $email. It works for 30 minutes. If it doesn\'t arrive, check the spam folder.';
  }

  @override
  String get authForgotTitle => 'Reset your password';

  @override
  String get authForgotSubtitle =>
      'Enter your account\'s email and we\'ll send you a link.';

  @override
  String get authForgotButton => 'Send link';

  @override
  String authForgotSentMessage(String email) {
    return 'If there is an account for $email, a reset link is on its way. It works for 15 minutes.';
  }

  @override
  String get authResetTitle => 'Choose a new password';

  @override
  String get authResetSubtitle => 'Every device will be signed out.';

  @override
  String get authResetButton => 'Change password';

  @override
  String get authLinkInvalidTitle => 'This link no longer works';

  @override
  String get authResetLinkInvalidMessage =>
      'It expired or was already used. Ask for a new one.';

  @override
  String get authRequestNewLink => 'Ask for a new link';

  @override
  String get authVerifyingTitle => 'Confirming your email…';

  @override
  String get authVerifiedTitle => 'Email confirmed';

  @override
  String get authVerifiedMessage => 'Your account is ready. Sign in to start.';

  @override
  String get authVerifyLinkInvalidMessage =>
      'It expired or was already used. Enter your email to get a new one.';

  @override
  String get authContinue => 'Continue';

  @override
  String get appUnavailableTitle => 'We can\'t reach Monthra';

  @override
  String get appRetry => 'Try again';

  @override
  String get appLoading => 'Loading';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'The address may be wrong, or the page moved.';

  @override
  String get notFoundHome => 'Go to the start';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardPreviousMonth => 'Previous month';

  @override
  String get dashboardNextMonth => 'Next month';

  @override
  String get dashboardThisMonth => 'This month';

  @override
  String get dashboardRefresh => 'Refresh';

  @override
  String get dashboardLoading => 'Loading the dashboard';

  @override
  String get dashboardLoadError => 'We couldn\'t load your dashboard';

  @override
  String get dashboardEmptyTitle => 'No accounts yet';

  @override
  String get dashboardEmptyMessage =>
      'Your month shows up here once you add an account.';

  @override
  String get dashboardBalance => 'Balance';

  @override
  String dashboardBalanceOn(String date) {
    return 'On $date';
  }

  @override
  String get dashboardIncome => 'Income';

  @override
  String get dashboardExpenses => 'Expenses';

  @override
  String get dashboardNet => 'Month result';

  @override
  String get dashboardNetHint => 'Income minus expenses';

  @override
  String dashboardScheduled(String amount) {
    return '$amount still scheduled';
  }

  @override
  String get dashboardNothingScheduled => 'Nothing else scheduled';

  @override
  String get dashboardUpcomingTitle => 'Coming up';

  @override
  String dashboardUpcomingDescription(int days) {
    return 'Next $days days';
  }

  @override
  String dashboardUpcomingEmpty(int days) {
    return 'Nothing coming up in the next $days days.';
  }

  @override
  String get dashboardUpcomingSeeAll => 'See all';

  @override
  String get dashboardUpcomingLoadError => 'Couldn\'t load what\'s coming up';

  @override
  String get dashboardUpcomingLoading => 'Loading what\'s coming up';

  @override
  String get dashboardByCategory => 'By category';

  @override
  String get dashboardCategoryKind => 'Show';

  @override
  String get dashboardNoExpenses => 'No expenses this month';

  @override
  String get dashboardNoIncome => 'No income this month';

  @override
  String get dashboardOtherCategories => 'Others';

  @override
  String get dashboardUnknownCategory => 'Category';

  @override
  String dashboardEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String dashboardCategoryShare(String name, String amount, String percent) {
    return '$name: $amount, $percent';
  }

  @override
  String dashboardExpensesChart(String parts) {
    return 'Expenses by category: $parts';
  }

  @override
  String dashboardIncomeChart(String parts) {
    return 'Income by category: $parts';
  }

  @override
  String get dashboardCashFlow => 'Income and expenses';

  @override
  String get dashboardLast12Months => 'Last 12 months';

  @override
  String dashboardCashFlowChart(
    String first,
    String last,
    String month,
    String income,
    String expense,
  ) {
    return 'Income and expenses from $first to $last. In $month: income $income, expenses $expense.';
  }

  @override
  String get dashboardNetWorth => 'Net worth';

  @override
  String dashboardNetWorthChart(
    String first,
    String last,
    String start,
    String end,
  ) {
    return 'Net worth from $first to $last: from $start to $end.';
  }

  @override
  String get dashboardNoNetWorth =>
      'Months still to come have no net worth yet.';

  @override
  String get dashboardAccounts => 'Accounts';

  @override
  String get dashboardArchived => 'Archived';

  @override
  String get dashboardUnknownAccount => 'Account';

  @override
  String get accountTypeChecking => 'Checking';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBrokerage => 'Brokerage';

  @override
  String get accountTypeOther => 'Account';

  @override
  String get errorInvalidCredentials => 'Wrong email or password.';

  @override
  String errorRateLimited(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get errorRateLimitedSoon =>
      'Too many attempts. Try again in a moment.';

  @override
  String get errorCaptcha =>
      'Too many attempts in a row. Wait a few minutes and try again.';

  @override
  String get authCaptchaLabel => 'Security check';

  @override
  String get authCaptchaPrompt =>
      'Too many attempts in a row. Complete the security check below to go on.';

  @override
  String get authCaptchaRejected =>
      'The security check wasn\'t accepted. Try it again below.';

  @override
  String get authCaptchaFailed =>
      'The security check couldn\'t load. Check your connection and try again.';

  @override
  String get authCaptchaUnsupported =>
      'This browser can\'t run the security check. Update it or use another one.';

  @override
  String get authCaptchaHint => 'Waiting for the security check…';

  @override
  String get errorMfaCodeInvalid =>
      'Wrong or already used code. Wait for the next one.';

  @override
  String get errorOffline =>
      'No connection to the server. Check your internet.';

  @override
  String get errorTimeout => 'The server took too long to answer. Try again.';

  @override
  String get errorUnavailable =>
      'The service is unavailable right now. Try again in a moment.';

  @override
  String get errorCheckFields => 'Check the highlighted fields.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String errorReference(String id) {
    return 'Reference: $id';
  }

  @override
  String get errorFieldRequired => 'Required.';

  @override
  String get errorEmailInvalid => 'Enter a valid email.';

  @override
  String get errorFieldInvalid => 'Invalid value.';

  @override
  String errorTooShort(int min) {
    return 'Use at least $min characters.';
  }

  @override
  String errorTooLong(int max) {
    return 'Use at most $max characters.';
  }

  @override
  String get errorPasswordBreached =>
      'This password appeared in data breaches. Choose another one.';

  @override
  String get errorMfaCodeFormat => 'Enter the 6 digits.';

  @override
  String get appClose => 'Close';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfileTitle => 'Profile';

  @override
  String get settingsProfileDescription => 'How Monthra addresses you.';

  @override
  String get settingsNameLabel => 'Name';

  @override
  String get settingsSaveName => 'Save name';

  @override
  String get settingsNameSaved => 'Name saved.';

  @override
  String get settingsEmailLabel => 'Email';

  @override
  String get settingsEmailHint =>
      'The address you sign in with. It can\'t be changed yet.';

  @override
  String get settingsPreferencesTitle => 'Preferences';

  @override
  String get settingsPreferencesDescription =>
      'Saved to your account, on every device.';

  @override
  String get settingsLanguageDescription => 'The app and the emails you get.';

  @override
  String get settingsThemeDescription => 'System follows your device.';

  @override
  String get settingsCurrencyLabel => 'Default currency';

  @override
  String get settingsCurrencyDescription =>
      'Suggested when you add an account.';

  @override
  String get settingsBudgetAlertsLabel => 'Budget alert emails';

  @override
  String get settingsBudgetAlertsDescription =>
      'An email when a budget reaches its warning level or its limit.';

  @override
  String get settingsSaveFailed => 'Your change wasn\'t saved';

  @override
  String get currencyBrl => 'Brazilian real (BRL)';

  @override
  String get currencyUsd => 'US dollar (USD)';

  @override
  String get currencyEur => 'Euro (EUR)';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navSettings => 'Settings';

  @override
  String get navMore => 'More';

  @override
  String get shellNavigationLabel => 'Main navigation';

  @override
  String get shellSignOut => 'Sign out';

  @override
  String get shellSignOutFailed => 'You\'re still signed in';

  @override
  String get shellDesignSystem => 'Design system';

  @override
  String shellSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get settingsSecurityTitle => 'Security';

  @override
  String get settingsSecurityDescription =>
      'Your password and two-step verification.';

  @override
  String get settingsPasswordLabel => 'Password';

  @override
  String get settingsPasswordDescription =>
      'Changing it signs out your other sessions.';

  @override
  String get settingsPasswordChange => 'Change password';

  @override
  String get passwordPageDescription =>
      'Type your current password, then the new one.';

  @override
  String get passwordCurrentLabel => 'Current password';

  @override
  String get passwordNewLabel => 'New password';

  @override
  String get passwordSubmit => 'Save new password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get passwordChangedDescription =>
      'Your other sessions were signed out.';

  @override
  String get errorPasswordIncorrect => 'That is not your current password.';

  @override
  String get settingsMfaLabel => 'Two-step verification';

  @override
  String get settingsMfaOn => 'On';

  @override
  String get settingsMfaOff => 'Off';

  @override
  String get settingsMfaOnDescription =>
      'Signing in also asks for a code from your authenticator app.';

  @override
  String get settingsMfaOffDescription =>
      'Ask for a code from an authenticator app when signing in, besides the password.';

  @override
  String get settingsMfaTurnOn => 'Turn on';

  @override
  String get settingsMfaTurnOff => 'Turn off';

  @override
  String get settingsRecoveryCodesLabel => 'Recovery codes';

  @override
  String settingsRecoveryCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes left.',
      one: '1 code left.',
      zero: 'No codes left.',
    );
    return '$_temp0 Each one signs you in once without the app.';
  }

  @override
  String get settingsRecoveryCodesLow => 'Create new ones before they run out.';

  @override
  String get settingsRecoveryCodesNew => 'Create new codes';

  @override
  String get mfaEnableTitle => 'Turn on two-step verification';

  @override
  String get mfaEnablePasswordDescription => 'Confirm your password to start.';

  @override
  String get mfaContinue => 'Continue';

  @override
  String get mfaScanDescription =>
      'Add Monthra to your authenticator app, then type the code it shows.';

  @override
  String get mfaScanStep => 'Scan this QR code with the app.';

  @override
  String get mfaQrLabel => 'QR code to add Monthra to your authenticator app';

  @override
  String get mfaOpenAuthenticator => 'Open in the authenticator app';

  @override
  String get mfaNoAuthenticator =>
      'No authenticator app opened. Type the key instead.';

  @override
  String get mfaSecretLabel => 'Or type this key in the app';

  @override
  String get mfaCopySecret => 'Copy key';

  @override
  String get mfaSecretCopied => 'Key copied.';

  @override
  String get mfaConfirmStep => 'Then type the 6-digit code the app shows.';

  @override
  String get mfaEnableSubmit => 'Turn on';

  @override
  String get mfaSetupExpired => 'The setup expired. Start again.';

  @override
  String get mfaAlreadyOn => 'Two-step verification is already on.';

  @override
  String get mfaAlreadyOff => 'Two-step verification is off.';

  @override
  String get mfaEnabledToast => 'Two-step verification turned on';

  @override
  String get mfaDisableTitle => 'Turn off two-step verification';

  @override
  String get mfaDisableDescription =>
      'Signing in will ask only for your email and password. Confirm with your password and a code.';

  @override
  String get mfaDisableSubmit => 'Turn off';

  @override
  String get mfaDisabledToast => 'Two-step verification turned off';

  @override
  String get recoveryRegenerateDescription =>
      'The codes you have now stop working. Confirm with your password and a code.';

  @override
  String get recoveryRegenerateSubmit => 'Create new codes';

  @override
  String get recoveryCodesTitle => 'Save your recovery codes';

  @override
  String get recoveryCodesDescription =>
      'Each code signs you in once if you lose the authenticator app. They are shown only now: keep them somewhere safe, like a password manager.';

  @override
  String get recoveryCodesListLabel => 'Recovery codes';

  @override
  String get recoveryCodesCopy => 'Copy all';

  @override
  String get recoveryCodesCopied => 'Codes copied.';

  @override
  String get recoveryCodesSaved => 'I saved these codes somewhere safe';

  @override
  String get recoveryCodesDone => 'Done';

  @override
  String get recoveryCodesLeaveTitle => 'Leave without saving the codes?';

  @override
  String get recoveryCodesLeaveDescription =>
      'They will not be shown again. You can create new ones in Settings.';

  @override
  String get recoveryCodesLeave => 'Leave';

  @override
  String get recoveryCodesStay => 'Stay';

  @override
  String get recoveryCodesNewToast => 'New recovery codes created';

  @override
  String get appCancel => 'Cancel';

  @override
  String get sessionsTitle => 'Sessions';

  @override
  String get sessionsDescription =>
      'Devices signed in to your account. Sign out any you don\'t recognize.';

  @override
  String get sessionsThisDevice => 'This device';

  @override
  String get sessionsActiveNow => 'In use now';

  @override
  String sessionsLastActive(String date) {
    return 'Last active $date';
  }

  @override
  String sessionsIp(String ip) {
    return 'IP $ip';
  }

  @override
  String sessionsDevice(String browser, String os) {
    return '$browser on $os';
  }

  @override
  String sessionsApp(String os) {
    return 'Monthra app on $os';
  }

  @override
  String get sessionsUnknownDevice => 'Unknown device';

  @override
  String get sessionsRevoke => 'Sign out';

  @override
  String sessionsRevokeLabel(String device) {
    return 'Sign out $device';
  }

  @override
  String get sessionsRevoked => 'Session signed out.';

  @override
  String get sessionsRevokeOthers => 'Sign out of all other sessions';

  @override
  String get sessionsRevokeOthersTitle => 'Sign out of every other session?';

  @override
  String get sessionsRevokeOthersDescription =>
      'The other devices will have to sign in again. This one stays signed in.';

  @override
  String get sessionsRevokeOthersConfirm => 'Sign out others';

  @override
  String get sessionsOthersRevoked => 'Other sessions signed out.';

  @override
  String get sessionsNoOthers => 'No other device is signed in.';

  @override
  String get sessionsLoadFailed => 'Couldn\'t load the sessions';

  @override
  String get sessionsRevokeFailed => 'The session was not signed out';

  @override
  String get settingsDataTitle => 'Your data';

  @override
  String get settingsDataDescription =>
      'Take a copy of everything in your account, or delete it.';

  @override
  String get settingsExportLabel => 'Export my data';

  @override
  String get settingsExportDescription =>
      'A ZIP file with your records in JSON. We email you after each export.';

  @override
  String get settingsExportOpen => 'Export';

  @override
  String get settingsDeleteLabel => 'Delete account';

  @override
  String get settingsDeleteDescription =>
      'Erases the account and all its data. This cannot be undone.';

  @override
  String get settingsDeleteOpen => 'Delete my account';

  @override
  String get exportDataTitle => 'Export my data';

  @override
  String get exportDataDescription =>
      'Download a copy of everything your account holds, to keep or to take to another service.';

  @override
  String get exportDataContentsTitle => 'What the file holds';

  @override
  String get exportDataIncludes =>
      'Your profile, accounts, categories, transactions, recurrences, budgets, investments and their movements, sessions and security events, as JSON files.';

  @override
  String get exportDataExcludes =>
      'Never your password, the two-step verification key or the recovery codes.';

  @override
  String exportDataEmail(String email) {
    return 'Each export sends an email to $email. You can export a few times per hour.';
  }

  @override
  String get exportDataConfirmTitle => 'Confirm it\'s you';

  @override
  String get exportDataSubmit => 'Export';

  @override
  String get exportDataBusy => 'Preparing the file…';

  @override
  String get exportDataReadyTitle => 'Your file is ready';

  @override
  String exportDataReadyDescription(String name) {
    return '$name. Save it somewhere only you can open: it holds your financial records.';
  }

  @override
  String get exportDataSave => 'Save file';

  @override
  String get fileSaved => 'File saved';

  @override
  String get fileNotSaved =>
      'The file was not saved. You can save it again without a new export.';

  @override
  String get fileSaveFailed => 'The file could not be saved. Try again.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountDescription =>
      'This erases your account and everything in it, on every device.';

  @override
  String get deleteAccountWhatTitle => 'What happens';

  @override
  String get deleteAccountErased =>
      'Your accounts, transactions, categories, recurrences, budgets and investments are erased.';

  @override
  String get deleteAccountSignedOut =>
      'Every session ends, on this device and the others.';

  @override
  String get deleteAccountKept =>
      'Only the security log is kept, without addresses, for its retention period.';

  @override
  String deleteAccountEmail(String email) {
    return 'We email $email to confirm.';
  }

  @override
  String get deleteAccountFinal => 'This cannot be undone.';

  @override
  String get deleteAccountExportFirst => 'Export my data first';

  @override
  String get deleteAccountConfirmTitle => 'Confirm it\'s you';

  @override
  String get deleteAccountSubmit => 'Delete account';

  @override
  String get deleteAccountDialogTitle => 'Delete your account for good?';

  @override
  String get deleteAccountDialogDescription =>
      'Your data is erased now and cannot be recovered.';

  @override
  String get deleteAccountDialogConfirm => 'Delete for good';

  @override
  String get authNoticeAccountDeleted =>
      'Your account and its data were deleted. We sent you a confirmation email.';

  @override
  String get recoveryCodesDownload => 'Download .txt';

  @override
  String get recoveryCodesFileTitle => 'Monthra recovery codes';

  @override
  String recoveryCodesFileAccount(String email) {
    return 'Account: $email';
  }

  @override
  String recoveryCodesFileCreated(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Created: $dateString';
  }

  @override
  String get recoveryCodesFileNote =>
      'Each code signs you in once, in place of a code from the authenticator app.';

  @override
  String get navAccounts => 'Accounts';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsDescription =>
      'Bank accounts, cards, cash and brokers, with their balance today.';

  @override
  String get accountsNew => 'New account';

  @override
  String get accountsEmptyTitle => 'No accounts yet';

  @override
  String get accountsEmptyMessage =>
      'Add where your money is: a bank account, a card, cash or a broker.';

  @override
  String get accountsCreateFirst => 'Create account';

  @override
  String get accountsLoadError => 'Couldn\'t load your accounts';

  @override
  String get accountsLoading => 'Loading the accounts';

  @override
  String accountsGroupTotal(String currency) {
    return 'Total in $currency';
  }

  @override
  String accountsShowArchived(int count) {
    return 'Show archived ($count)';
  }

  @override
  String get accountsHideArchived => 'Hide archived';

  @override
  String get accountsArchivedTitle => 'Archived';

  @override
  String get accountsArchived => 'Archived';

  @override
  String get accountsImported => 'Imported';

  @override
  String accountsCardAvailable(String amount) {
    return '$amount available';
  }

  @override
  String accountsCardDue(int day) {
    return 'Due on day $day';
  }

  @override
  String get accountFormEditTitle => 'Edit account';

  @override
  String get accountFormNewDescription =>
      'Its type and currency can\'t change later.';

  @override
  String get accountFormName => 'Name';

  @override
  String get accountFormType => 'Type';

  @override
  String get accountFormCurrency => 'Currency';

  @override
  String get accountFormFixed =>
      'The type and currency of an account never change.';

  @override
  String get accountFormInitialBalance => 'Initial balance';

  @override
  String get accountFormInitialBalanceHint =>
      'What it holds today, before anything you record here.';

  @override
  String get accountFormInitialBalanceEditHint =>
      'The balance before the transactions recorded here: changing it moves every balance.';

  @override
  String get accountFormNegative => 'Negative balance (overdraft)';

  @override
  String get accountFormCardDebt => 'Debt today';

  @override
  String get accountFormCardDebtHint =>
      'What you owe on the card today, before anything you record here.';

  @override
  String get accountFormCardDebtEdit => 'Opening debt';

  @override
  String get accountFormCardDebtEditHint =>
      'What the card owed before the transactions recorded here: changing it moves every invoice.';

  @override
  String get accountFormCardCredit => 'The card is in credit';

  @override
  String get accountFormClosingDay => 'Closing day';

  @override
  String get accountFormDueDay => 'Due day';

  @override
  String get accountFormDayHint => 'In shorter months, the last day.';

  @override
  String accountFormDay(int day) {
    return 'Day $day';
  }

  @override
  String get accountFormLimit => 'Credit limit';

  @override
  String get accountFormLimitHint => 'Optional.';

  @override
  String accountFormCyclePreview(String closing, String due) {
    return 'The next invoice closes on $closing and is due on $due.';
  }

  @override
  String get accountFormCreate => 'Create account';

  @override
  String get accountFormSave => 'Save changes';

  @override
  String get accountFormCreated => 'Account created';

  @override
  String get accountFormSaved => 'Changes saved';

  @override
  String get accountFormLimitReached =>
      'You\'ve reached the limit of accounts. Archive or delete one first.';

  @override
  String get formDiscardTitle => 'Discard changes?';

  @override
  String get formDiscard => 'Discard';

  @override
  String get formKeepEditing => 'Keep editing';

  @override
  String get accountFormDayPlaceholder => 'Choose';

  @override
  String get accountDetailBalance => 'Balance today';

  @override
  String accountDetailProjected(String amount) {
    return 'With future transactions: $amount';
  }

  @override
  String get accountDetailEdit => 'Edit';

  @override
  String get accountDetailArchive => 'Archive';

  @override
  String get accountDetailUnarchive => 'Unarchive';

  @override
  String get accountDetailDelete => 'Delete';

  @override
  String get accountDetailArchivedToast => 'Account archived';

  @override
  String get accountDetailUnarchivedToast => 'Account unarchived';

  @override
  String get accountDetailArchivedNotice =>
      'Archived: it keeps its history, out of your lists and new transactions.';

  @override
  String get accountDetailActionFailed => 'Couldn\'t change the account';

  @override
  String get accountDeleteTitle => 'Delete this account?';

  @override
  String get accountDeleteMessage =>
      'It goes for good. Only an account without transactions can be deleted; archive one that has them.';

  @override
  String get accountDeletedToast => 'Account deleted';

  @override
  String get accountInUseTitle => 'This account has transactions';

  @override
  String get accountInUseMessage =>
      'Archive it instead: it keeps its history and leaves your lists.';

  @override
  String get accountUsedByRecurrence =>
      'A recurring transaction uses this account. End it or move it to another account first.';

  @override
  String get accountNotFoundTitle => 'Account not found';

  @override
  String get accountNotFoundMessage => 'It may have been deleted.';

  @override
  String get accountBackToAccounts => 'Back to accounts';

  @override
  String get accountCardLimit => 'Credit limit';

  @override
  String accountCardUsed(String amount) {
    return '$amount used';
  }

  @override
  String accountCardOverLimit(String amount) {
    return '$amount over the limit';
  }

  @override
  String get accountCardNoLimit => 'No limit set';

  @override
  String accountCardCycle(int closing, int due) {
    return 'Closes on day $closing, due on day $due';
  }

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoicesPrevious => 'Previous invoice';

  @override
  String get invoicesNext => 'Next invoice';

  @override
  String get invoicesOpen => 'Open invoice';

  @override
  String get invoicesAround => 'Months around it';

  @override
  String get invoicesLoadError => 'Couldn\'t load the invoices';

  @override
  String get invoicesLoading => 'Loading the invoices';

  @override
  String get invoiceStatusUpcoming => 'Upcoming';

  @override
  String get invoiceStatusOpen => 'Open';

  @override
  String get invoiceStatusClosed => 'Closed';

  @override
  String get invoiceStatusPaid => 'Paid';

  @override
  String get invoiceStatusOverdue => 'Overdue';

  @override
  String get invoiceStatusCarriedOver => 'Carried over';

  @override
  String get invoiceStatusUnknown => 'Other';

  @override
  String invoiceDates(String closing, String due) {
    return 'Closes $closing · due $due';
  }

  @override
  String get invoicePreviousBalance => 'Previous balance';

  @override
  String get invoiceCharges => 'Purchases and charges';

  @override
  String get invoiceCredits => 'Refunds and credits';

  @override
  String get invoiceTotal => 'Invoice total';

  @override
  String invoiceScheduled(String amount) {
    return '+ $amount projected';
  }

  @override
  String get invoicePaid => 'Paid';

  @override
  String get invoiceRemaining => 'Left to pay';

  @override
  String get invoiceCredit => 'Credit for the next invoice';

  @override
  String get invoicePay => 'Pay invoice';

  @override
  String get invoiceEntriesTitle => 'Invoice entries';

  @override
  String get invoiceEntriesEmptyTitle => 'Nothing on this invoice';

  @override
  String get invoiceEntriesEmptyMessage =>
      'Purchases, credits and payments of this invoice show up here.';

  @override
  String get accountStatementTitle => 'Statement';

  @override
  String get accountStatementOpening => 'Opening balance';

  @override
  String get accountStatementClosing => 'Closing balance';

  @override
  String accountStatementDayBalance(String amount) {
    return 'Balance $amount';
  }

  @override
  String accountStatementDayBalanceSemantics(String amount) {
    return 'Balance at the end of the day: $amount';
  }

  @override
  String get accountStatementEmptyMessage =>
      'This account\'s transactions in the month show up here.';

  @override
  String get accountStatementSeeAll => 'See in Transactions';

  @override
  String get accountStatementLoading => 'Loading the statement';

  @override
  String get accountStatementLoadError => 'Couldn\'t load the statement';

  @override
  String get navCategories => 'Categories';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesDescription =>
      'Sort your expenses and income, each category with an icon and a color.';

  @override
  String categoriesCount(int count, int max) {
    return '$count of $max categories';
  }

  @override
  String get categoriesNew => 'New category';

  @override
  String get categoriesExpenses => 'Expenses';

  @override
  String get categoriesIncome => 'Income';

  @override
  String get categoriesNoExpense => 'No expense categories.';

  @override
  String get categoriesNoIncome => 'No income categories.';

  @override
  String get categoriesEmptyTitle => 'No categories';

  @override
  String get categoriesEmptyMessage =>
      'Create categories to sort your expenses and income.';

  @override
  String get categoriesCreateFirst => 'Create category';

  @override
  String get categoriesLoadError => 'Couldn\'t load your categories';

  @override
  String get categoriesLoading => 'Loading the categories';

  @override
  String categoriesLimitReached(int max) {
    return 'You\'ve reached the limit of $max categories. Delete one to create another.';
  }

  @override
  String get categoryKindExpense => 'Expense';

  @override
  String get categoryKindIncome => 'Income';

  @override
  String get categoryFormNewDescription =>
      'Choose a name, an icon and a color.';

  @override
  String get categoryFormEditTitle => 'Edit category';

  @override
  String get categoryFormName => 'Name';

  @override
  String get categoryFormKind => 'Type';

  @override
  String get categoryFormKindFixed => 'A category\'s type can\'t change.';

  @override
  String get categoryFormIcon => 'Icon';

  @override
  String get categoryFormChangeIcon => 'Change icon';

  @override
  String get categoryFormColor => 'Color';

  @override
  String get categoryFormDefaultHint =>
      'Default categories are named in the app\'s language until renamed; a name you give stays the same in every language.';

  @override
  String get categoryFormCreate => 'Create category';

  @override
  String get categoryFormSave => 'Save';

  @override
  String get categoryFormCreated => 'Category created';

  @override
  String get categoryFormSaved => 'Category saved';

  @override
  String get categoryFormDelete => 'Delete category';

  @override
  String get categoryDeleteTitle => 'Delete this category?';

  @override
  String get categoryDeleteMessage =>
      'It\'s deleted for good, together with its budgets in every month.';

  @override
  String get categoryDeleteConfirm => 'Delete';

  @override
  String get categoryDeletedToast => 'Category deleted';

  @override
  String get categoryReassignTitle => 'Move its records';

  @override
  String categoryReassignMessage(String name) {
    return '“$name” has transactions or recurrences. Choose the category that takes them; then “$name” is deleted with its budgets.';
  }

  @override
  String get categoryReassignTarget => 'Move to';

  @override
  String get categoryReassignPlaceholder => 'Choose a category';

  @override
  String get categoryReassignConfirm => 'Move and delete';

  @override
  String categoryReassignNoTarget(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'income':
          'There is no other income category to take them. Create one first.',
      'other':
          'There is no other expense category to take them. Create one first.',
    });
    return '$_temp0';
  }

  @override
  String get categoryReassignGone =>
      'The category you chose no longer exists. Choose another one.';

  @override
  String get categoryIconPickerTitle => 'Choose an icon';

  @override
  String categoryIconGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'home': 'Home',
      'food': 'Food and drink',
      'transport': 'Transport',
      'health': 'Health and care',
      'leisure': 'Leisure',
      'shopping': 'Shopping',
      'work': 'Work and study',
      'finance': 'Money',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String categoryIconName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'house': 'House',
      'sofa': 'Sofa',
      'lamp': 'Lamp',
      'bed': 'Bed',
      'key_round': 'Key',
      'hammer': 'Hammer',
      'wrench': 'Wrench',
      'plug': 'Plug',
      'droplets': 'Water drops',
      'flame': 'Flame',
      'wifi': 'Wi-Fi',
      'zap': 'Lightning bolt',
      'shopping_cart': 'Shopping cart',
      'utensils': 'Cutlery',
      'coffee': 'Coffee',
      'pizza': 'Pizza',
      'apple': 'Apple',
      'beer': 'Beer',
      'wine': 'Wine',
      'croissant': 'Croissant',
      'car': 'Car',
      'bus': 'Bus',
      'train_front': 'Train',
      'bike': 'Bicycle',
      'fuel': 'Fuel pump',
      'plane': 'Plane',
      'ship': 'Ship',
      'square_parking': 'Parking',
      'heart_pulse': 'Heartbeat',
      'pill': 'Pill',
      'stethoscope': 'Stethoscope',
      'dumbbell': 'Dumbbell',
      'sparkles': 'Sparkles',
      'scissors': 'Scissors',
      'baby': 'Baby',
      'party_popper': 'Party',
      'film': 'Film',
      'music': 'Music',
      'gamepad_2': 'Game controller',
      'ticket': 'Ticket',
      'book_open': 'Book',
      'tv': 'TV',
      'palette': 'Paint palette',
      'camera': 'Camera',
      'shopping_bag': 'Shopping bag',
      'shirt': 'Shirt',
      'gift': 'Gift',
      'smartphone': 'Phone',
      'watch': 'Watch',
      'gem': 'Gem',
      'briefcase': 'Briefcase',
      'laptop': 'Laptop',
      'graduation_cap': 'Graduation cap',
      'pencil': 'Pencil',
      'building_2': 'Office building',
      'landmark': 'Bank building',
      'wallet': 'Wallet',
      'piggy_bank': 'Piggy bank',
      'credit_card': 'Credit card',
      'banknote': 'Banknote',
      'coins': 'Coins',
      'trending_up': 'Rising chart',
      'receipt': 'Receipt',
      'percent': 'Percent',
      'rotate_ccw': 'Arrow turning back',
      'hand_heart': 'Hand with a heart',
      'circle_plus': 'Plus sign',
      'paw_print': 'Paw print',
      'repeat': 'Repeat',
      'circle_ellipsis': 'Ellipsis',
      'tag': 'Tag',
      'globe': 'Globe',
      'heart': 'Heart',
      'star': 'Star',
      'users': 'People',
      'leaf': 'Leaf',
      'other': 'Icon',
    });
    return '$_temp0';
  }

  @override
  String categoryColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Red',
      'orange': 'Orange',
      'amber': 'Amber',
      'brown': 'Brown',
      'yellow': 'Yellow',
      'lime': 'Lime',
      'green': 'Green',
      'emerald': 'Emerald',
      'forest': 'Forest green',
      'teal': 'Teal',
      'cyan': 'Cyan',
      'sky': 'Sky blue',
      'blue': 'Blue',
      'indigo': 'Indigo',
      'violet': 'Violet',
      'purple': 'Purple',
      'fuchsia': 'Fuchsia',
      'pink': 'Pink',
      'rose': 'Raspberry',
      'slate': 'Slate',
      'stone': 'Stone',
      'gray': 'Gray',
      'other': 'Custom color',
    });
    return '$_temp0';
  }

  @override
  String get errorFieldOutOfRange => 'Out of the allowed range.';

  @override
  String get errorFieldArchived => 'Archived: pick another one.';

  @override
  String get errorFieldKindMismatch => 'Of another type: pick another one.';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsPlaceholder => 'Add a tag';

  @override
  String tagsHelp(int max) {
    return 'Enter or a comma adds it. Up to $max tags.';
  }

  @override
  String tagsFull(int max) {
    return 'Limit of $max tags reached';
  }

  @override
  String tagsRemove(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String tagsAdd(String tag) {
    return 'Add tag $tag';
  }

  @override
  String get tagsSuggested => 'Your tags';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get dayTomorrow => 'Tomorrow';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get shellNewTransaction => 'New transaction';

  @override
  String transactionKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Expense',
      'income': 'Income',
      'transfer': 'Transfer',
      'other': 'Transaction',
    });
    return '$_temp0';
  }

  @override
  String transactionKindPlural(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Expenses',
      'income': 'Income',
      'transfer': 'Transfers',
      'other': 'All',
    });
    return '$_temp0';
  }

  @override
  String get transactionsSearch => 'Search descriptions';

  @override
  String get transactionsClearSearch => 'Clear search';

  @override
  String get transactionsFilters => 'Filters';

  @override
  String transactionsFiltersActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filters, $count on',
      one: 'Filters, 1 on',
      zero: 'Filters',
    );
    return '$_temp0';
  }

  @override
  String get transactionsFilterKind => 'Type';

  @override
  String get transactionsFilterAccount => 'Account';

  @override
  String get transactionsFilterAnyAccount => 'Any account';

  @override
  String get transactionsFilterCategory => 'Category';

  @override
  String get transactionsFilterAnyCategory => 'Any category';

  @override
  String get transactionsFilterNoCategory => 'Transfers have no category.';

  @override
  String get transactionsFilterTag => 'Tag';

  @override
  String get transactionsFilterAnyTag => 'Any tag';

  @override
  String transactionsFilterArchived(String name) {
    return '$name (archived)';
  }

  @override
  String get transactionsFiltersApply => 'Show results';

  @override
  String get transactionsFiltersClear => 'Clear filters';

  @override
  String transactionsFilterRemove(String filter) {
    return 'Remove filter: $filter';
  }

  @override
  String transactionsSearchChip(String text) {
    return '“$text”';
  }

  @override
  String get transactionsLoading => 'Loading transactions';

  @override
  String get transactionsLoadError => 'Couldn’t load the transactions';

  @override
  String get transactionsLoadMore => 'Load more';

  @override
  String get transactionsLoadMoreError => 'Couldn’t load more transactions.';

  @override
  String transactionsEmptyTitle(String month) {
    return 'Nothing in $month';
  }

  @override
  String get transactionsEmptyMessage =>
      'Record an expense, an income or a transfer and it shows up here.';

  @override
  String get transactionsNoMatchTitle => 'Nothing matches';

  @override
  String get transactionsNoMatchMessage =>
      'Change or clear the filters, or look at another month.';

  @override
  String get transactionsNoAccountsTitle => 'Create an account first';

  @override
  String get transactionsNoAccountsMessage =>
      'Every transaction belongs to an account or a wallet.';

  @override
  String get transactionsScheduled => 'Scheduled';

  @override
  String transactionsTransferRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String transactionsInstallmentShort(int number, int count) {
    return '$number/$count';
  }

  @override
  String get transactionsRepeats => 'Repeats';

  @override
  String transactionsReceived(String amount) {
    return '$amount received';
  }

  @override
  String transactionsSent(String amount) {
    return '$amount sent';
  }

  @override
  String transactionsInvoiceChip(String month) {
    return '$month invoice';
  }

  @override
  String transactionsInvoiceEmptyTitle(String month) {
    return 'Nothing on the $month invoice';
  }

  @override
  String get transactionsUncategorized => 'No category';

  @override
  String get transactionsUnknownAccount => 'Account removed';

  @override
  String get transactionFormEditTitle => 'Edit transaction';

  @override
  String get transactionFormKind => 'Type';

  @override
  String get transactionFormAmount => 'Amount';

  @override
  String get transactionFormTotal => 'Total amount';

  @override
  String get transactionFormDescription => 'Description';

  @override
  String get transactionFormDescriptionHint => 'Optional. What it was, where.';

  @override
  String get transactionFormCategory => 'Category';

  @override
  String get transactionFormCategoryPlaceholder => 'Choose a category';

  @override
  String get transactionFormNoCategories =>
      'You have no category of this type yet.';

  @override
  String get transactionFormManageCategories => 'Manage categories';

  @override
  String get transactionFormAccount => 'Account';

  @override
  String get transactionFormFromAccount => 'From';

  @override
  String get transactionFormToAccount => 'To';

  @override
  String get transactionFormAccountPlaceholder => 'Choose an account';

  @override
  String get transactionFormSameAccount => 'Choose another account.';

  @override
  String get transactionFormToAmount => 'Amount received';

  @override
  String get transactionFormToAmountHint =>
      'The accounts use different currencies: enter what arrived.';

  @override
  String get transactionFormDate => 'Date';

  @override
  String get transactionFormInstallments => 'Installments';

  @override
  String get transactionFormInstallmentsOne => 'Paid at once';

  @override
  String transactionFormInstallmentsCount(int count) {
    return '$count installments';
  }

  @override
  String transactionFormPlanEven(int count, String each) {
    return '$count installments of $each';
  }

  @override
  String transactionFormPlanUneven(String first, int rest, String each) {
    return 'The 1st of $first, then $rest of $each';
  }

  @override
  String transactionFormPlanLast(String date) {
    return 'The last one on $date.';
  }

  @override
  String get transactionFormPlanTooSmall =>
      'The amount must have at least one cent per installment.';

  @override
  String get transactionFormInvoice => 'Invoice';

  @override
  String get transactionFormFirstInvoice => 'First invoice';

  @override
  String get transactionFormInvoiceHint =>
      'Picked by the date. Change it if the bank put it in another one.';

  @override
  String get transactionFormToInvoice => 'Invoice paid';

  @override
  String get transactionFormToInvoiceHint =>
      'The last one closed by the date, unless you choose another.';

  @override
  String transactionFormInstallmentOf(int number, int count) {
    return 'Installment $number of $count';
  }

  @override
  String get transactionFormInstallmentHint =>
      'When you save, you choose which installments change.';

  @override
  String get transactionFormRecurring => 'A repeating transaction';

  @override
  String get transactionFormRecurringHint =>
      'When you save, you choose which occurrences change.';

  @override
  String get transactionFormImported =>
      'Imported from your bank: the amount and the date stay as the bank sent them.';

  @override
  String get transactionFormKindFixed => 'A transaction’s type can’t change.';

  @override
  String get transactionFormCreate => 'Add transaction';

  @override
  String get transactionFormSave => 'Save';

  @override
  String get transactionFormDelete => 'Delete transaction';

  @override
  String get transactionFormNoAccounts =>
      'Create an account to record transactions in it.';

  @override
  String get transactionCreated => 'Transaction added';

  @override
  String transactionCreatedInstallments(int count) {
    return 'Purchase added in $count installments';
  }

  @override
  String get transactionSaved => 'Transaction saved';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get transactionDeleteTitle => 'Delete this transaction?';

  @override
  String get transactionDeleteMessage =>
      'Balances and invoices are worked out again without it.';

  @override
  String get transactionDeleteConfirm => 'Delete';

  @override
  String get transactionScopeEditTitle => 'Which ones change?';

  @override
  String get transactionScopeDeleteTitle => 'Which ones to delete?';

  @override
  String transactionScopeInstallment(int number, int count) {
    return 'This is installment $number of $count.';
  }

  @override
  String get transactionScopeRecurring => 'This transaction repeats.';

  @override
  String get transactionScopeAccountMoves =>
      'A purchase in installments stays on one account: changing it changes every installment.';

  @override
  String transactionScope(String scope) {
    String _temp0 = intl.Intl.selectLogic(scope, {
      'this': 'Only this one',
      'future': 'This one and the next',
      'all': 'All of them',
      'other': 'Only this one',
    });
    return '$_temp0';
  }

  @override
  String get navRecurrences => 'Recurring';

  @override
  String get recurrencesTitle => 'Recurring';

  @override
  String get recurrencesDescription =>
      'Rent, salary, subscriptions: what repeats is recorded by itself on its day.';

  @override
  String get recurrencesNew => 'New recurring';

  @override
  String get recurrencesEmptyTitle => 'Nothing repeats yet';

  @override
  String get recurrencesEmptyMessage =>
      'Add a transaction that repeats, such as the rent or the salary, and each one is recorded on its day.';

  @override
  String recurrencesLimitReached(int max) {
    return 'You\'ve reached the limit of $max recurring transactions, ended ones included. Delete one to create another.';
  }

  @override
  String get recurrencesLoadError =>
      'Couldn\'t load the recurring transactions';

  @override
  String recurrencesSection(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'expense': 'Expenses',
      'income': 'Income',
      'transfer': 'Transfers',
      'other': 'Others',
    });
    return '$_temp0';
  }

  @override
  String get recurrencesEndedSection => 'Ended';

  @override
  String get recurrencesTotalsExpense => 'Recurring expenses';

  @override
  String get recurrencesTotalsIncome => 'Recurring income';

  @override
  String recurrencesPerMonth(String amount) {
    return '$amount a month';
  }

  @override
  String recurrencesPerMonthSemantics(String amount) {
    return 'About $amount a month';
  }

  @override
  String get recurrencesTotalsHint => 'Monthly average of the active ones.';

  @override
  String recurrencesUpcomingTitle(int days) {
    return 'Next $days days';
  }

  @override
  String recurrencesUpcomingEmpty(int days) {
    return 'Nothing scheduled in the next $days days.';
  }

  @override
  String recurrencesUpcomingShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get recurrencesProjected => 'Projected';

  @override
  String recurrencesNext(String date) {
    return 'Next: $date';
  }

  @override
  String get recurrencesEnded => 'Ended';

  @override
  String recurrencesEndedOn(String date) {
    return 'Ended on $date';
  }

  @override
  String recurrenceTransferTitle(String account) {
    return 'Transfer to $account';
  }

  @override
  String recurrenceEveryDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String recurrenceEveryYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Every year',
    );
    return '$_temp0';
  }

  @override
  String recurrenceOnDay(int day) {
    return 'day $day';
  }

  @override
  String recurrenceFrequency(String frequency) {
    String _temp0 = intl.Intl.selectLogic(frequency, {
      'daily': 'Daily',
      'weekly': 'Weekly',
      'monthly': 'Monthly',
      'yearly': 'Yearly',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String recurrenceUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'years',
      one: 'year',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceEdit => 'Edit';

  @override
  String get recurrenceStop => 'End';

  @override
  String get recurrenceStopTitle => 'End this recurring transaction?';

  @override
  String get recurrenceStopMessage =>
      'Nothing new is recorded from tomorrow on; what\'s already recorded stays. You can start it again by editing its end.';

  @override
  String get recurrenceStoppedToast => 'Recurring transaction ended';

  @override
  String get recurrenceDelete => 'Delete';

  @override
  String get recurrenceDeleteTitle => 'Delete this recurring transaction?';

  @override
  String get recurrenceDeleteMessage =>
      'It leaves your list and records nothing else. The transactions it already recorded stay.';

  @override
  String get recurrenceDeletedToast => 'Recurring transaction deleted';

  @override
  String get recurrenceActionFailed =>
      'Couldn\'t change the recurring transaction';

  @override
  String get recurrenceCreatedToast => 'Recurring transaction added';

  @override
  String get recurrenceSavedToast => 'Recurring transaction saved';

  @override
  String get recurrenceDetailRule => 'Repeats';

  @override
  String get recurrenceDetailStart => 'Start';

  @override
  String get recurrenceDetailEnd => 'End';

  @override
  String get recurrenceDetailNoEnd => 'Never';

  @override
  String get recurrenceDetailNext => 'Next';

  @override
  String get recurrenceDetailUpcoming => 'Next occurrences';

  @override
  String get recurrenceDetailUpcomingEmpty => 'No occurrence in the next year.';

  @override
  String get recurrenceDetailCreated => 'Already recorded';

  @override
  String get recurrenceDetailCreatedEmpty => 'Nothing recorded yet.';

  @override
  String get recurrenceNotFoundTitle => 'Recurring transaction not found';

  @override
  String get recurrenceNotFoundMessage => 'It may have been deleted.';

  @override
  String get transactionFormRepeat => 'Repeat';

  @override
  String get transactionFormRepeatHint =>
      'Recorded by itself on each day of the rule.';

  @override
  String get transactionFormStartsOn => 'Starts on';

  @override
  String get transactionFormNextOccurrence => 'Next occurrence';

  @override
  String get transactionFormFrequency => 'Frequency';

  @override
  String get transactionFormEvery => 'Every';

  @override
  String get transactionFormEnds => 'Ends';

  @override
  String transactionFormEnd(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'never': 'Never',
      'onDay': 'On a day',
      'afterCount': 'After a number of times',
      'other': 'Never',
    });
    return '$_temp0';
  }

  @override
  String get transactionFormEndDate => 'Last day';

  @override
  String get transactionFormCount => 'Number of times';

  @override
  String get transactionFormEndBeforeStart =>
      'The last day can\'t come before the start.';

  @override
  String transactionFormRulePreview(String dates) {
    return 'Next: $dates';
  }

  @override
  String transactionFormRuleLast(String date) {
    return 'The last one on $date';
  }

  @override
  String get transactionFormRuleNone =>
      'No occurrence is left with these choices.';

  @override
  String get transactionFormShortMonths =>
      'In shorter months, on the last day.';

  @override
  String transactionFormAfterLast(String date) {
    return 'Pick a day after $date, the last one recorded.';
  }

  @override
  String get transactionFormRecurrenceHint =>
      'Changes reach the next occurrences; the ones already recorded stay as they are.';

  @override
  String get transactionFormRecurrenceEnded =>
      'This recurring transaction ended. Pick a later last day, or Never, to start it again.';

  @override
  String get transactionFormEditRecurrence => 'Edit recurring';

  @override
  String get transactionFormCreateRecurrence => 'Add recurring';

  @override
  String get transactionFormSeeRecurrence => 'See recurring';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsDescription =>
      'A monthly limit for each expense category, with a warning before it runs out.';

  @override
  String get budgetsNew => 'New budget';

  @override
  String get budgetsScopeCurrent =>
      'Changes apply to this month and the next ones.';

  @override
  String budgetsScopePast(String month) {
    return 'Changes apply to $month only.';
  }

  @override
  String budgetsScopeProjected(String month) {
    return 'A projection: $month\'s budgets are copied here when this month starts.';
  }

  @override
  String budgetsEmptyTitle(String month) {
    return 'No budgets in $month';
  }

  @override
  String get budgetsEmptyMessage =>
      'Set a limit for a category and see how much of it the month\'s expenses take.';

  @override
  String get budgetsEmptyProjectedTitle => 'Nothing to copy yet';

  @override
  String budgetsEmptyProjectedMessage(String month) {
    return 'Budgets created in $month carry over to the next months.';
  }

  @override
  String get budgetsAllBudgeted =>
      'Every expense category has a budget this month.';

  @override
  String get budgetsLoadError => 'Couldn\'t load your budgets';

  @override
  String get budgetsLoading => 'Loading the budgets';

  @override
  String get budgetsTotal => 'Total';

  @override
  String budgetsSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetsRemaining(String amount) {
    return '$amount left';
  }

  @override
  String budgetsOver(String amount) {
    return '$amount over the limit';
  }

  @override
  String budgetsScheduled(String amount) {
    return '+ $amount projected';
  }

  @override
  String get budgetStatusWarning => 'Near the limit';

  @override
  String get budgetStatusExceeded => 'Over the limit';

  @override
  String get budgetsCategoryGone => 'Deleted category';

  @override
  String get budgetSeeTransactions => 'See entries';

  @override
  String get budgetFormEditTitle => 'Edit budget';

  @override
  String budgetFormMonth(String month) {
    return 'For $month.';
  }

  @override
  String get budgetFormCategory => 'Category';

  @override
  String get budgetFormCategoryPlaceholder => 'Pick an expense category';

  @override
  String get budgetFormCurrency => 'Currency';

  @override
  String get budgetFormCurrencyHint => 'Only expenses in this currency count.';

  @override
  String get budgetFormLimit => 'Monthly limit';

  @override
  String get budgetFormWarnAt => 'Warn at';

  @override
  String get budgetFormWarnAtHint =>
      'From this share of the limit the budget reads “Near the limit”, and one email goes out if budget alerts are on.';

  @override
  String budgetFormWarnAtOption(String percent) {
    return '$percent of the limit';
  }

  @override
  String get budgetFormCreate => 'Create budget';

  @override
  String get budgetFormSave => 'Save';

  @override
  String get budgetFormDelete => 'Delete budget';

  @override
  String get budgetDeleteTitle => 'Delete this budget?';

  @override
  String get budgetDeleteMessageCurrent =>
      'It leaves this month and the next ones. Its expenses stay.';

  @override
  String budgetDeleteMessagePast(String month) {
    return 'It leaves $month only. Its expenses stay.';
  }

  @override
  String get budgetDeleteConfirm => 'Delete';

  @override
  String get budgetCreatedToast => 'Budget created';

  @override
  String get budgetSavedToast => 'Budget saved';

  @override
  String get budgetDeletedToast => 'Budget deleted';

  @override
  String get budgetExists =>
      'This category already has a budget this month. Change its limit instead.';

  @override
  String get budgetGone => 'This budget no longer exists.';

  @override
  String get dashboardBudgetsTitle => 'Budgets on alert';

  @override
  String get dashboardBudgetsSeeAll => 'See all';

  @override
  String get navInvestments => 'Investments';

  @override
  String get investmentsTitle => 'Investments';

  @override
  String get investmentsDescription =>
      'Your portfolio by type, with what you put in and what it returned.';

  @override
  String get investmentsNew => 'New investment';

  @override
  String get investmentsLoadError => 'Couldn’t load your investments.';

  @override
  String get investmentsEmptyTitle => 'No investments yet';

  @override
  String get investmentsEmptyMessage =>
      'Add a stock, a fund, a CDB or any other investment, then record its buys, sales, payouts and quotes.';

  @override
  String get investmentsLimitReached =>
      'You reached the limit of 200 investments. Delete one to add another.';

  @override
  String get investmentsValue => 'Current value';

  @override
  String get investmentsContributed => 'Put in';

  @override
  String get investmentsReturn => 'Total return';

  @override
  String get investmentsIncome => 'Payouts';

  @override
  String get investmentsAllocationOthers => 'Others';

  @override
  String get investmentTypeFixedIncome => 'Fixed income';

  @override
  String get investmentTypeStock => 'Stocks';

  @override
  String get investmentTypeRealEstateFund => 'Real estate funds';

  @override
  String get investmentTypeEtf => 'ETFs';

  @override
  String get investmentTypeCrypto => 'Crypto';

  @override
  String get investmentTypeFund => 'Funds';

  @override
  String get investmentTypePension => 'Pension';

  @override
  String get investmentTypeOther => 'Other';

  @override
  String get investmentModeUnits => 'By units';

  @override
  String get investmentModeValue => 'By value';

  @override
  String get investmentClosed => 'Position closed';

  @override
  String investmentUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String investmentUnits(String quantity) {
    return '$quantity units';
  }

  @override
  String investmentValuedOn(String day) {
    return 'Value as of $day';
  }

  @override
  String get investmentNoValuation => 'No valuation yet';

  @override
  String get investmentNoQuote => 'No quote yet';

  @override
  String get investmentNotFoundTitle => 'Investment not found';

  @override
  String get investmentNotFoundMessage => 'It may have been deleted.';

  @override
  String get investmentUpdateQuote => 'Update quote';

  @override
  String get investmentUpdateValue => 'Update value';

  @override
  String get investmentEdit => 'Edit';

  @override
  String get investmentInvested => 'Cost of holdings';

  @override
  String get investmentQuantity => 'Units';

  @override
  String get investmentAveragePrice => 'Average price';

  @override
  String get investmentLastQuote => 'Last quote';

  @override
  String investmentQuoteOn(String price, String day) {
    return '$price on $day';
  }

  @override
  String get investmentLastValuation => 'Last valuation';

  @override
  String get investmentUnrealizedGain => 'Unrealized gain';

  @override
  String get investmentRealizedGain => 'Realized gain';

  @override
  String get investmentFees => 'Fees';

  @override
  String get investmentFormEditTitle => 'Edit investment';

  @override
  String get investmentFormDescription =>
      'Record its movements on its page once it is created.';

  @override
  String get investmentFormName => 'Name';

  @override
  String get investmentFormNamePlaceholder => 'e.g. Petrobras, CDB Banco X';

  @override
  String get investmentFormType => 'Type';

  @override
  String get investmentFormTypePlaceholder => 'Pick a type';

  @override
  String get investmentFormMode => 'Track it';

  @override
  String get investmentFormModeUnitsHint =>
      'Quantities at a unit price, as on a brokerage note.';

  @override
  String get investmentFormModeValueHint =>
      'By the amount alone, as on a bank statement.';

  @override
  String get investmentFormCurrency => 'Currency';

  @override
  String get investmentFormFixedHint =>
      'How it is tracked and its currency can’t change later.';

  @override
  String investmentFormFixed(String mode, String currency) {
    return '$mode · $currency. The mode and currency can’t change once created.';
  }

  @override
  String get investmentFormTicker => 'Ticker (optional)';

  @override
  String get investmentFormTickerPlaceholder => 'e.g. PETR4';

  @override
  String get investmentFormTickerHint => 'Letters, digits, dots and hyphens.';

  @override
  String get investmentTickerInvalid =>
      'Use letters, digits, dots and hyphens, starting with a letter or digit.';

  @override
  String get investmentFormAccount => 'Account (optional)';

  @override
  String get investmentFormAccountHint =>
      'Only for grouping: movements never change its balance.';

  @override
  String get investmentFormNoAccount => 'No account';

  @override
  String get investmentAccountCurrencyMismatch =>
      'Pick an account in the investment’s currency.';

  @override
  String get investmentFormCreate => 'Create investment';

  @override
  String get investmentFormSave => 'Save';

  @override
  String get investmentFormDelete => 'Delete investment';

  @override
  String get investmentDeleteTitle => 'Delete this investment?';

  @override
  String get investmentDeleteMessage =>
      'All its movements go too, and its payouts leave your income.';

  @override
  String get investmentDeleteConfirm => 'Delete';

  @override
  String get investmentCreatedToast => 'Investment created.';

  @override
  String get investmentSavedToast => 'Investment saved.';

  @override
  String get investmentDeletedToast => 'Investment deleted.';

  @override
  String get investmentGone => 'This investment no longer exists.';

  @override
  String get movementsTitle => 'Movements';

  @override
  String get movementsNew => 'New movement';

  @override
  String get movementsFilter => 'Type';

  @override
  String get movementsFilterAll => 'All types';

  @override
  String get movementsEmpty =>
      'No movements yet. Record a buy or a valuation to start.';

  @override
  String get movementsEmptyFiltered => 'No movements of this type.';

  @override
  String get movementsLoadError => 'Couldn’t load the movements.';

  @override
  String get movementsLoadMoreError => 'Couldn’t load more movements.';

  @override
  String get movementTypeBuy => 'Buy';

  @override
  String get movementTypeSell => 'Sale';

  @override
  String get movementTypeIncome => 'Payout';

  @override
  String get movementTypeFee => 'Fee';

  @override
  String get movementTypeQuote => 'Quote';

  @override
  String get movementTypeValuation => 'Valuation';

  @override
  String get movementTypeUnknown => 'Movement';

  @override
  String movementUnitsAt(String quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String movementFees(String amount) {
    return 'fees $amount';
  }

  @override
  String get movementHintBuy => 'Money put in. It doesn’t leave any account.';

  @override
  String get movementHintSell =>
      'Money taken out, with the gain or loss it made.';

  @override
  String get movementHintIncome =>
      'Dividends or interest: they count as income of the month.';

  @override
  String get movementHintFee =>
      'A custody or management fee, which lowers the return.';

  @override
  String get movementHintQuote =>
      'The price of one unit that day: it updates the current value.';

  @override
  String get movementHintValuation =>
      'What the statement shows that day: it updates the current value.';

  @override
  String movementFormEditTitle(String type) {
    return 'Edit $type';
  }

  @override
  String get movementFormType => 'Type';

  @override
  String get movementFormDate => 'Date';

  @override
  String get movementFormDateFuture => 'Pick today or an earlier day.';

  @override
  String get movementFormQuantity => 'Quantity';

  @override
  String movementFormHeld(String quantity) {
    return 'You hold $quantity.';
  }

  @override
  String movementFormUnitPrice(String currency) {
    return 'Unit price ($currency)';
  }

  @override
  String movementFormQuote(String currency) {
    return 'Unit quote ($currency)';
  }

  @override
  String movementFormTotal(String total) {
    return 'Total: $total';
  }

  @override
  String movementFormTotalWithFees(String total, String net) {
    return 'Total: $total · with fees: $net';
  }

  @override
  String get movementFormTotalPending =>
      'Type the quantity and the unit price to see the total.';

  @override
  String get movementFormAmountBuy => 'Amount put in';

  @override
  String get movementFormAmountSell => 'Amount taken out';

  @override
  String get movementFormAmountIncome => 'Amount received';

  @override
  String get movementFormAmountFee => 'Fee amount';

  @override
  String get movementFormAmountValuation => 'Current value';

  @override
  String get movementFormValueHint =>
      'The whole position’s value that day, which may be zero.';

  @override
  String get movementFormFees => 'Fees (optional)';

  @override
  String get movementFormFeesHint => 'Brokerage and other costs of this trade.';

  @override
  String get movementFormCategory => 'Income category';

  @override
  String get movementFormCategoryHint =>
      'Payouts show in this category on the dashboard.';

  @override
  String get movementFormCategoryPlaceholder => 'Pick a category';

  @override
  String get movementFormCreate => 'Record';

  @override
  String get movementFormSave => 'Save';

  @override
  String get movementFormDelete => 'Delete movement';

  @override
  String movementExceedsPosition(String quantity) {
    return 'More than you held that day. You hold $quantity now.';
  }

  @override
  String get movementExceedsPositionUnknown => 'More than you held that day.';

  @override
  String get movementDeleteUncovers =>
      'A later sale would sell more than you hold. Change or delete that sale first.';

  @override
  String get movementLimitReached =>
      'This investment reached the limit of 5,000 movements.';

  @override
  String get movementDeleteTitle => 'Delete this movement?';

  @override
  String get movementDeleteMessage =>
      'The position is recalculated without it.';

  @override
  String get movementDeleteConfirm => 'Delete';

  @override
  String get movementCreatedToast => 'Movement recorded.';

  @override
  String get movementSavedToast => 'Movement saved.';

  @override
  String get movementDeletedToast => 'Movement deleted.';

  @override
  String get movementGone => 'This movement no longer exists.';

  @override
  String get assistantsTitle => 'Assistants';

  @override
  String get assistantsDescription =>
      'AI assistants that read your finances. Changing your password disconnects them all.';

  @override
  String get assistantsScopeRead =>
      'See your finances: accounts, transactions, budgets and investments. It changes nothing.';

  @override
  String assistantsScopeUnknown(String scope) {
    return 'Another permission: $scope';
  }

  @override
  String get assistantsPaused => 'Paused';

  @override
  String get assistantsNeverUsed => 'Has not read anything yet';

  @override
  String assistantsLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String get assistantsPause => 'Pause';

  @override
  String assistantsPauseLabel(String name) {
    return 'Pause $name';
  }

  @override
  String get assistantsResume => 'Resume';

  @override
  String assistantsResumeLabel(String name) {
    return 'Resume $name';
  }

  @override
  String get assistantsDisconnect => 'Disconnect';

  @override
  String assistantsDisconnectLabel(String name) {
    return 'Disconnect $name';
  }

  @override
  String assistantsDisconnectTitle(String name) {
    return 'Disconnect $name?';
  }

  @override
  String get assistantsDisconnectDescription =>
      'Its access ends now. To use it again, connect it again from the assistant.';

  @override
  String assistantsPausedToast(String name) {
    return '$name is paused.';
  }

  @override
  String assistantsResumedToast(String name) {
    return '$name can read again.';
  }

  @override
  String assistantsDisconnectedToast(String name) {
    return '$name was disconnected.';
  }

  @override
  String assistantsGone(String name) {
    return '$name had already been disconnected.';
  }

  @override
  String assistantsChangeFailed(String name) {
    return 'Nothing changed for $name';
  }

  @override
  String get assistantsLoadFailed => 'The assistants could not be loaded';

  @override
  String get assistantsConnectTitle => 'Connect an assistant';

  @override
  String get assistantsConnectHelp =>
      'In Claude or ChatGPT, add a custom connector with this address. You come back here to allow it.';

  @override
  String get assistantsCopyAddress => 'Copy address';

  @override
  String get assistantsAddressCopied => 'Address copied.';

  @override
  String get connectAssistantLoadingTitle => 'Connect an assistant';

  @override
  String connectAssistantTitle(String name) {
    return 'Connect $name to Monthra?';
  }

  @override
  String get connectAssistantSubtitle =>
      'Continue only if you started this connection.';

  @override
  String connectAssistantHost(String host) {
    return 'Verified domain: $host';
  }

  @override
  String connectAssistantAccount(String email) {
    return 'Account: $email';
  }

  @override
  String connectAssistantSharing(String name) {
    return 'What $name looks up is sent to the company behind it.';
  }

  @override
  String get connectAssistantControl =>
      'You can pause or disconnect it at any time, in Settings.';

  @override
  String get connectAssistantApprove => 'Connect';

  @override
  String get connectAssistantDeny => 'Don\'t connect';

  @override
  String connectAssistantDoneTitle(String name) {
    return '$name is connected';
  }

  @override
  String get connectAssistantDeniedTitle => 'Nothing was connected';

  @override
  String connectAssistantLeaving(String name) {
    return 'Taking you back to $name. If nothing happens, use the button.';
  }

  @override
  String connectAssistantReturn(String name) {
    return 'Back to $name';
  }

  @override
  String get connectAssistantGoneTitle => 'This request is no longer valid';

  @override
  String get connectAssistantGone =>
      'It expired, was already answered or was opened with another account. Start again from the assistant.';

  @override
  String get connectAssistantRefusedTitle => 'Could not connect';

  @override
  String get connectAssistantUnavailable =>
      'The assistant did not answer the check. Try again in a few minutes.';

  @override
  String get connectAssistantUnknownClient =>
      'Monthra does not recognize this assistant. Claude and ChatGPT work today.';

  @override
  String get connectAssistantInvalid =>
      'The assistant\'s request arrived incomplete. Start again from it.';

  @override
  String get connectAssistantFullTitle => 'Assistant limit reached';

  @override
  String get connectAssistantFull =>
      'Disconnect one in Settings and start again from the assistant.';

  @override
  String get connectAssistantHome => 'Go to the dashboard';
}
