# Scripts Reference

Each script accepts `DATABASE_URL` as first positional arg, or via environment variable.

1. `scripts/init-db.sh`: apply all schema files
2. `scripts/doctor-deep.sh`: verify connectivity, required tables, row counts, optional `akai doctor --deep`
3. `scripts/manifest-verify.sh`: ensure specific manifest exists
4. `scripts/model-memory-pack.sh`: insert binary artifact into `model_memory`
5. `scripts/sae-audit.sh`: summarize SAE records and checksum health
6. `scripts/semantic-cache-bench.sh`: benchmark cache write/read operations
7. `scripts/proof-bundle-export.sh`: export `proof_bundles` rows to JSON
8. `scripts/release-gate.sh`: enforce release readiness checks
