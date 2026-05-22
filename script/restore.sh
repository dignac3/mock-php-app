#!/bin/sh
set -eu

SNAPSHOT_ID="${1:-latest}"
TMP_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$TMP_DIR"
}

trap cleanup EXIT INT TERM

echo "[restore] Restoring snapshot ${SNAPSHOT_ID}"
restic restore "$SNAPSHOT_ID" --target "$TMP_DIR" >/dev/null

DUMP_FILE="$(find "$TMP_DIR" -type f -name 'db_*.sql' | sort | tail -n 1)"

if [ -z "$DUMP_FILE" ]; then
  echo "[restore] No SQL dump found in snapshot ${SNAPSHOT_ID}" >&2
  exit 1
fi

echo "[restore] Importing ${DUMP_FILE} into PostgreSQL"
cat "$DUMP_FILE" | docker exec -i pgsql sh -lc 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"'

echo "[restore] Done"