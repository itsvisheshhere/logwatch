#!/usr/bin/env bash

LOGFILE="$1"
trap 'echo "Stopping logwatch..."; exit 0' SIGINT SIGTERM

handle_alert() {
    local line="$1"
    echo "[ALERT] $line"
}

tail -f "$LOGFILE" | grep --line-buffered -E "ERROR|WARN" | while read -r line; do
    handle_alert "$line"
done

WEBHOOK_URL="${LOGWATCH_WEBHOOK_URL:?Error: set LOGWATCH_WEBHOOK_URL before running this script}"

handle_alert() {
    local line="$1"
    echo "[ALERT] $line"
    curl -s -X POST -H "Content-Type: application/json" \
         -d "{\"content\": \"$line\"}" "$WEBHOOK_URL"
}

rotate_old_logs() {
    local dir="$1"
    local days="$2"
    find "$dir" -name "*.log" -mtime "+$days" -exec gzip {} \;
}
if [[ "${1:-}" == "--rotate" ]]; then
    rotate_old_logs "." 7
    exit 0
fi

rotate_old_logs() {
    local dir="$1"
    local days="$2"
    find "$dir" -name "*.log" -mtime "+$days" -exec gzip {} \;
}

if [[ "${1:-}" == "--rotate" ]]; then
    rotate_old_logs "." 7
    exit 0
fi
