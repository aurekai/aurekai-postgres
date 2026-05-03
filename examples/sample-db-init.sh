#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR/.."
DB_URL="${DATABASE_URL:-postgresql://aurekai:aurekai@localhost:5432/aurekai}"

echo "Using DATABASE_URL=$DB_URL"
bash "$REPO_ROOT/scripts/init-db.sh" "$DB_URL"

python3 - <<PYEOF
import json
import os
import psycopg

db_url = os.environ.get("DATABASE_URL", "postgresql://aurekai:aurekai@localhost:5432/aurekai")
manifest = json.load(open("$REPO_ROOT/examples/sample-aurekai.manifest.json", "r", encoding="utf-8"))
with psycopg.connect(db_url, autocommit=True) as conn:
    with conn.cursor() as cur:
        cur.execute(
            """
            INSERT INTO manifests (schema_version, name, version, operator_count, runtime_ref, helm_chart_ver, pypi_ver, npm_ver, jsr_ver, raw_json)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb)
            ON CONFLICT (name, version) DO NOTHING
            """,
            (
                manifest["schema_version"],
                manifest["name"],
                manifest["version"],
                manifest["operator_count"],
                manifest["runtime_ref"],
                manifest["helm_chart_ver"],
                manifest["pypi_ver"],
                manifest["npm_ver"],
                manifest["jsr_ver"],
                json.dumps(manifest),
            ),
        )
        cur.execute("INSERT INTO sae_dictionaries (artifact_name, artifact_ext, operator_id, layer_index, feature_count, size_bytes, sha256) VALUES (%s,%s,%s,%s,%s,%s,%s)",
            ("layer-0-features.aksae", ".aksae", "akai_sae_encode", 0, 512, 4096, "abc123def456abc123def456abc123def456abc123def456abc123def456abc123"))
        cur.execute("INSERT INTO proof_bundles (recipe_name, status, operator_id, proof_json) VALUES (%s,%s,%s,%s::jsonb)",
            ("bench.recipe.json", "ok", "akai_run_operator", json.dumps({"status": "ok", "proof": "generated"})))
        cur.execute("INSERT INTO model_memory (artifact_name, artifact_ext, size_bytes, sha256) VALUES (%s,%s,%s,%s)",
            ("demo.akmodel", ".akmodel", 1024, "deadbeef"))
PYEOF

bash "$REPO_ROOT/scripts/semantic-cache-bench.sh" "$DB_URL" 100
bash "$REPO_ROOT/scripts/release-gate.sh" "$DB_URL"
