#!/usr/bin/env bash
set -euo pipefail

PBF_URL="${PBF_URL:-https://download.geofabrik.de/europe/germany-latest.osm.pbf}"
PBF_FILE="/data/$(basename "$PBF_URL")"
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-osm}"
PGPASSWORD="${PGPASSWORD:-osm}"
PGDATABASE="${PGDATABASE:-osm}"

export PGPASSWORD

# Wait for PostGIS to be ready
echo "Waiting for PostGIS..."
until pg_isready -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE"; do
    sleep 2
done
echo "PostGIS is ready."

# Download PBF (only if remote is newer than local copy)
echo "Downloading PBF from $PBF_URL..."
curl -L -z "$PBF_FILE" -o "$PBF_FILE" "$PBF_URL"
echo "Download complete."

# Run osm2pgsql with flex output
echo "Starting osm2pgsql import..."
osm2pgsql \
    --create \
    --output=flex \
    --style=/config/osm2pgsql-flex.lua \
    --host="$PGHOST" \
    --port="$PGPORT" \
    --user="$PGUSER" \
    --database="$PGDATABASE" \
    --slim \
    --cache="${OSM2PGSQL_CACHE:-4096}" \
    --number-processes="${OSM2PGSQL_PROCS:-4}" \
    --log-progress=true \
    "$PBF_FILE"

echo "osm2pgsql import complete."

# Run post-import SQL
echo "Running post-import SQL (indexes, view)..."
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" \
    -f /config/post-import.sql

echo "Import finished successfully."
