#!/usr/bin/env bash
# Usage: bash scripts/semantic-cache-bench.sh <database_url> [iterations]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh" "${1:-}"
ITERATIONS="${2:-1000}"

echo "[semantic-cache-bench] Running benchmark for $ITERATIONS iterations"
python3 - <<PYEOF
import hashlib
import os
import random
import string
import time
import psycopg

db_url = os.environ.get("DATABASE_URL") or "$DATABASE_URL"
iterations = int("$ITERATIONS")

with psycopg.connect(db_url, autocommit=True) as conn:
    with conn.cursor() as cur:
        t0 = time.perf_counter()
        for i in range(iterations):
            key = hashlib.sha256(f"bench-key-{i}".encode()).hexdigest()
            val = ''.join(random.choices(string.ascii_lowercase, k=64))
            cur.execute(
                """
                INSERT INTO semantic_cache (cache_key, value, version)
                VALUES (%s, %s, %s)
                ON CONFLICT (cache_key)
                DO UPDATE SET value = EXCLUDED.value, updated_at = NOW()
                """,
                (key, val, "0.8.0-alpha.4"),
            )
        t1 = time.perf_counter()

        t2 = time.perf_counter()
        hits = 0
        for i in range(iterations):
            key = hashlib.sha256(f"bench-key-{i}".encode()).hexdigest()
            cur.execute("SELECT value FROM semantic_cache WHERE cache_key=%s", (key,))
            if cur.fetchone():
                hits += 1
        t3 = time.perf_counter()

write_ms = (t1 - t0) * 1000
read_ms = (t3 - t2) * 1000
print(f"[semantic-cache-bench] Writes: {iterations} in {write_ms:.1f}ms ({iterations/write_ms*1000:.0f} ops/s)")
print(f"[semantic-cache-bench] Reads:  {hits}/{iterations} in {read_ms:.1f}ms ({iterations/read_ms*1000:.0f} ops/s)")
print("[semantic-cache-bench] PASS")
PYEOF
