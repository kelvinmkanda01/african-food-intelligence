# African Food Intelligence

Africa-first food-price and market intelligence data platform. Malawi is the first production country; the architecture is designed for continental expansion.

## Status

**Foundation stage.** This repository is being established. It is not yet connected to a live PostgreSQL database or external data provider.

Data integrity principles:
- Countries exist in the registry independently of data availability.
- Missing observations are never represented as zero.
- Observed, estimated, imputed and forecast values remain distinguishable.
- Original source records and provenance are preserved.
- Provider failures must not erase previously validated data.

## Locked architecture

- PostgreSQL is the system of record.
- Neon is the proposed initial managed PostgreSQL host, subject to account setup and free-tier verification.
- Python handles ingestion, validation and analytics.
- The web application and Power BI consume curated PostgreSQL views.
- Sources are checked daily; only new or changed data is processed.
- External providers are isolated behind source adapters.

## Repository layout

```text
docs/                 Architecture, engineering rules, Malawi station plan
data/reference/       Country and other reference data
database/migrations/  Versioned PostgreSQL migrations
src/afi/              Python application and provider boundaries
tests/                Automated tests
```

## Local setup

Requires Python 3.11+ and PostgreSQL 16+.

```bash
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -e ".[dev]"
cp .env.example .env
```

Set `DATABASE_URL` in `.env`. Apply migrations in numeric order with:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f database/migrations/001_initial_foundation.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f database/migrations/002_seed_african_country_registry.sql
```

Run tests with `pytest`.

No real food-price observations are bundled. The country registry is reference data, not evidence that every country has a working data feed.

## Engineering standard

See [Engineering Rules](docs/engineering-rules.md). Changes must be small, tested, understandable and safe to maintain.
