# Technical architecture

## Purpose
Acquire food-market and food-security data, validate it, retain source and curated records, compute transparent indicators, and serve a web platform and Power BI.

## Logical flow
External providers → source adapters → immutable raw landing → staging and validation → curated PostgreSQL core → analytics views → web application and Power BI.

## PostgreSQL schemas
- `reference`: countries, administrative areas, markets, commodities, units, currencies and providers.
- `raw`: source payloads as received.
- `staging`: normalized records awaiting acceptance.
- `core`: validated canonical observations.
- `analytics`: curated views and derived indicators.
- `operations`: ingestion runs, validation results and operational events.

## Design rules
**Source preservation:** retain provider, source identifier, retrieval timestamp and original payload. Never overwrite source values during transformation.

**Idempotency:** use provider record IDs where available. If absent, define and test a deterministic natural key before ingestion.

**Price semantics:** preserve commodity, actual reported geographic level, observation period, price type, original numeric value, currency, unit, provenance and observation status. Compare only compatible products, units, currencies and periods.

**Geography:** register all 54 African UN member states. Keep the Sahrawi Arab Democratic Republic separately identified as an AU member with disputed international status. Never infer district precision from national or regional observations.

**Daily checks:** use provider update metadata where available; fetch only new or changed records. No-change is a valid run outcome.

**Failure handling:** quarantine invalid records with actionable reasons; preserve last known good data; retry transient failures with bounded backoff; never log secrets.

## Presentation access
Both web and Power BI read curated analytics views. Power BI receives read-only access. The browser never receives database credentials; web access goes through a server-side API.

## Deployment checks
Verify Neon free-tier terms and limits at setup; Power BI network connectivity; provider licences and redistribution rights; independent backups; and scheduler execution limits.
