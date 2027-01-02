#!/usr/bin/env bash
# Smoke test of the web image: routing, CSP nonce, security headers, bundled
# engine. Usage: scripts/smoke-web.sh [base URL]  (default http://127.0.0.1:8080)
set -euo pipefail

base=${1:-http://127.0.0.1:8080}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Answers go to a file before grep reads them: with pipefail, `curl | grep -q`
# fails now and then, because grep leaves at the first match and curl then
# cannot write the rest (exit 23).
fail() { echo "FAIL: $*" >&2; exit 1; }
header() { grep -i "^$1:" | head -1 | cut -d' ' -f2- | tr -d '\r'; }
# Every script tag carries the same per-response nonce (boot.js, flutter_bootstrap.js).
page_nonce() { grep -o 'nonce="[0-9a-f]\{32\}"' "$1" | cut -d'"' -f2 | sort -u; }

entries=$tmp/entries
. "$(dirname "$0")/static-paths.sh"

curl -sSf -o "$tmp/health" "$base/nginx-health" || fail "health check"
grep -qx ok "$tmp/health" || fail "health check"

curl -sS -D "$tmp/headers" -o "$tmp/index.html" "$base/login"
read_entries
for group in engine assets app shell landing; do
  [[ "$(folder "$group" | wc -l)" -eq 1 ]] || fail "the entry files must name one $group folder"
done
nonce=$(page_nonce "$tmp/index.html")
[ -n "$nonce" ] || fail "index.html has no nonce"
[ "$(wc -l <<< "$nonce")" -eq 1 ] || fail "index.html scripts carry different nonces"
[ "$(grep -c 'nonce="' "$tmp/index.html")" -ge 2 ] || fail "boot.js and flutter_bootstrap.js must both carry the nonce"
! grep -q __CSP_NONCE__ "$tmp/index.html" || fail "nonce placeholder left in index.html"
# boot.js applies the saved theme before the first paint: a synchronous head script.
grep -q '<script src="/static/shell-[0-9a-f]*/boot.js" nonce=' "$tmp/index.html" || fail "index.html must load boot.js"
[[ "$(curl -sS -o "$tmp/boot.js" -w '%{content_type}' "$(at boot.js)")" = application/javascript ]] \
  || fail "boot.js content type"
grep -q "monthra.boot" "$tmp/boot.js" || fail "boot.js must read the monthra.boot hint"
csp=$(header content-security-policy < "$tmp/headers")
[[ "$csp" == *"'nonce-$nonce'"* ]] || fail "CSP does not carry the page nonce: $csp"
[[ "$csp" == *"connect-src 'self'"* ]] || fail "CSP connect-src: $csp"
# 'none' would void <base href="/">, and deep routes would resolve the assets wrong.
[[ "$csp" == *"base-uri 'self'"* ]] || fail "CSP base-uri: $csp"
[[ "$csp" != *"'unsafe-inline'"* && "$csp" != *"'unsafe-eval'"* ]] || fail "CSP allows inline code or eval: $csp"
[ "$(header cache-control < "$tmp/headers")" = no-cache ] || fail "index.html must not be cached"
for h in strict-transport-security x-content-type-options x-frame-options referrer-policy \
         permissions-policy cross-origin-opener-policy cross-origin-resource-policy; do
  [ -n "$(header "$h" < "$tmp/headers")" ] || fail "missing header $h"
done
! grep -qi '^server: nginx/' "$tmp/headers" || fail "nginx version exposed"

[[ "$(header x-robots-tag < "$tmp/headers")" = noindex ]] || fail "the app must not be indexed"
[[ "$csp" == *"frame-src 'self'"* ]] || fail "CSP frame-src (the captcha frame): $csp"
[ "$(header x-frame-options < "$tmp/headers")" = DENY ] || fail "the app must not be framed"

# The captcha page: its own policy, framed by this origin only, no inline code.
curl -sS -D "$tmp/captcha-headers" -o "$tmp/turnstile.html" "$base/turnstile.html"
grep -q 'HTTP/[0-9.]* 200' "$tmp/captcha-headers" || fail "turnstile.html must be served"
captcha_csp=$(header content-security-policy < "$tmp/captcha-headers")
[[ "$captcha_csp" == *"script-src 'self' https://challenges.cloudflare.com"* ]] || fail "turnstile.html CSP script-src: $captcha_csp"
[[ "$captcha_csp" == *"frame-src https://challenges.cloudflare.com"* ]] || fail "turnstile.html CSP frame-src: $captcha_csp"
[[ "$captcha_csp" == *"frame-ancestors 'self'"* ]] || fail "turnstile.html CSP frame-ancestors: $captcha_csp"
[[ "$captcha_csp" != *"'unsafe-inline'"* && "$captcha_csp" != *"'unsafe-eval'"* ]] || fail "turnstile.html CSP allows inline code or eval: $captcha_csp"
[ "$(header x-frame-options < "$tmp/captcha-headers")" = SAMEORIGIN ] || fail "turnstile.html X-Frame-Options"
grep -q '<script src="turnstile.js">' "$tmp/turnstile.html" || fail "turnstile.html must load turnstile.js"
[ "$(curl -sS -o /dev/null -w '%{content_type}' "$base/turnstile.js")" = application/javascript ] \
  || fail "turnstile.js content type"

curl -sS -o "$tmp/second.html" "$base/login"
[ "$(page_nonce "$tmp/second.html")" != "$nonce" ] || fail "the nonce must change on every response"

curl -sS -o "$tmp/verify-email.html" "$base/verify-email"
grep -q 'flutter_bootstrap.js' "$tmp/verify-email.html" || fail "app routes must serve index.html"
[ "$(curl -sS -o /dev/null -w '%{http_code}' "$base/missing.js")" = 404 ] || fail "a missing file must be a 404"

# What the AI assistants call goes to the API, like /api: never the app's page.
# Without an API behind the image the answer is nginx's 502; with one, its own.
for path in /api/v1/me /mcp /oauth/authorize /oauth/token /.well-known/oauth-authorization-server \
            /.well-known/oauth-protected-resource /.well-known/oauth-protected-resource/mcp; do
  status=$(curl -sS --max-time 40 -o "$tmp/proxied" -w '%{http_code}' "$base$path")
  [[ "$status" != 200 ]] || ! grep -q 'flutter_bootstrap.js' "$tmp/proxied" || fail "$path must go to the API"
done
[[ "$(curl -sS -o /dev/null -w '%{http_code}' "$base/.well-known/openid-configuration")" = 404 ]] \
  || fail "an unknown well-known document must be a 404"
curl -sS -o "$tmp/connect.html" "$base/connect-assistant"
grep -q 'flutter_bootstrap.js' "$tmp/connect.html" || fail "/connect-assistant must serve the app"

# The public pages: plain HTML at their own addresses, the strictest CSP, and
# not indexed while PUBLIC_ORIGIN is unset (scripts/smoke-public-origin.sh
# checks it set).
for page in "/ pt-BR" "/es es-ES" "/en en-US" "/privacidade pt-BR" "/es/privacidad es-ES" "/en/privacy en-US"; do
  read -r path lang <<< "$page"
  curl -sSf -D "$tmp/page-headers" -o "$tmp/page.html" "$base$path" || fail "$path must be served"
  grep -q "<html lang=\"$lang\">" "$tmp/page.html" || fail "$path must be in $lang"
  ! grep -q 'flutter_bootstrap.js\|__PUBLIC_ORIGIN__' "$tmp/page.html" || fail "$path is not the finished public page"
  [[ "$(header x-robots-tag < "$tmp/page-headers")" = noindex ]] || fail "$path must be noindex without PUBLIC_ORIGIN"
  page_csp=$(header content-security-policy < "$tmp/page-headers")
  [[ "$page_csp" == *"script-src 'self'; style-src 'self';"* && "$page_csp" != *unsafe* ]] || fail "$path CSP: $page_csp"
  [[ "$(header x-frame-options < "$tmp/page-headers")" = DENY ]] || fail "$path must not be framed"
done
curl -sSf -o "$tmp/landing.html" "$base/" || fail "/ must be served"
grep -q 'href="/register"' "$tmp/landing.html" || fail "the public page must lead to the sign-up"
[[ "$(curl -sS -o /dev/null -w '%{http_code} %{redirect_url}' "$base/es/")" = "301 $base/es" ]] || fail "/es/ must lead to /es"
[[ "$(curl -sS -o /dev/null -w '%{http_code}' "$base/landing/pt.html")" = 404 ]] || fail "the pages have one address each"
[[ "$(curl -sS -o /dev/null -w '%{http_code}' "$base/sitemap.xml")" = 404 ]] || fail "no sitemap without PUBLIC_ORIGIN"
curl -sSf "$base/robots.txt" > "$tmp/robots.txt" || fail "robots.txt"
! grep -qi sitemap "$tmp/robots.txt" || fail "robots.txt must name no sitemap without PUBLIC_ORIGIN"
for file in landing-boot.js landing.js app-prefetch.js landing.css; do
  curl -sSf -o /dev/null "$(at "landing/$file")" || fail "landing/$file"
done
curl -sSf -o /dev/null "$base/landing/og-pt.png" || fail "/landing/og-pt.png"
curl -sS -o "$tmp/dashboard.html" "$base/dashboard"
grep -q 'flutter_bootstrap.js' "$tmp/dashboard.html" || fail "/dashboard must serve the app"

curl -sSf -o "$tmp/flutter_bootstrap.js" "$base/flutter_bootstrap.js" || fail "flutter_bootstrap.js must be served"
grep -q '"useLocalCanvasKit":true' "$tmp/flutter_bootstrap.js" || fail "CanvasKit must be bundled"
[[ "$(curl -sS -o /dev/null -w '%{content_type}' "$(at canvaskit/canvaskit.wasm)")" = application/wasm ]] \
  || fail "wasm content type"
# The WebAssembly build (--wasm) sits next to the dart2js one: its module
# and its JavaScript glue must go out with types a browser will run.
grep -q '"compileTarget":"dart2wasm"' "$tmp/flutter_bootstrap.js" || fail "the wasm build must be listed"
[[ "$(curl -sS -o /dev/null -w '%{content_type}' "$(at main.dart.wasm)")" = application/wasm ]] \
  || fail "main.dart.wasm content type"
case "$(curl -sS -o /dev/null -w '%{content_type}' "$(at main.dart.mjs)")" in
  application/javascript*|text/javascript*) ;;
  *) fail "main.dart.mjs content type" ;;
