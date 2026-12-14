# Day 2 — Data Extraction & Quality Analysis

## Data sources

### Google Analytics 4
- Source: Google Merchandise Store public dataset
- Period: 2020-11-01 — 2021-01-31
- Observation days: 92
- Events: 4,295,584
- Unique user identifiers: 270,154
- Unique session keys: 360,129
- Event types: 17
- Purchase events: 5,692
- Purchase item rows: 16,003

### Hillstrom Email Marketing Experiment
- Customers: 64,000
- Features and outcomes: 12 columns
- Experimental groups: 3
- Missing values: 0
- Source: public dataset copy from W-Tran/uplift-modelling

## Data quality findings

- No missing calendar days.
- No NULL values in the checked core event fields.
- No duplicate events under the tested composite key.
- 883 purchase events with placeholder transaction IDs.
- 23 purchase events flagged for missing transaction IDs.
- 450 purchase events with zero revenue.
- 5,272 sessions without session_start.
- 105 sessions with multiple session_start events.
- 1,798 item rows without valid transaction IDs.
- 448 item rows missing all five core product fields.
- 230 known item rows without product categories.

## Technical implementation

- BigQuery SQL data profiling.
- Python-based API extraction using Google Colab.
- Daily batch extraction.
- Resumable extraction within the Colab runtime.
- Gzip-compressed CSV storage.
- Automated extraction validation.
- Local raw data validation.

## Data processing decisions

- Preserve raw data without modifications.
- Investigate repeated transaction identifiers.
- Flag missing and placeholder transaction IDs.
- Do not replace missing financial values with zero.
- Use metric-specific eligibility rules.
- Keep GA4 and Hillstrom datasets independent.

## Known limitations

Local BigQuery API requests returned HTTP 403.
The exact cause was not established.
Extraction succeeded using Google Colab.

The Hillstrom mirror passed structural checks,
but exact equivalence to the original was not established.

## Validation status

All three datasets passed local completeness checks.

## Next stage

Data transformation, PostgreSQL integration,
analytical data models and product metrics.
