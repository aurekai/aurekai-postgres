#!/usr/bin/env bash
set -euo pipefail

DATABASE_URL="${1:-${DATABASE_URL:-}}"
if [ -z "$DATABASE_URL" ]; then
    echo "DATABASE_URL not provided. Pass as first arg or export DATABASE_URL." >&2
    exit 1
fi

psql_exec() {
    psql "$DATABASE_URL" -v ON_ERROR_STOP=1 "$@"
}
