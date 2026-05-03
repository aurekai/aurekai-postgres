#!/usr/bin/env bash
set -euo pipefail

DB_URL="${1:-${DATABASE_URL:-}}"
if [ -z "$DB_URL" ]; then
    echo "Usage: bash tests/validate-scripts.sh <database_url>" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR/.."
export DATABASE_URL="$DB_URL"

bash "$REPO_ROOT/scripts/init-db.sh" "$DB_URL"

python3 - <<PYEOF
import json
import os
import psycopg

db_url = os.environ["DATABASE_URL"]
with psycopg.connect(db_url, autocommit=True) as conn:
    with conn.cursor() as cur:
        manifest = {
            "schema_version": "aurekai.deploy.v1",
            "name": "aurekai",
            "version": "0.8.0-alpha.4",
            "operator_count": 89,
        }
        cur.execute(
            "INSERT INTO manifests (schema_version, name, version, operator_count, raw_json) VALUES (%s,%s,%s,%s,%s::jsonb) ON CONFLICT (name,version) DO NOTHING",
            (manifest["schema_version"], manifest["name"], manifest["version"], manifest["operator_count"], json.dumps(manifest)),
        )
        cur.execute(
            "INSERT INTO sae_dictionaries (artifact_name, artifact_ext, layer_index, size_bytes, sha256) VALUES (%s,%s,%s,%s,%s)",
            ("test.aksae", ".aksae", 0, 1024, "deadbeef"),
        )
        cur.execute(
            "INSERT INTO proof_bundles (recipe_name, status, version, schema_version, proof_json) VALUES (%s,%s,%s,%s,%s::jsonb)",
            ("test.recipe.json", "ok", "0.8.0-alpha.4", "aurekai.deploy.v1", json.dumps({"status": "ok"})),
        )
        cur.execute(
            "INSERT INTO model_memory (artifact_name, artifact_ext, size_bytes, sha256) VALUES (%s,%s,%s,%s)",
            ("smoke.akmodel", ".akmodel", 1024, "bead"),
        )
PYEOF

bash "$REPO_ROOT/scripts/manifest-verify.sh" "$DB_URL" aurekai 0.8.0-alpha.4
bash "$REPO_ROOT/scripts/sae-audit.sh" "$DB_URL"
bash "$REPO_ROOT/scripts/semantic-cache-bench.sh" "$DB_URL" 50
bash "$REPO_ROOT/scripts/proof-bundle-export.sh" "$DB_URL" /tmp/aurekai-postgres-out
bash "$REPO_ROOT/scripts/release-gate.sh" "$DB_URL"

test -f /tmp/aurekai-postgres-out/proof-bundle.json

echo "[validate-scripts] PASS"
