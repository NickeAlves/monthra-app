// Runs before the page paints: applies the theme and language the person
// chose last time (lib/core/platform/boot_hint_web.dart saves them), so a
// choice that differs from the system's never flashes the other theme.
// Without a hint the splash follows prefers-color-scheme. Then it readies the
// CSRF cookie of a signed-in browser.
(function () {
  try {
    var hint = JSON.parse(window.localStorage.getItem('monthra.boot') || '{}');
    var root = document.documentElement;
    if (hint.theme === 'light' || hint.theme === 'dark') {
      root.setAttribute('data-theme', hint.theme);
    }
    if (typeof hint.lang === 'string' && /^[a-z]{2}-[A-Z]{2}$/.test(hint.lang)) {
      root.setAttribute('lang', hint.lang);
    }
  } catch (_) {
    // Storage blocked or a malformed hint: keep the defaults.
  }
  // Someone signed in here whose CSRF cookie went with the last browser
  // session: ask for it while the engine loads, so the app finds it there
  // (lib/core/network/csrf_cookie.dart) or waits for this request instead of
  // sending another. The answer sets the cookie; the app asks by itself if
  // this fails.
  try {
    if (window.localStorage.getItem('monthra.session') === '1' &&
        !/(^|;\s*)(__Host-)?monthra_csrf=/.test(document.cookie)) {
      window.monthraCsrf = window.fetch('/api/v1/auth/csrf').then(function () {}, function () {});
    }
  } catch (_) {
    // Storage or cookies blocked: the app asks when it needs the token.
  }
})();
