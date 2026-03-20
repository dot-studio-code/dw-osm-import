FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    osm2pgsql curl postgresql-client ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /data
COPY osm2pgsql-flex.lua post-import.sql import.sh /config/
RUN chmod +x /config/import.sh

ENTRYPOINT ["/config/import.sh"]