esac
# The UI font is bundled (font-src 'self'), served as a font and compressed.
font=$(at assets/assets/fonts/inter/Inter-Regular.ttf)
[ "$(curl -sS -o /dev/null -w '%{content_type}' "$font")" = font/ttf ] || fail "font content type"
curl -sS -H 'Accept-Encoding: gzip' -D "$tmp/font-headers" -o /dev/null "$font"
grep -qi '^content-encoding: gzip' "$tmp/font-headers" \
  || fail "fonts must be served compressed"
# tool/prune_web_fonts.dart ran: the icon font weights and the Geist fonts the
# app does not draw with are gone; the weight it does (300, 1.5 px) stays.
manifest=$(curl -sSf "$(at assets/FontManifest.json)")
! grep -q 'lucide_icons_flutter/Lucide[124-6]00' <<< "$manifest" \
  || fail "unused Lucide weights still in FontManifest.json"
! grep -q 'shadcn_ui/Geist' <<< "$manifest" \
  || fail "unused Geist fonts still in FontManifest.json"
grep -q 'lucide_icons_flutter/Lucide300"' <<< "$manifest" \
  || fail "the Lucide 300 weight the app draws with is missing"
# Precompressed files: Brotli for whoever accepts it, gzip for the rest, never
# mixed up by a cache, with their own type and security headers.
while read -r file type; do
  for encoding in br gzip; do
    accept=gzip
    [ "$encoding" = gzip ] || accept='gzip, deflate, br'
    curl -sSf -H "Accept-Encoding: $accept" -D "$tmp/file-headers" -o /dev/null "$(at "$file")" || fail "$file"
    [ "$(header content-encoding < "$tmp/file-headers")" = "$encoding" ] || fail "$file must be served as $encoding"
    [ "$(header content-type < "$tmp/file-headers")" = "$type" ] || fail "$file content type as $encoding"
    grep -qi '^vary:.*accept-encoding' "$tmp/file-headers" || fail "$file must vary on Accept-Encoding"
    [ "$(header x-content-type-options < "$tmp/file-headers")" = nosniff ] || fail "$file headers as $encoding"
  done
