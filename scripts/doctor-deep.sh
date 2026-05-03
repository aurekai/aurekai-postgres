#!/usr/bin/env bash
# Usage: bash scripts/doctor-deep.sh <database_url>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"

echo "[doctor-deep] Checking Postgres connectivity"
psql_exec -t -A -c "SELECT 'ok'" | grep -q ok

echo "[doctor-deep] Checking required tables"
for tbl in model_memory sae_dictionaries semantic_cache manifests proof_bundles; do
    count=$(psql_exec -t -A -c "SELECT count(*) FROM pg_tables WHERE schemaname='public' AND tablename='$tbl';")
    if [ "$count" != "1" ]; then
        echo "[doctor-deep] Missing table: $tbl" >&2
        exit 1
    fi
    rows=$(psql_exec -t -A -c "SELECT count(*) FROM $tbl;")
    echo "  $tbl: $rows rows"
done

if command -v akai >/dev/null 2>&1; then
    echo "[doctor-deep] Running akai doctor --deep"
    akai doctor --deep
else
    echo "[doctor-deep] akai not installed; skipping akai doctor --deep"
fi

echo "[doctor-deep] PASS"
