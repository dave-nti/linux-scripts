#!/bin/bash
set -euo pipefail

RETENTION_DAYS=7

LOCK_FILE="/tmp/backup.lock"

HC_URL="${HC_URL:-}"

ping_hc() {
  if [[ -n "$HC_URL" ]]; then
    curl -fsS -m 10 --retry 3 -o /dev/null "${HC_URL}${1:-}" || true
  fi
}

exec 200>"$LOCK_FILE"
if ! flock -n 200; then
  echo "$(date) WARN: previous run still in progress, skipping" >> ~/backup.log
  exit 0
fi


SOURCE_DIR="$HOME/important-data"

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "$(date) ERROR: source folder missing: $SOURCE_DIR" >> ~/backup.log
  ping_hc /fail
  exit 1
fi

mkdir -p ~/backups

tar -czf "$HOME/backups/backup-$(date +%F-%H%M%S).tar.gz" "$SOURCE_DIR"

find ~/backups -type f -name 'backup-*.tar.gz' -mtime +"$RETENTION_DAYS" -delete

echo "$(date) backup finished" >> ~/backup.log
ping_hc
