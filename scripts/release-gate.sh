#!/usr/bin/env bash
# Usage: bash scripts/release-gate.sh <database_url>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"

fail=0
for tbl in model_memory sae_dictionaries semantic_cache manifests proof_bundles; do
    count=$(psql_exec -t -A -c "SELECT count(*) FROM $tbl;")
    if [ "$count" -gt 0 ]; then
        echo "[release-gate] PASS $tbl: $count row(s)"
    else
        echo "[release-gate] FAIL $tbl is empty" >&2
        fail=1
    fi
done

bad_manifest=$(psql_exec -t -A -c "SELECT count(*) FROM manifests WHERE schema_version != 'aurekai.deploy.v1';")
if [ "$bad_manifest" -gt 0 ]; then
    echo "[release-gate] FAIL manifests with non-standard schema_version: $bad_manifest" >&2
    fail=1
fi

failed_proof=$(psql_exec -t -A -c "SELECT count(*) FROM proof_bundles WHERE status = 'fail';")
if [ "$failed_proof" -gt 0 ]; then
    echo "[release-gate] FAIL proof bundles in failed state: $failed_proof" >&2
    fail=1
fi

if [ "$fail" -ne 0 ]; then
    echo "[release-gate] FAIL" >&2
    exit 1
fi

echo "[release-gate] PASS"
