#!/usr/bin/env bash
# Usage: bash scripts/sae-audit.sh <database_url>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"

echo "[sae-audit] Totals by extension"
psql_exec -P pager=off -c "SELECT artifact_ext, count(*) AS count, coalesce(sum(size_bytes),0) AS total_bytes FROM sae_dictionaries GROUP BY artifact_ext ORDER BY artifact_ext;"

echo "[sae-audit] Totals by operator"
psql_exec -P pager=off -c "SELECT coalesce(operator_id,'<null>') AS operator_id, count(*) AS count FROM sae_dictionaries GROUP BY operator_id ORDER BY count DESC;"

nullsha=$(psql_exec -t -A -c "SELECT count(*) FROM sae_dictionaries WHERE sha256 IS NULL;")
if [ "$nullsha" -gt 0 ]; then
    echo "[sae-audit] WARNING: $nullsha row(s) missing sha256" >&2
fi

echo "[sae-audit] PASS"
