{{flutter_js}}
{{flutter_build_config}}

// nginx writes a fresh CSP nonce on this script's tag for every response
// (index.html); the engine tags the styles and scripts it creates with it,
// so the CSP needs no 'unsafe-inline'. Without nginx (flutter run) the
// placeholder stays and no CSP applies.
const nonce = document.currentScript ? document.currentScript.nonce : undefined;

// The engine writes its own viewport tag (`flt-viewport`, maximum-scale=5).
// iOS Safari zooms into a focused field whose text is under 16 px (every
// shadcn field), and the canvas takes every touch (touch-action: none), so
// nobody can pinch back: the page stayed zoomed until a reload. With
// maximum-scale=1 Safari no longer zooms on focus; it still lets a person
// pinch-zoom (iOS ignores the limit for that since iOS 10).
const viewport = 'width=device-width, initial-scale=1.0, maximum-scale=1.0';
function holdViewport() {
  for (const meta of document.querySelectorAll('meta[name="viewport"]')) {
    if (meta.content !== viewport) meta.content = viewport;
  }
}

window.addEventListener(
  'flutter-first-frame',
  () => {
    const splash = document.getElementById('splash');
    if (splash) splash.remove();
    holdViewport();
    // The engine writes the tag again on a hot restart (and could on a view
    // change): keep it.
    new MutationObserver(holdViewport).observe(document.head, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ['content'],
    });
  },
  { once: true },
);

// Where the build's files are: tool/version_web_build.dart writes the folders
// of this release here (static/<group>-<hash>/, cached for a year). Empty in
// `flutter run`: the files sit next to index.html.
const bases = {/* tool/version_web_build.dart */};

// A deploy between this file and the ones it names leaves the page asking for
// folders that are gone, with the splash up for good. When the start fails and
// the server already has another release, load that one, once per release.
async function reloadIfDeployed() {
  if (!bases.entrypointBaseUrl) return;
  stopWatching();
  try {
    const answer = await fetch('/flutter_bootstrap.js', { cache: 'no-store' });
    if (!answer.ok || (await answer.text()).includes(JSON.stringify(bases))) return;
    const key = 'monthra.reloaded';
    if (sessionStorage.getItem(key) === bases.entrypointBaseUrl) return;
    sessionStorage.setItem(key, bases.entrypointBaseUrl);
    window.location.reload();
  } catch (_) {
    // Offline or storage blocked: the page stays as it is.
  }
}
function stopWatching() {
  // Capture: a script that fails to load does not bubble.
  window.removeEventListener('error', reloadIfDeployed, true);
  window.removeEventListener('unhandledrejection', reloadIfDeployed);
}
window.addEventListener('error', reloadIfDeployed, true);
window.addEventListener('unhandledrejection', reloadIfDeployed);
window.addEventListener('flutter-first-frame', stopWatching, { once: true });

// The WebAssembly build (skwasm) runs single-threaded: multi-threading needs
// cross-origin isolation (COEP), which would block Cloudflare's frame inside
// /turnstile.html. Browsers without WebAssembly GC (Safari, older ones) get
// the dart2js + CanvasKit build.
_flutter.loader.load({
  config: {
    ...bases,
    nonce: nonce || undefined,
    suppressMultithreadingWarning: true,
  },
});
