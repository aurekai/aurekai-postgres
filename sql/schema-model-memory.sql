-- aurekai-postgres: model_memory table

CREATE TABLE IF NOT EXISTS model_memory (
    id             BIGSERIAL PRIMARY KEY,
    artifact_name  TEXT NOT NULL,
    artifact_ext   TEXT NOT NULL CHECK (artifact_ext IN ('.akmodel', '.bfmodel', '.akfpqx', '.bffpqx')),
    operator_id    TEXT,
    version        TEXT NOT NULL DEFAULT '0.8.0-alpha.4',
    schema_version TEXT NOT NULL DEFAULT 'aurekai.deploy.v1',
    size_bytes     BIGINT,
    sha256         TEXT,
    payload        BYTEA,
    metadata       JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_model_memory_artifact_name ON model_memory (artifact_name);
CREATE INDEX IF NOT EXISTS idx_model_memory_operator_id ON model_memory (operator_id);
CREATE INDEX IF NOT EXISTS idx_model_memory_version ON model_memory (version);
CREATE INDEX IF NOT EXISTS idx_model_memory_metadata_gin ON model_memory USING GIN (metadata);
