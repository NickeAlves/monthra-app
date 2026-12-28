// Runs before the public page paints (web/landing/, served at /).
// Someone signed in on this browser goes straight to the app: the app keeps
// `monthra.session` (lib/features/auth/data/session_hint_web.dart), a hint
// and no secret. `/?ver=1` shows the page anyway. Then the theme chosen in
// the app applies (`monthra.boot`, as in boot.js).
(function () {
  var root = document.documentElement;
  var calm = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  root.classList.add('js');
  try {
    var query = new URLSearchParams(window.location.search);
    var signedIn = window.localStorage.getItem('monthra.session') === '1';
    // The privacy pages stay readable for everyone.
    if (window.location.pathname.indexOf('priva') < 0 && signedIn && !query.has('ver')) {
      var month = query.get('month');
      window.location.replace('/dashboard' + (month ? '?month=' + encodeURIComponent(month) : ''));
      return;
    }
    var hint = JSON.parse(window.localStorage.getItem('monthra.boot') || '{}');
    if (hint.theme === 'light' || hint.theme === 'dark') {
      root.setAttribute('data-theme', hint.theme);
    }
  } catch (_) {
    // Storage blocked or a malformed hint: the page as anyone sees it.
  }
  // The story starts on day 1: hold the last day's figures back until
  // landing.js takes over, and show them if it never does.
  if (!calm) {
    root.classList.add('waiting');
    window.setTimeout(function () { root.classList.remove('waiting'); }, 4000);
  }
})();
