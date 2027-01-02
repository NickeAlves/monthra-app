#!/usr/bin/env bash
# Fills the sign-in and sign-up forms the ways password managers do and
# checks that the app sends what was filled (issue #66). Every API call is
# answered here: nothing leaves the browser.
# Usage: scripts/smoke-autofill.sh <running web container>
set -euo pipefail

container=${1:?usage: smoke-autofill.sh <running web container>}
# The image has the browsers; the package must be the same version.
version=1.66.1
image=mcr.microsoft.com/playwright/python:v$version-noble@sha256:1d5f6a9023d01cfbde83df74ac04bd7993bdde2ca3533ae78d1d06db8a2bc9f2

# On the container's own network, the pages are at 127.0.0.1:8080.
docker run --rm -i --init --ipc=host --network "container:$container" \
  -e BROWSERS="${BROWSERS:-chromium webkit}" "$image" bash -c \
  "pip install -q --break-system-packages --root-user-action=ignore playwright==$version && cat > /tmp/autofill.py && python3 /tmp/autofill.py" <<'PY'
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

from playwright.sync_api import sync_playwright

ORIGIN = "http://127.0.0.1:8080"
# The fields' autocomplete names (in the form's order) and the JSON they send.
FORMS = {
    "/login": {
        "button": "Sign in",
        "fields": {
            "email": ("email", "ana@example.com"),
            "current-password": ("password", "made-up-password"),
        },
    },
    "/register": {
        "button": "Create account",
        "fields": {
            "name": ("name", "Ana Souza"),
            "email": ("email", "ana@example.com"),
            "new-password": ("password", "made-up-password"),
        },
    },
}

# What an extension does to an input: set the value, then say so.
FILL = """([name, value]) => {
  const input = document.querySelector(`input[autocomplete="${name}"]`);
  if (!input) throw new Error(`no ${name} input`);
  Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')
    .set.call(input, value);
  input.dispatchEvent(new Event('input', {bubbles: true}));
  input.dispatchEvent(new Event('change', {bubbles: true}));
}"""
FOCUS = "(name) => document.querySelector(`input[autocomplete=\"${name}\"]`).focus()"
BLUR = "() => document.activeElement.blur()"


def answer(route):
    if route.request.url.endswith("/auth/csrf"):
        route.fulfill(json={"csrfToken": "test"})
    else:
        route.fulfill(
            status=422,
            content_type="application/problem+json",
            body=json.dumps({"status": 422, "code": "validation_failed"}),
        )


def open_page(browser, path, width):
    page = browser.new_page(
        viewport={"width": width, "height": 900}, locale="en-US"
    )
    page.route("**/api/v1/**", answer)
    page.goto(ORIGIN + path)
    page.wait_for_selector("flt-semantics-placeholder", state="attached")
    page.wait_for_timeout(700)
    return page


def places(browser, path, width):
    """Where the fields and the button are, read from the semantics tree."""
    form = FORMS[path]
    page = open_page(browser, path, width)
    page.evaluate("document.querySelector('flt-semantics-placeholder').click()")

    def center(locator):
        locator.wait_for(state="attached")
        box = locator.bounding_box()
        return box["x"] + box["width"] / 2, box["y"] + box["height"] / 2

    # The inputs are in the form's order.
    inputs = page.locator("flt-semantics-host input")
    at = {name: center(inputs.nth(i)) for i, name in enumerate(form["fields"])}
    at["button"] = center(
        page.get_by_role("button", name=form["button"], exact=True).first
    )
    page.close()
    return at


def typed(page, at, values):
    for name, value in values.items():
        page.mouse.click(*at[name])
        page.wait_for_timeout(200)
        page.keyboard.type(value)


def start(page, at, values):
    page.mouse.click(*at[next(iter(values))])
    page.wait_for_timeout(300)


def together(page, at, values):
    start(page, at, values)
    for item in values.items():
        page.evaluate(FILL, list(item))


def one_by_one(page, at, values):
    start(page, at, values)
    for name, value in values.items():
        page.evaluate(FOCUS, name)
        page.wait_for_timeout(5)
        page.evaluate(FILL, [name, value])
        page.wait_for_timeout(5)
        page.evaluate(BLUR)
        page.wait_for_timeout(80)


def backwards(page, at, values):
    one_by_one(page, at, dict(reversed(values.items())))


def after_leaving(page, at, values):
    start(page, at, values)
    page.evaluate(BLUR)
    page.wait_for_timeout(400)
    for item in values.items():
        page.evaluate(FILL, list(item))


def then_click(page, at, values):
    after_leaving(page, at, values)
    page.wait_for_timeout(200)
    page.mouse.click(*at["email"])


SCENARIOS = [typed, together, one_by_one, backwards, after_leaving, then_click]


def check(case):
    """Every scenario of one form at one width; its lines and the verdict."""
    engine, path, width = case
    form = FORMS[path]
    values = {n: v for n, (_, v) in form["fields"].items()}
    wanted = {key: v for key, v in form["fields"].values()}
    lines, passed = [], True
    with sync_playwright() as p:
        browser = getattr(p, engine).launch()
        at = places(browser, path, width)
        for scenario in SCENARIOS:
            page = open_page(browser, path, width)
            sent = []
            page.on(
                "request",
                lambda r, sent=sent: sent.append(r.post_data_json)
                if r.method == "POST" and r.url.endswith(path)
                else None,
            )
            try:
                scenario(page, at, values)
                page.wait_for_timeout(300)
                page.mouse.click(*at["button"])
                page.wait_for_timeout(700)
                got = sent[0] if sent else {}
                missing = [k for k, v in wanted.items() if got.get(k) != v]
                note = "" if not missing else "missing " + ", ".join(missing)
                if not sent:
                    note = "nothing sent"
            except Exception as e:
                note = str(e).splitlines()[0]
            passed &= not note
            lines.append(
                f"{'FAIL' if note else 'ok  '} {engine} {path} at {width}px, "
                f"{scenario.__name__} {note}"
            )
            page.close()
        browser.close()
    return lines, passed


if __name__ == "__main__":
    cases = [
        (engine, path, width)
        for engine in os.environ["BROWSERS"].split()
        for path in FORMS
        for width in (390, 820, 1440)
    ]
    passed = True
    # A few browsers at a time: more would starve each other of CPU.
    with ProcessPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
        for lines, ok in pool.map(check, cases):
            print("\n".join(lines), flush=True)
            passed &= ok
    sys.exit(not passed)
PY
echo "autofill test passed ($container)"
