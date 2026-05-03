#!/usr/bin/env bash
# Usage: bash scripts/manifest-verify.sh <database_url> <name> <version>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"
NAME="${2:?manifest name required}"
VERSION="${3:?manifest version required}"

count=$(psql_exec -t -A -c "SELECT count(*) FROM manifests WHERE name='$NAME' AND version='$VERSION' AND schema_version='aurekai.deploy.v1';")
if [ "$count" -lt 1 ]; then
    echo "[manifest-verify] FAIL: manifest not found" >&2
    exit 1
fi

psql_exec -P pager=off -c "SELECT id, name, version, schema_version, operator_count, created_at FROM manifests WHERE name='$NAME' AND version='$VERSION';"
echo "[manifest-verify] PASS"
