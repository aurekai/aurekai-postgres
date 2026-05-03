-- aurekai-postgres: manifests table

CREATE TABLE IF NOT EXISTS manifests (
    id              BIGSERIAL PRIMARY KEY,
    schema_version  TEXT NOT NULL DEFAULT 'aurekai.deploy.v1',
    name            TEXT NOT NULL,
    version         TEXT NOT NULL,
    operator_count  INTEGER,
    runtime_ref     TEXT,
    helm_chart_ver  TEXT,
    pypi_ver        TEXT,
    npm_ver         TEXT,
    jsr_ver         TEXT,
    raw_json        JSONB NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (name, version)
);

CREATE INDEX IF NOT EXISTS idx_manifests_schema_version ON manifests (schema_version);
CREATE INDEX IF NOT EXISTS idx_manifests_raw_json_gin ON manifests USING GIN (raw_json);
