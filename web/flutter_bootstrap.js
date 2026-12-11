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

// The WebAssembly build (skwasm) runs single-threaded: multi-threading needs
// cross-origin isolation (COEP), which would block Cloudflare's frame inside
// /turnstile.html. Browsers without WebAssembly GC (Safari, older ones) get
// the dart2js + CanvasKit build.
_flutter.loader.load({
  config: {
    nonce: nonce || undefined,
    suppressMultithreadingWarning: true,
  },
});
