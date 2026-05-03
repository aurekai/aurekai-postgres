#!/usr/bin/env bash
# Usage: bash scripts/init-db.sh <database_url>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"

echo "[init-db] Applying schemas to $DATABASE_URL"
for schema in \
    schema-model-memory.sql \
    schema-sae.sql \
    schema-semantic-cache.sql \
    schema-manifests.sql \
    schema-proof-bundles.sql; do
    echo "  Applying $schema"
    psql_exec -f "$SCRIPT_DIR/../sql/$schema" >/dev/null
done

echo "[init-db] Tables:"
psql_exec -t -A -c "SELECT tablename FROM pg_tables WHERE schemaname='public' ORDER BY tablename;"
