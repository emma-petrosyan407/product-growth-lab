# Product Growth & Experimentation Lab

Portfolio project | v0.1.0 | Day 1 — design and source discovery

A reproducible e-commerce analytics and experimentation platform. This is a starter repository, not a finished analytical system. No business outcomes have been calculated yet.

## Quick start (macOS / Linux)

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-dev.txt
python scripts/check_setup.py
python -m pytest -q
```

Python 3.11+ recommended. The Day 1 checker uses only the standard library. The tests validate the starter files, not real data or a live database.

## Data sources

- GA4 sample ecommerce: https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset (2020-11-01 to 2021-01-31; obfuscated data).
- Hillstrom email experiment: https://blog.minethatdata.com/2008/03/minethatdata-e-mail-analytics-and-data.html (2008; 64,000 customers as reported by the source).

These datasets are unrelated and must not be joined. Raw data and credentials are excluded from Git. Follow the source terms before redistributing data.

## Day 1 source check

Open https://console.cloud.google.com/bigquery, select a query project (BigQuery Sandbox if available) and use GoogleSQL. Open `sql/bigquery/01_source_probe.sql`, run a dry run / inspect the estimated bytes before executing. No paid billing configuration is required for the local scaffold. Cloud access is not tested yet.

## Roadmap

See `docs/project_spec.md`, `docs/data_model.md`, `docs/metric_dictionary.md` and `docs/day01.md`. Planned functionality is not implemented unless explicitly marked complete.
