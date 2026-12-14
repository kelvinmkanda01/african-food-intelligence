# Malawi Station 01 — implementation plan

## Objective
Deliver a repeatable Malawi pipeline. Malawi is not complete merely because it appears in a dropdown: at least one permitted real dataset must be acquired, validated, stored, tested and exposed through curated views.

## Work package 1 — Source due diligence
For FEWS NET, FAO FPMA, Malawi NSO and other official sources, record the exact dataset or endpoint, geographic and market coverage, commodities, historical depth, frequency, field definitions, units, publication behaviour, access method, rate limits, authentication, licence, attribution and known limitations. Inspect a real endpoint and representative response before implementing an adapter.

## Work package 2 — Geography
Register Malawi as MWI / MW. Add administrative areas only from authoritative documented sources. Add markets only when supported by provider or official records. Retain the source's actual geographic precision.

## Work package 3 — Commodity and unit dictionary
Candidate commodities: maize, rice, beans, cassava, groundnuts and sorghum. Confirm provider availability and product definitions before enabling each. Preserve provider-specific names and only apply unambiguous unit conversions.

## Work package 4 — First ingestion
Implement one provider adapter at a time. Save unmodified payloads to raw; record retrieval time and provider record ID; normalize to staging; validate; quarantine invalid records with reasons; idempotently upsert accepted observations.

## Work package 5 — Analytics
Produce latest reported price by commodity and market; monthly and annual movement where history supports it; comparable market comparisons; documented volatility; anomaly flags for review. Defer forecasting until coverage, frequency, history and out-of-sample evaluation support it.

## Acceptance criteria
- [ ] Malawi is in the country registry.
- [ ] Source due diligence is documented.
- [ ] At least one permitted real dataset is acquired.
- [ ] Original payloads are preserved.
- [ ] Validation has automated tests.
- [ ] Repeated ingestion creates no duplicates.
- [ ] Failed runs preserve last known good data.
- [ ] Curated SQL views are reproducible.
- [ ] Source, observation date, currency, unit and status are visible.
- [ ] Power BI has read-only access to curated views.
- [ ] Web API exposes the same data without browser database credentials.
- [ ] Logs distinguish success, no-change, quarantine and failure.

## Non-goals
No fabricated prices, unsupported claims of full market coverage, invented district precision, automatic food-security intervention claims, or forecasting before data sufficiency and backtesting.
