#!/bin/sh
# Writes /tmp/nginx-api.conf, which nginx/api-proxy.conf includes: the API
# address (API_UPSTREAM, host:port) and the DNS server that resolves it.
#   Docker compose: monthra-api:8080 on monthra-net (the default)
#   Railway:        API_UPSTREAM=<server service>.railway.internal:8080
# The resolver is the container's own (/etc/resolv.conf): Docker's embedded
# DNS locally, the platform's elsewhere. IPv6 stays on, since Railway's
# private DNS answers with IPv6 addresses only in older environments.
# nginx resolves the name on each request, so it starts while the API is down.
set -eu

upstream="${API_UPSTREAM:-monthra-api:8080}"
case "$upstream" in
  *[!A-Za-z0-9.:-]* | :* | *: | *:*:*)
    echo "$0: API_UPSTREAM must be host:port, got '$upstream'" >&2
    exit 1 ;;
  *:[0-9]*) ;;
  *)
    echo "$0: API_UPSTREAM must be host:port, got '$upstream'" >&2
    exit 1 ;;
esac
port="${upstream##*:}"
case "$port" in
  *[!0-9]*) echo "$0: API_UPSTREAM port must be a number, got '$port'" >&2; exit 1 ;;
esac

resolver=$(awk '$1 == "nameserver" { if ($2 ~ ":") print "[" $2 "]"; else print $2; exit }' /etc/resolv.conf)
if [ -z "$resolver" ]; then
  echo "$0: no nameserver in /etc/resolv.conf" >&2
  exit 1
fi

cat > /tmp/nginx-api.conf <<CONF
resolver $resolver valid=10s;
set \$api $upstream;
CONF
echo "$0: /api -> $upstream (resolver $resolver)"
