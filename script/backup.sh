#!/bin/sh
set -eu

BACKUP_DIR=/var/backups/ops-api
STAMP=$(date +%Y%m%d_%H%M%S)
DUMP_FILE="$BACKUP_DIR/db_$STAMP.sql"

mkdir -p "$BACKUP_DIR"

docker exec pgsql sh -lc 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' > "$DUMP_FILE"

restic backup "$DUMP_FILE" --tag postgres --tag ops-api

restic forget --prune --keep-daily 7 --keep-weekly 4 --keep-monthly 6