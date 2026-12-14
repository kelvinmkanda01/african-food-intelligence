BEGIN;

INSERT INTO reference.commodity (canonical_code, canonical_name, commodity_group) VALUES
    ('maize', 'Maize', 'cereal'),
    ('rice', 'Rice', 'cereal'),
    ('beans', 'Beans', 'legume'),
    ('cassava', 'Cassava', 'root_tuber'),
    ('groundnuts', 'Groundnuts', 'legume'),
    ('sorghum', 'Sorghum', 'cereal')
ON CONFLICT (canonical_code) DO NOTHING;

INSERT INTO reference.data_source
    (source_code, source_name, source_url, licence_notes, attribution_requirements)
VALUES
    (
        'fews_net_market_prices',
        'FEWS NET Data Warehouse — Market Prices',
        'https://fdw.fews.net/api/marketpricefacts/',
        'Verify the returned series and source-document datausagepolicy before reuse or redistribution.',
        'Follow the applicable FEWS NET data usage policy and source attribution.'
    ),
    (
        'world_bank_rtfp',
        'World Bank Real-Time Food Prices — Malawi',
        'https://microdata.worldbank.org/index.php/catalog/6171',
        'World Bank Microdata Library dataset terms apply; check restricted-data notices and original provider rights.',
        'Cite Andrée, B. P. J. (2021), Monthly food price estimates by product and market, dataset version used.'
    ),
    (
        'malawi_nso_cpi',
        'Malawi National Statistical Office — Consumer Price Index',
        'https://www.nsomalawi.mw/',
        'Verify the applicable publication terms for each release.',
        'Attribute the Malawi National Statistical Office.'
    ),
    (
        'rbm_inflation',
        'Reserve Bank of Malawi — Inflation Statistics',
        'https://www.rbm.mw/Statistics/InflationRates/Home',
        'Verify the applicable publication terms for each series.',
        'Attribute the Reserve Bank of Malawi.'
    )
ON CONFLICT (source_code) DO NOTHING;

COMMIT;