done <<'FILES'
main.dart.js application/javascript
main.dart.wasm application/wasm
canvaskit/canvaskit.wasm application/wasm
canvaskit/skwasm.wasm application/wasm
assets/assets/fonts/inter/Inter-Regular.ttf font/ttf
FILES
# The HTML has no precompressed twin (nginx rewrites it): gzipped as it goes
# out, for a browser that takes Brotli too.
for page in / /login /privacidade; do
  curl -sSf -H 'Accept-Encoding: gzip, deflate, br' -D "$tmp/html-headers" -o /dev/null "$base$page" || fail "$page"
  [ "$(header content-encoding < "$tmp/html-headers")" = gzip ] || fail "$page must be served compressed"
done
# index.html preloads every font of the manifest, and nothing else: the engine
# asks for them late, and a preload nobody uses is a wasted download.
grep -o '"asset":"[^"]*"' <<< "$manifest" | cut -d'"' -f4 | sort > "$tmp/fonts"
grep -o 'rel="preload"[^>]*href="/static/assets-[^"]*' "$tmp/index.html" | sed 's|.*href="/static/assets-[0-9a-f]*/assets/||' | grep -v FontManifest | sort > "$tmp/preloads"
diff "$tmp/fonts" "$tmp/preloads" || fail "index.html must preload the fonts of FontManifest.json"

# Browser cache: a year for the files whose address follows their content, a
# question to the server for everything at a fixed address, never for a 404.
caching() { curl -sS -o /dev/null -D - "$@" | header cache-control; }
for file in canvaskit/skwasm.wasm assets/FontManifest.json main.dart.js boot.js splash/symbol.svg landing/landing.css; do
  url=$(at "$file")
  [[ "$(caching "$url")" = 'public, max-age=31536000, immutable' ]] || fail "$file must be cached for a year"
  etag=$(curl -sS -o /dev/null -D - "$url" | header etag)
  [[ "$(caching -H "If-None-Match: $etag" "$url")" = 'public, max-age=31536000, immutable' ]] || fail "$file: Cache-Control of a 304"
done
for path in / /login /flutter_bootstrap.js /manifest.json /favicon.svg /turnstile.html /turnstile.js \
            /static/app-000000000000/main.dart.js; do
  [[ "$(caching "$base$path")" = no-cache ]] || fail "$path must be revalidated"
done
for path in /static/app-000000000000/main.dart.js /main.dart.js /boot.js /canvaskit/canvaskit.js; do
  [[ "$(curl -sS -o /dev/null -w '%{http_code}' "$base$path")" = 404 ]] || fail "$path must be a 404"
done

echo "smoke test passed ($base)"
