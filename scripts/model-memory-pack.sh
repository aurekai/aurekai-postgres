#!/usr/bin/env bash
# Usage: bash scripts/model-memory-pack.sh <database_url> <artifact_path> [operator_id]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"
ARTIFACT="${2:?artifact path required}"
OPERATOR_ID="${3:-}"

if [ ! -f "$ARTIFACT" ]; then
    echo "[model-memory-pack] Artifact not found: $ARTIFACT" >&2
    exit 1
fi

EXT=".${ARTIFACT##*.}"
case "$EXT" in
    .akmodel|.bfmodel|.akfpqx|.bffpqx) ;;
    *) echo "[model-memory-pack] Unsupported extension: $EXT" >&2; exit 1 ;;
esac

NAME=$(basename "$ARTIFACT")
SIZE=$(wc -c < "$ARTIFACT" | tr -d ' ')
SHA=$(shasum -a 256 "$ARTIFACT" | awk '{print $1}')
ESC_PATH=$(printf "%s" "$ARTIFACT" | sed "s/'/''/g")
ESC_NAME=$(printf "%s" "$NAME" | sed "s/'/''/g")
ESC_OP=$(printf "%s" "$OPERATOR_ID" | sed "s/'/''/g")

if [ -n "$OPERATOR_ID" ]; then
    OPVAL="'$ESC_OP'"
else
    OPVAL="NULL"
fi

psql_exec -c "INSERT INTO model_memory (artifact_name, artifact_ext, operator_id, size_bytes, sha256, payload) VALUES ('$ESC_NAME', '$EXT', $OPVAL, $SIZE, '$SHA', pg_read_binary_file('$ESC_PATH'));"

echo "[model-memory-pack] Inserted $NAME"
