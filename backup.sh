#!/bin/bash
set -Eeuo pipefail

LOG_FILE="$HOME/backup.log"
RETENTION_DAYS=7
LOCK_FILE="/tmp/backup.lock"
HC_URL="${HC_URL:-}"

ping_hc() {
  if [[ -n "$HC_URL" ]]; then
    curl -fsS -m 10 --retry 3 -o /dev/null "${HC_URL}${1:-}" || true
  fi
}

on_error() {
  local exit_code=$?          # must be the first line: it captures the failing command's exit code
  local line_no=$1
  local failed_cmd=$2

  trap - ERR                  # stop the trap from re-triggering if something below fails

  echo "[$(date '+%F %T')] ERROR: '${failed_cmd}' failed on line ${line_no} (exit ${exit_code})" >> "$LOG_FILE" || true
  ping_hc /fail
  exit "$exit_code"
}
trap 'on_error $LINENO "$BASH_COMMAND"' ERR

exec 200>"$LOCK_FILE"
if ! flock -n 200; then
  echo "$(date) WARN: previous run still in progress, skipping" >> "$LOG_FILE"
  exit 0
fi

SOURCE_DIR="$HOME/important-data"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "$(date) ERROR: source folder missing: $SOURCE_DIR" >> "$LOG_FILE"
  ping_hc /fail
  exit 1
fi

mkdir -p "$HOME/backups"

tar -czf "$HOME/backups/backup-$(date +%F-%H%M%S).tar.gz" "$SOURCE_DIR"

find "$HOME/backups" -type f -name 'backup-*.tar.gz' -mtime +"$RETENTION_DAYS" -delete

echo "$(date) backup finished" >> "$LOG_FILE"
ping_hc
