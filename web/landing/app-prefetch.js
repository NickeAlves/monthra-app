// Downloads the app's largest files while the public page sits idle, so
// "Entrar" and "Criar conta" open the app from the browser's cache (issue
// #50; user decision of 2026-12-30). Nothing runs from here, and a failure
// changes nothing: the app then downloads them itself.
(function () {
  'use strict';
  // What flutter.js picks (its `builds` and `defaultWasmSupport`): the
  // WebAssembly build on Chromium, the JavaScript one everywhere else.
  // scripts/first-load-size.sh measures the same files (test/tool/
  // first_load_test.dart keeps the two lists equal).
  const FILES = {
    chromium: [
      '/canvaskit/skwasm.wasm',
      '/main.dart.wasm',
      '/canvaskit/skwasm.js',
      '/main.dart.mjs',
    ],
    others: [
      '/canvaskit/canvaskit.wasm',
      '/main.dart.js',
      '/canvaskit/canvaskit.js',
    ],
  };

  // Data saver or a slow network, where the browser says so (Safari and
  // Firefox do not).
  const network = navigator.connection;
  if (network && (network.saveData || /2g|3g/.test(network.effectiveType || ''))) return;

  const files = navigator.vendor === 'Google Inc.' ? FILES.chromium : FILES.others;

  // One at a time: leaving the page loses one download at most.
  const download = async () => {
    try {
      for (const file of files) {
        const answer = await fetch(file, { priority: 'low' });
        if (!answer.ok) return;
        // Read to the end, or the browser may not keep it.
        await answer.arrayBuffer();
      }
    } catch (_) {
      // Offline, or the page is going away.
    }
  };

  const whenIdle = () => {
    if ('requestIdleCallback' in window) {
      window.requestIdleCallback(download, { timeout: 5000 });
    } else {
      window.setTimeout(download, 2000);
    }
  };
  if (document.readyState === 'complete') whenIdle();
  else window.addEventListener('load', whenIdle, { once: true });
})();
