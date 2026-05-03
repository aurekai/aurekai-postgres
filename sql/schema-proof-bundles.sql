-- aurekai-postgres: proof_bundles table

CREATE TABLE IF NOT EXISTS proof_bundles (
    id             BIGSERIAL PRIMARY KEY,
    recipe_name    TEXT NOT NULL,
    status         TEXT NOT NULL DEFAULT 'ok' CHECK (status IN ('ok', 'fail', 'partial')),
    operator_id    TEXT,
    version        TEXT NOT NULL DEFAULT '0.8.0-alpha.4',
    schema_version TEXT NOT NULL DEFAULT 'aurekai.deploy.v1',
    proof_json     JSONB NOT NULL,
    exported_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_proof_recipe_name ON proof_bundles (recipe_name);
CREATE INDEX IF NOT EXISTS idx_proof_status ON proof_bundles (status);
CREATE INDEX IF NOT EXISTS idx_proof_operator_id ON proof_bundles (operator_id);
CREATE INDEX IF NOT EXISTS idx_proof_json_gin ON proof_bundles USING GIN (proof_json);
