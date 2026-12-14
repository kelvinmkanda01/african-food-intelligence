BEGIN;

CREATE SCHEMA IF NOT EXISTS reference;
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS core;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS operations;

CREATE TABLE reference.country (
    country_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    iso2 CHAR(2) UNIQUE,
    iso3 CHAR(3) NOT NULL UNIQUE,
    name TEXT NOT NULL,
    membership TEXT NOT NULL CHECK (membership IN ('UN_MEMBER', 'AU_MEMBER_NON_UN')),
    recognition_note TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (iso3 = upper(iso3))
);

CREATE TABLE reference.currency (
    currency_code CHAR(3) PRIMARY KEY,
    currency_name TEXT NOT NULL
);

CREATE TABLE reference.unit (
    unit_code TEXT PRIMARY KEY,
    unit_name TEXT NOT NULL,
    dimension TEXT NOT NULL
);

CREATE TABLE reference.commodity (
    commodity_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    canonical_code TEXT NOT NULL UNIQUE,
    canonical_name TEXT NOT NULL,
    commodity_group TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE reference.data_source (
    source_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_code TEXT NOT NULL UNIQUE,
    source_name TEXT NOT NULL,
    source_url TEXT,
    licence_notes TEXT,
    attribution_requirements TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE reference.admin_area (
    admin_area_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id BIGINT NOT NULL REFERENCES reference.country(country_id),
    parent_admin_area_id BIGINT REFERENCES reference.admin_area(admin_area_id),
    source_area_code TEXT,
    name TEXT NOT NULL,
    admin_level SMALLINT NOT NULL CHECK (admin_level >= 0),
    UNIQUE (country_id, source_area_code)
);

CREATE TABLE reference.market (
    market_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id BIGINT NOT NULL REFERENCES reference.country(country_id),
    admin_area_id BIGINT REFERENCES reference.admin_area(admin_area_id),
    source_market_code TEXT,
    market_name TEXT NOT NULL,
    latitude NUMERIC(9,6),
    longitude NUMERIC(9,6),
    location_precision TEXT NOT NULL DEFAULT 'unknown',
    CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180),
    UNIQUE (country_id, source_market_code)
);

CREATE TABLE raw.source_record (
    raw_record_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id BIGINT NOT NULL REFERENCES reference.data_source(source_id),
    source_record_id TEXT,
    retrieved_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    source_updated_at TIMESTAMPTZ,
    payload JSONB NOT NULL,
    payload_sha256 CHAR(64) NOT NULL,
    processing_status TEXT NOT NULL DEFAULT 'RECEIVED'
        CHECK (processing_status IN ('RECEIVED', 'STAGED', 'ACCEPTED', 'QUARANTINED')),
    UNIQUE (source_id, source_record_id, payload_sha256)
);

CREATE TABLE staging.price_observation (
    staging_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    raw_record_id BIGINT NOT NULL REFERENCES raw.source_record(raw_record_id),
    country_iso3 CHAR(3) NOT NULL REFERENCES reference.country(iso3),
    commodity_code TEXT NOT NULL REFERENCES reference.commodity(canonical_code),
    market_id BIGINT REFERENCES reference.market(market_id),
    observation_date DATE NOT NULL,
    price_type TEXT NOT NULL,
    original_price NUMERIC(20,6) NOT NULL CHECK (original_price >= 0),
    original_currency CHAR(3) NOT NULL REFERENCES reference.currency(currency_code),
    original_unit TEXT NOT NULL REFERENCES reference.unit(unit_code),
    observation_status TEXT NOT NULL CHECK (
        observation_status IN ('OBSERVED', 'ESTIMATED', 'IMPUTED', 'FORECAST')
    ),
    validation_status TEXT NOT NULL DEFAULT 'PENDING'
        CHECK (validation_status IN ('PENDING', 'PASSED', 'QUARANTINED')),
    validation_messages JSONB NOT NULL DEFAULT '[]'::jsonb
);

CREATE TABLE core.market_price_observation (
    observation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id BIGINT NOT NULL REFERENCES reference.data_source(source_id),
    source_record_id TEXT NOT NULL,
    country_iso3 CHAR(3) NOT NULL REFERENCES reference.country(iso3),
    commodity_code TEXT NOT NULL REFERENCES reference.commodity(canonical_code),
    market_id BIGINT REFERENCES reference.market(market_id),
    observation_date DATE NOT NULL,
    price_type TEXT NOT NULL,
    original_price NUMERIC(20,6) NOT NULL CHECK (original_price >= 0),
    original_currency CHAR(3) NOT NULL REFERENCES reference.currency(currency_code),
    original_unit TEXT NOT NULL REFERENCES reference.unit(unit_code),
    observation_status TEXT NOT NULL CHECK (
        observation_status IN ('OBSERVED', 'ESTIMATED', 'IMPUTED', 'FORECAST')
    ),
    raw_record_id BIGINT NOT NULL REFERENCES raw.source_record(raw_record_id),
    accepted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (source_id, source_record_id)
);

CREATE INDEX idx_price_country_date
    ON core.market_price_observation (country_iso3, observation_date DESC);
CREATE INDEX idx_price_commodity_date
    ON core.market_price_observation (commodity_code, observation_date DESC);
CREATE INDEX idx_price_market_date
    ON core.market_price_observation (market_id, observation_date DESC);

CREATE TABLE operations.ingestion_run (
    ingestion_run_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_id BIGINT NOT NULL REFERENCES reference.data_source(source_id),
    country_iso3 CHAR(3) REFERENCES reference.country(iso3),
    started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at TIMESTAMPTZ,
    run_status TEXT NOT NULL CHECK (
        run_status IN ('RUNNING', 'SUCCESS', 'NO_CHANGE', 'PARTIAL', 'FAILED')
    ),
    records_fetched INTEGER NOT NULL DEFAULT 0 CHECK (records_fetched >= 0),
    records_accepted INTEGER NOT NULL DEFAULT 0 CHECK (records_accepted >= 0),
    records_quarantined INTEGER NOT NULL DEFAULT 0 CHECK (records_quarantined >= 0),
    error_code TEXT,
    error_message TEXT
);

CREATE TABLE operations.data_quality_check (
    quality_check_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ingestion_run_id BIGINT NOT NULL REFERENCES operations.ingestion_run(ingestion_run_id),
    raw_record_id BIGINT REFERENCES raw.source_record(raw_record_id),
    check_name TEXT NOT NULL,
    check_status TEXT NOT NULL CHECK (check_status IN ('PASS', 'WARN', 'FAIL')),
    message TEXT,
    checked_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE VIEW analytics.v_market_price_observations AS
SELECT
    o.observation_id, o.country_iso3, c.name AS country_name,
    o.commodity_code, co.canonical_name AS commodity_name,
    o.market_id, m.market_name, o.observation_date, o.price_type,
    o.original_price, o.original_currency, o.original_unit,
    o.observation_status, ds.source_code, ds.source_name, o.accepted_at
FROM core.market_price_observation AS o
JOIN reference.country AS c ON c.iso3 = o.country_iso3
JOIN reference.commodity AS co ON co.canonical_code = o.commodity_code
JOIN reference.data_source AS ds ON ds.source_id = o.source_id
LEFT JOIN reference.market AS m ON m.market_id = o.market_id;

COMMIT;
