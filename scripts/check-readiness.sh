#!/usr/bin/env bash
set -euo pipefail

url="${1:?Usage: check-readiness.sh URL}"
response="$(mktemp)"
trap 'rm -f "$response"' EXIT

for attempt in {1..30}; do
    if status="$(curl --silent --max-time 2 --output "$response" --write-out '%{http_code}' "$url")" &&
        [[ "$status" == 200 ]]; then
        printf 'GET %s returned HTTP 200\n' "$url"
        cat "$response"
        printf '\n'
        exit 0
    fi

    printf 'Attempt %d: HTTP %s\n' "$attempt" "${status:-000}"
    if [[ "$attempt" != 30 ]]; then
        sleep 2
    fi
done

printf 'GET %s did not return HTTP 200\n' "$url" >&2
exit 1
