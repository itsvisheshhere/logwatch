#!/usr/bin/env bash
set -eu
if [[ "${1:-}" == --rotate ]]; then
    find "${2:-.}" -type f -name '*.log' -mtime +7 -exec gzip {} \;
    exit 0
fi
if [[ $# != 1 || ! -f "$1" || ! -r "$1" ]]; then
    echo "Usage: $0 FILE | --rotate [DIRECTORY]" >&2
    exit 2
fi
trap 'exit 0' INT TERM
tail -f -- "$1" | while IFS= read -r line; do
    case "$line" in
        *ERROR*|*WARN*)
            printf '[ALERT] %s\n' "$line"
            if [[ -n "${LOGWATCH_WEBHOOK_URL:-}" ]]; then
                payload=$(python3 -c 'import json,sys; print(json.dumps({"content":sys.stdin.readline().rstrip("\n")}))' <<< "$line")
                curl -fsS --max-time 5 -o /dev/null -H "Content-Type: application/json" \
                    --data "$payload" "$LOGWATCH_WEBHOOK_URL" || echo "Webhook delivery failed" >&2
            fi
            ;;
    esac
done
