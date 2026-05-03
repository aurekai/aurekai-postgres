# Schema Reference

## Tables

1. `model_memory`: metadata + optional payload for `.akmodel`, `.bfmodel`, `.akfpqx`, `.bffpqx`
2. `sae_dictionaries`: metadata + optional payload for `.aksae`, `.bfsae`
3. `semantic_cache`: key/value cache with optional embedding byte payload
4. `manifests`: release manifests (`aurekai.deploy.v1`) with JSONB raw payload
5. `proof_bundles`: proof outputs and status for recipe runs

## Postgres Types Used

1. `BYTEA` for binary artifacts and embeddings
2. `JSONB` for metadata/raw payload and proof records
3. `TIMESTAMPTZ` for UTC event timestamps

## Indexing Strategy

1. B-tree indexes on high-cardinality lookup fields (`artifact_name`, `operator_id`, `version`, `status`)
2. GIN indexes on JSONB columns for fast metadata and payload filtering
3. Unique constraint on `manifests(name, version)`
