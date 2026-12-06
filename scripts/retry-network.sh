#!/usr/bin/env bash
# Runs a build again when it failed on the network. Maven Central answers
# 429 (Too Many Requests) to busy CI runners now and then; Gradle retries a
# request only for a few seconds and Flutter retries the build after 100 ms.
# What Gradle downloaded before the failure stays in ~/.gradle, so each
# attempt asks the network for less. Any other failure ends at once.
# Usage: scripts/retry-network.sh <command> [args...]
# ATTEMPTS (default 3) and WAIT (seconds before the second attempt, doubled
# after each one; default 60) tune it.
set -euo pipefail

[ $# -gt 0 ] || { echo "usage: $0 <command> [args...]" >&2; exit 2; }

attempts=${ATTEMPTS:-3}
wait=${WAIT:-60}
log=$(mktemp)
trap 'rm -f "$log"' EXIT

# Flutter's verdict on a Gradle failure, or the HTTP answer itself.
network='Gradle threw an error while downloading artifacts from the network|Received status code (429|5[0-9][0-9])'

for attempt in $(seq 1 "$attempts"); do
  status=0
  "$@" 2>&1 | tee "$log" || status=$?
  [ "$status" -eq 0 ] && exit 0
  if [ "$attempt" -eq "$attempts" ] || ! grep -qE "$network" "$log"; then
    exit "$status"
  fi
  echo "::warning::Network error on attempt $attempt of $attempts; trying again in ${wait}s"
  sleep "$wait"
  wait=$((wait * 2))
done
