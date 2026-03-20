#!/usr/bin/env bash
# OSM data re-import script for cron
# Runs the osm2pgsql import container against the host's PostGIS (systemd)
#
# Usage: Add to crontab, e.g. weekly on Sunday at 3am:
#   0 3 * * 0 /path/to/osm-import/cron-import.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/import-$(date '+%Y%m%d-%H%M%S').log"

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"; }

log "Starting OSM import..."

cd "$SCRIPT_DIR"

# Ensure PostGIS is running
if ! systemctl is-active --quiet postgresql; then
    log "ERROR: PostgreSQL is not running. Aborting."
    exit 1
fi

docker compose up --build osm2pgsql 2>&1 | tee -a "$LOG_FILE"
EXIT_CODE=${PIPESTATUS[0]}

if [ $EXIT_CODE -eq 0 ]; then
    log "Import completed successfully."
else
    log "Import FAILED with exit code $EXIT_CODE."
    exit $EXIT_CODE
fi

# Clean up logs older than 30 days
find "$LOG_DIR" -name "import-*.log" -mtime +30 -delete
