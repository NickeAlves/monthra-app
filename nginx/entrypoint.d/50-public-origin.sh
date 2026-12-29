#!/bin/sh
# Writes /tmp/nginx-public.conf: the site's public address (PUBLIC_ORIGIN,
# https://host, no path), which the public pages, the sitemap and robots.txt
# need in full.
#   Unset: every page answers `noindex` and there is no sitemap (local,
#          staging, a production not announced yet).
#   Set:   the public pages may be indexed. The privacy policy must be
#          finished first (landing/controller.json), or the container stops.
set -eu

pages=/usr/share/nginx/html/landing
origin="${PUBLIC_ORIGIN:-}"
if [ -n "$origin" ]; then
  host="${origin#https://}"
  case "$origin" in https://?*) ;; *) host="" ;; esac
  case "$host" in
    "" | *[!A-Za-z0-9.:-]* | .* | -* | :*)
      echo "$0: PUBLIC_ORIGIN must be https://host, got '$origin'" >&2
      exit 1 ;;
    *) ;;
  esac
  if grep -lq 'data-draft' "$pages"/privacy-*.html; then
    echo "$0: the privacy policy still has fields to fill in" \
      "(landing/controller.json); unset PUBLIC_ORIGIN or finish it" >&2
    exit 1
  fi
  robots=""
  sitemap="Sitemap: $origin/sitemap.xml"
else
  robots="noindex"
  sitemap=""
fi

cat > /tmp/nginx-public.conf <<CONF
map \$host \$public_origin { default "$origin"; }
map \$host \$public_robots { default "$robots"; }
map \$host \$public_sitemap { default "$sitemap"; }
CONF
echo "$0: public origin ${origin:-unset, pages not indexed}"
