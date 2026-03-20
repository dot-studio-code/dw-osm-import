# OSM Import

Imports OpenStreetMap data into PostGIS using osm2pgsql (flex output), all tags are kept as JSONB. Creates GIN/GIST indexes and a unified view combining nodes, ways, and relations.

## Prerequisites

- Docker
- PostGIS running on the host (e.g. via systemd)

## Usage

```bash
# one-off import
docker compose up --build

# with custom PBF
PBF_URL=https://download.geofabrik.de/europe/germany/berlin-latest.osm.pbf docker compose up --build
```

## Cron

```bash
# weekly re-import, Sunday 3am
0 3 * * 0 /path/to/osm-import/cron-import.sh
```

Logs are written to `logs/import-YYYYMMDD-HHMMSS.log` and auto-cleaned after 30 days.

## Configuration

All configurable via environment variables or a `.env` file:

| Variable | Default | Description |
|---|---|---|
| `PBF_URL` | `...germany-latest.osm.pbf` | Geofabrik PBF download URL |
| `PGHOST` | `localhost` | PostgreSQL host |
| `PGPORT` | `5432` | PostgreSQL port |
| `PGUSER` | `osm` | PostgreSQL user |
| `PGPASSWORD` | `osm` | PostgreSQL password |
| `PGDATABASE` | `osm` | PostgreSQL database |

## What it creates

**Tables:** `nodes`, `ways`, `relations` — each with `tags` (JSONB) and `geom` (geometry) columns.

**Indexes:**
- GIN on `tags` (for `@>` containment queries)
- GIST on `geom` (for spatial queries)

**View:** `public.germany` — union of all three tables with a `primitive_type` column (`node`, `way`, `relation`).
