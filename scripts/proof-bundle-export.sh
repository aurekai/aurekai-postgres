#!/usr/bin/env bash
# Usage: bash scripts/proof-bundle-export.sh <database_url> [output_dir]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"
OUT_DIR="${2:-out}"
mkdir -p "$OUT_DIR"
OUT_FILE="$OUT_DIR/proof-bundle.json"

echo "[proof-bundle-export] Exporting proof bundles to $OUT_FILE"

psql_exec -t -A -F $'\t' -c "SELECT id, recipe_name, status, coalesce(operator_id,''), version, schema_version, proof_json::text, exported_at::text FROM proof_bundles ORDER BY exported_at DESC" | \
python3 - "$OUT_FILE" <<'PYEOF'
import json
import sys

out_file = sys.argv[1]
rows = []
for line in sys.stdin:
    line = line.rstrip("\n")
    if not line:
        continue
    parts = line.split("\t")
    if len(parts) != 8:
        continue
    row = {
        "id": int(parts[0]),
        "recipe_name": parts[1],
        "status": parts[2],
        "operator_id": parts[3] or None,
        "version": parts[4],
        "schema_version": parts[5],
        "proof": json.loads(parts[6]),
        "exported_at": parts[7],
    }
    rows.append(row)

with open(out_file, "w", encoding="utf-8") as f:
    json.dump({"status": "ok", "count": len(rows), "bundles": rows}, f, indent=2)

print(f"[proof-bundle-export] Wrote {len(rows)} bundle(s)")
print("[proof-bundle-export] PASS")
PYEOF
