import 'package:monthra/core/config/env.dart';

/// A production build (`APP_ENV`): the catalog route compiles away there.
const bool productionBuild = String.fromEnvironment('APP_ENV') == 'production';

/// The app's paths. Email links point at [verifyEmail] and [resetPassword]
/// (`{APP_PUBLIC_URL}/verify-email#token=…`), budget alerts at [budgets]
/// (`?month=YYYY-MM`).
abstract final class AppRoutes {
  /// The site's root: the public page on the web (static, outside the app),
  /// where devices start. Inside the app it leads to [home].
  static const root = '/';

  /// The dashboard, `?month=YYYY-MM` for another month.
  static const home = '/dashboard';
  static const login = '/login';
  static const mfa = '/login/mfa';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const verifyEmail = '/verify-email';

  /// Where an AI assistant asking to connect sends the browser, with
  /// `#request={id}` or `#error={code}`. See `connectAssistantRedirect`.
  static const connectAssistant = '/connect-assistant';
  static const designSystem = '/design-system';
  static const transactions = '/transactions';
  static const recurrences = '/recurrences';

  /// The page of recurrence [id].
  static String recurrence(String id) =>
      '$recurrences/${Uri.encodeComponent(id)}';
  static const budgets = '/budgets';
  static const investments = '/investments';

  /// The page of investment [id].
  static String investment(String id) =>
      '$investments/${Uri.encodeComponent(id)}';
  static const accounts = '/accounts';

  /// The page of account [id].
  static String account(String id) => '$accounts/${Uri.encodeComponent(id)}';
  static const categories = '/categories';
  static const settings = '/settings';
  static const settingsPassword = '/settings/password';
  static const settingsMfaEnable = '/settings/mfa/enable';
  static const settingsMfaDisable = '/settings/mfa/disable';
  static const settingsRecoveryCodes = '/settings/mfa/recovery-codes';
  static const settingsExport = '/settings/export';
  static const settingsDeleteAccount = '/settings/delete-account';

  /// Pages for someone signed out: a signed-in visit goes on to `from`.
  static const Set<String> signedOutOnly = {
    login,
    mfa,
    register,
    forgotPassword,
  };

  /// Pages open in either state: the email links and the catalog.
  static const Set<String> open = {resetPassword, verifyEmail, designSystem};

  /// [path] carrying [from], the page to return to after signing in.
  static String withFrom(String path, String? from) =>
      from == null || from == home
      ? path
      : Uri(path: path, queryParameters: {'from': from}).toString();
}

/// The design system catalog exists outside production only.
bool catalogEnabled(Env env) => !productionBuild && !env.isProduction;
