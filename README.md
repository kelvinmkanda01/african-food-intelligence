# African Food Intelligence

Africa-first food-price and market intelligence data platform. Malawi is the first production country; the architecture is designed for continental expansion.

## Status

**Foundation stage.** This repository is not yet connected to a live PostgreSQL database or external data provider.

Data integrity principles:
- Countries exist in the registry independently of data availability.
- Missing observations are never represented as zero.
- Observed, estimated, imputed and forecast values remain distinguishable.
- Original source records and provenance are preserved.
- Provider failures must not erase previously validated data.

## Locked architecture

- PostgreSQL is the system of record.
- Neon is the managed PostgreSQL host for the initial environment.
- Python handles ingestion, validation and analytics using psycopg.
- The web platform and Power BI consume curated PostgreSQL views.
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

Requires Python 3.11+ and PostgreSQL connectivity.

```bash
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -e ".[dev]"
```

Run `neon init` in this repository to link the Neon project. The CLI writes `.env` when it already exists, otherwise `.env.local`. The application reads the same file. Never commit either file.

Verify the live database connection:

```bash
python -m afi.database
```

Apply migrations in numeric order using the Neon-provided connection string:

```bash
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f database/migrations/001_initial_foundation.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f database/migrations/002_seed_african_country_registry.sql
psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f database/migrations/003_seed_initial_commodities_and_sources.sql
```

On Windows PowerShell, use `$env:DATABASE_URL` in place of `$DATABASE_URL`.

Run tests with `pytest -q` and lint with `ruff check .`.

No real food-price observations are bundled. The country registry is reference data, not evidence that every country has a working data feed.

## Engineering standard

See [Engineering Rules](docs/engineering-rules.md). Changes must be small, tested, understandable and safe to maintain.
