-- aurekai-postgres: semantic_cache table

CREATE TABLE IF NOT EXISTS semantic_cache (
    id           BIGSERIAL PRIMARY KEY,
    cache_key    TEXT NOT NULL UNIQUE,
    embedding    BYTEA,
    value        TEXT NOT NULL,
    hit_count    BIGINT NOT NULL DEFAULT 0,
    version      TEXT NOT NULL DEFAULT '0.8.0-alpha.4',
    expires_at   TIMESTAMPTZ,
    metadata     JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_semantic_cache_expires_at ON semantic_cache (expires_at);
CREATE INDEX IF NOT EXISTS idx_semantic_cache_metadata_gin ON semantic_cache USING GIN (metadata);
