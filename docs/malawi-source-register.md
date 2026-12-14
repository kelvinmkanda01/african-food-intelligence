# Malawi source register — research snapshot

Research date: 2026-12-14

This register records what has been verified, not assumptions about full national coverage.

## Candidate A — FEWS NET Data Warehouse (direct market-price source)

- API base: https://fdw.fews.net/api
- Market-price endpoint: `marketpricefacts`
- Public requests may return public data without authentication; authenticated requests may expose additional data according to permissions.
- Country filter: `country_code` uses ISO 3166-1 alpha-2. Malawi is `MW`.
- Date filters: `start_date`, `end_date`.
- Product filters: `product`; price type filter supports Retail, Wholesale, Producer and other documented types.
- JSON pagination uses `page_size`, `offset` and a `next` URL.
- The API documentation recommends filtering and pagination; daily aggregation is available with `schedule=Daily`.
- Usage policies are exposed through the Data Usage Policy metadata; verify the specific Malawi source policy before redistributing records.

Documentation: https://help.fews.net/fde/v3/fews-net-api

**Implementation decision:** first adapter will retrieve public Malawi market-price pages and preserve the original JSON response. Do not assume Malawi coverage or record semantics until the live response and its metadata are inspected. Record the source policy and attribution before publishing.

## Candidate B — World Bank Real-Time Food Prices (modeled estimates)

Dataset: https://microdata.worldbank.org/index.php/catalog/6171

Verified Malawi metadata:
- 129 markets.
- Monthly series from 2007-01-01 to 2026-11-01 in the catalog version inspected on 2026-12-14.
- Updated weekly according to the dataset description.
- Combines direct price measurement and machine-learning estimation of missing price data; historical and current estimates may be revised.
- Coverage notes: Central Region, Southern Region, Northern Region and Market Average; selected Admin 2.
- Commodity tickers include beans, cassava, cassava_fao, groundnuts, maize and rice.
- Listed data coverage varies by commodity (for example maize 85.56%, groundnuts 19.55%).
- The dataset is published as open data and has a required citation.

Required citation:
Andrée, B. P. J. (2021). Monthly food price estimates by product and market (Version 2026-11-17). MWI_2021_RTFP_v02_M. World Bank Microdata Library. https://doi.org/10.48529/2ZH0-JF55

**Important classification:** keep this dataset clearly labeled as World Bank RTFP modeled estimates. Do not label every value as a directly observed market price. Preserve its model/source provenance and dataset version.

## Candidate C — Malawi National Statistical Office (official CPI context)

Official site: https://www.nsomalawi.mw/

The NSO publishes Consumer Price Index and food-inflation releases. These are useful official national inflation indicators, but they are not interchangeable with commodity-by-market price observations.

**Implementation decision:** use NSO CPI as a separate macroeconomic indicator series, not as market-level commodity prices.

## Candidate D — Reserve Bank of Malawi

Official inflation statistics: https://www.rbm.mw/Statistics/InflationRates/Home

RBM publishes overall and food CPI/inflation series. Treat these as official macroeconomic context and retain their distinct definitions and source attribution.

## Next verification tasks

1. Query FEWS NET Malawi market-price API with a small page size and inspect actual field names, returned count, date coverage and price types.
2. Inspect source-document/data-usage-policy metadata for the returned Malawi series.
3. Inspect the World Bank API schema and country-specific bulk download before implementing its parser.
4. Confirm update cadence from observed source metadata; do not assume the daily factory check means daily data publication.
5. Record a sample payload and parser tests before loading observations into the canonical price table.
