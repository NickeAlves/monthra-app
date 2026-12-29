#!/usr/bin/env bash
# Checks PUBLIC_ORIGIN on the web image: a bad value or an unfinished privacy
# policy stops the container; a finished one makes the public pages indexable.
# Usage: scripts/smoke-public-origin.sh <image>
set -euo pipefail

image=${1:?usage: smoke-public-origin.sh <image>}
origin=https://monthra.example
name=monthra-public-origin-$$
tmp=$(mktemp -d)
trap 'docker rm -f "$name" >/dev/null 2>&1 || true; rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }
flags=(--read-only --tmpfs /tmp --cap-drop ALL --security-opt no-new-privileges:true)

refuses() { # <PUBLIC_ORIGIN> <words of the reason>
  local origin=$1 reason=$2 out
  if out=$(docker run --rm "${flags[@]}" -e "PUBLIC_ORIGIN=$origin" "$image" nginx -t 2>&1); then
    fail "PUBLIC_ORIGIN='$origin' must stop the container"
  fi
  grep -q "$reason" <<< "$out" || fail "PUBLIC_ORIGIN='$origin' stopped for another reason: $out"
}
refuses 'http://monthra.example' 'must be https'
refuses 'https://monthra.example/path' 'must be https'
refuses 'https://a"; return 200' 'must be https'

# The pages as they are: refused while the policy has fields to fill in.
docker run --rm --entrypoint tar "$image" -C /usr/share/nginx/html -cf - landing | tar -C "$tmp" -xf -
if grep -lq data-draft "$tmp"/landing/privacy-*.html; then
  refuses "$origin" 'privacy policy still has fields'
  for page in "$tmp"/landing/privacy-*.html; do
    sed 's/ data-draft//g' "$page" > "$page.new" && mv "$page.new" "$page"
  done
fi
chmod -R a+rX "$tmp"

docker run -d --name "$name" "${flags[@]}" -e "PUBLIC_ORIGIN=$origin" \
  -v "$tmp/landing:/usr/share/nginx/html/landing:ro" -p 127.0.0.1::8080 "$image" >/dev/null
address=$(docker port "$name" 8080/tcp | head -1)
get() { # <path> [curl options]
  local path=$1
  shift
  curl -sSf "$@" "http://$address$path" # NOSONAR: the container's port on 127.0.0.1
}
for _ in $(seq 50); do get /nginx-health >/dev/null 2>&1 && break; sleep 0.2; done

get /en -D "$tmp/headers" -o "$tmp/en.html"
! grep -qi '^x-robots-tag' "$tmp/headers" || fail "the public pages must be indexable"
grep -q "<link rel=\"canonical\" href=\"$origin/en\">" "$tmp/en.html" || fail "canonical address"
grep -q "hreflang=\"es-ES\" href=\"$origin/es\"" "$tmp/en.html" || fail "alternate languages"
! grep -q __PUBLIC_ORIGIN__ "$tmp/en.html" || fail "address placeholder left in the page"
# To a file first: `get | grep -q` fails now and then with pipefail (see smoke-web.sh).
get /robots.txt -o "$tmp/robots.txt"
grep -qx "Sitemap: $origin/sitemap.xml" "$tmp/robots.txt" || fail "robots.txt names the sitemap"
get /sitemap.xml > "$tmp/sitemap.xml"
[[ "$(grep -c "<loc>$origin/" "$tmp/sitemap.xml")" -eq 6 ]] || fail "the sitemap lists the six pages"
! grep -q __PUBLIC_ORIGIN__ "$tmp/sitemap.xml" || fail "address placeholder left in the sitemap"
get /login -D "$tmp/login-headers" -o /dev/null
grep -qi '^x-robots-tag: noindex' "$tmp/login-headers" || fail "the app must stay noindex"

echo "public origin test passed ($image)"
