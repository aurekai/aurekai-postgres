#!/usr/bin/env bash
set -euo pipefail

DB_URL="${1:-${DATABASE_URL:-}}"
if [ -z "$DB_URL" ]; then
    echo "Usage: bash tests/validate-schemas.sh <database_url>" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR/.."

bash "$REPO_ROOT/scripts/init-db.sh" "$DB_URL"

for tbl in model_memory sae_dictionaries semantic_cache manifests proof_bundles; do
    count=$(psql "$DB_URL" -t -A -c "SELECT count(*) FROM pg_tables WHERE schemaname='public' AND tablename='$tbl';")
    if [ "$count" != "1" ]; then
        echo "[validate-schemas] FAIL missing $tbl" >&2
        exit 1
    fi
    echo "[validate-schemas] OK $tbl"
done

echo "[validate-schemas] PASS"
