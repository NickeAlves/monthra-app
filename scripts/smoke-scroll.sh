#!/usr/bin/env bash
# Scrolls every public page with the mouse wheel in WebKit, Safari's engine:
# it once refused to scroll pages that Chromium did (issue #48).
# Usage: scripts/smoke-scroll.sh <running web container>
set -euo pipefail

container=${1:?usage: smoke-scroll.sh <running web container>}
# The image has the browsers; the package must be the same version.
version=1.66.1
image=mcr.microsoft.com/playwright/python:v$version-noble@sha256:1d5f6a9023d01cfbde83df74ac04bd7993bdde2ca3533ae78d1d06db8a2bc9f2

# On the container's own network, the pages are at 127.0.0.1:8080.
docker run --rm -i --init --ipc=host --network "container:$container" "$image" bash -c \
  "pip install -q --break-system-packages --root-user-action=ignore playwright==$version && python3 -" <<'PY'
import sys

from playwright.sync_api import sync_playwright

PAGES = ["/", "/es", "/en", "/privacidade", "/es/privacidad", "/en/privacy"]
WHEEL = 600
failed = False
with sync_playwright() as p:
    browser = p.webkit.launch()
    for width in (390, 1280):
        page = browser.new_page(viewport={"width": width, "height": 760})
        for path in PAGES:
            answer = page.goto(f"http://127.0.0.1:8080{path}")
            assert answer.ok, f"{path}: HTTP {answer.status}"
            page.mouse.move(width / 2, 400)
            page.mouse.wheel(0, WHEEL)
            try:
                page.wait_for_function("scrollY > 0", timeout=5000)
            except Exception:
                pass
            y, extra = page.evaluate(
                "[scrollY, document.documentElement.scrollWidth - innerWidth]"
            )
            ok = y > 0 and extra <= 0
            failed |= not ok
            print(f"{'ok  ' if ok else 'FAIL'} {path} at {width}px: scrolled {y}px, {extra}px too wide")
    browser.close()
sys.exit(failed)
PY
echo "scroll test passed ($container)"
