# Quickstart

## 1) Start PostgreSQL

Use Docker for local development:

```bash
docker compose -f examples/docker-compose.postgres.yaml up -d
```

## 2) Set DATABASE_URL

```bash
export DATABASE_URL=postgresql://aurekai:aurekai@localhost:5432/aurekai
```

## 3) Install Python dependency for benchmark scripts

```bash
python3 -m pip install -r requirements.txt
```

## 4) Initialize schema

```bash
bash scripts/init-db.sh "$DATABASE_URL"
```

## 5) Run diagnostics

```bash
bash scripts/doctor-deep.sh "$DATABASE_URL"
```

## 6) Run full validation

```bash
bash tests/validate-schemas.sh "$DATABASE_URL"
bash tests/validate-scripts.sh "$DATABASE_URL"
```
