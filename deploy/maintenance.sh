#!/bin/sh
# Maintenance mode: public pages show "under maintenance" (HTTP 503); sign-in, the panel, driver and
# customer links and the API keep working. Restarts only the web container: no rebuild, a few seconds.
#   Run on the server, from the deploy folder:  sh maintenance.sh on | off | status
set -eu
cd "$(dirname "$0")"

case "${1:-status}" in
  on | off)
    if grep -q '^MAINTENANCE=' .env; then
      sed -i "s|^MAINTENANCE=.*|MAINTENANCE=$1|" .env
    else
      printf '\nMAINTENANCE=%s\n' "$1" >> .env
    fi
    docker compose --env-file .env up -d web
    echo "maintenance: $1"
    ;;
  status)
    echo "maintenance: $(sed -n 's/^MAINTENANCE=//p' .env | tail -1)"
    ;;
  *)
    echo "usage: sh maintenance.sh on | off | status" >&2
    exit 1
    ;;
esac
