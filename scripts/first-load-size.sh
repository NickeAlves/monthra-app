#!/usr/bin/env bash
# What a first visit to the app downloads before its first frame, as a
# browser that takes Brotli gets it, against a budget (issue #50).
# Usage: scripts/first-load-size.sh [base URL]  (default http://127.0.0.1:8080)
# A higher budget is a decision: say in the pull request what it pays for.
set -euo pipefail

base=${1:-http://127.0.0.1:8080}
# KB (1000 bytes): the size measured on 2026-12-30 plus about 3%.
budget_chromium=${BUDGET_CHROMIUM_KB:-2700}
budget_others=${BUDGET_OTHERS_KB:-3600}

entries=$(mktemp)
report=$(mktemp)
trap 'rm -f "$entries" "$report"' EXIT
. "$(dirname "$0")/static-paths.sh"
read_entries

# Every browser: the page, its scripts and styles, the asset lists. The fonts
# come from FontManifest.json (the engine loads all of them).
shared=(login boot.js splash.css splash/symbol.svg flutter_bootstrap.js
  assets/FontManifest.json assets/AssetManifest.bin.json)
# What flutter.js picks: the WebAssembly build on Chromium, the JavaScript one
# on Safari and Firefox. web/landing/app-prefetch.js lists the same files.
chromium=(canvaskit/skwasm.wasm main.dart.wasm canvaskit/skwasm.js main.dart.mjs)
others=(canvaskit/canvaskit.wasm main.dart.js canvaskit/canvaskit.js)

manifest=$(curl -sSf "$(at assets/FontManifest.json)")
while read -r font; do
  # The engine encodes the manifest's path once more.
  shared+=("assets/${font//%/%25}")
done < <(grep -o '"asset":"[^"]*"' <<< "$manifest" | cut -d'"' -f4)

size() {
  local path=$1
  curl --fail --silent --show-error \
    --header 'Accept-Encoding: br, gzip' \
    --output /dev/null \
    --write-out '%{size_download}' \
    "$(at "$path")"
}

failed=0
measure() {
  local name=$1 budget=$2 total=0 bytes file verdict=ok
  shift 2
  printf '\n**%s**\n\n| File | KB |\n|---|---:|\n' "$name" >> "$report"
  for file in "$@"; do
    bytes=$(size "$file") || { echo "FAIL: $file" >&2; exit 1; }
    total=$((total + bytes))
    printf '| `%s` | %d |\n' "$file" $((bytes / 1000)) >> "$report"
  done
  if [ $((total / 1000)) -gt "$budget" ]; then
    verdict='over budget'
    failed=1
  fi
  printf '| **Total** (budget %d, %s) | **%d** |\n' "$budget" "$verdict" $((total / 1000)) >> "$report"
}
measure 'First load, Chromium' "$budget_chromium" "${shared[@]}" "${chromium[@]}"
measure 'First load, Safari and Firefox' "$budget_others" "${shared[@]}" "${others[@]}"

cat "$report"
[ -z "${GITHUB_STEP_SUMMARY:-}" ] || cat "$report" >> "$GITHUB_STEP_SUMMARY"
[ "$failed" -eq 0 ] || { echo "FAIL: the first load is over its budget" >&2; exit 1; }
