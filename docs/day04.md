# Day 04 — Product Metrics and Funnel Analysis

## Business objective

Identify conversion bottlenecks, acquisition
inefficiencies, revenue patterns and potential
growth opportunities for an e-commerce business.

## Dataset

- Period: 2020-11-01 to 2021-01-31
- Events: 4,295,584
- Unique user IDs: 270,154
- Sessions: 360,129
- Buyers: 3,692
- Adjusted orders: 4,436
- Adjusted revenue: $306,678

## Core product metrics

- Buyer conversion: 1.37%
- Average order value: $69.13
- ARPU: $1.14
- ARPPU: $83.07
- Purchase frequency: 1.202
- Revenue per session: $0.85

## Funnel analysis

Three complementary methodologies:

1. Event reach analysis
2. Full sequential session funnel
3. Checkout funnel

Full sequential funnel conversion: 0.53%.
Checkout funnel conversion: 29.63%.
Adjusted checkout conversion: 23.80%.

The largest relative drop-off in the full funnel
is between product view and cart addition: 80.35%.

Checkout-to-shipping drop-off: 36.24%.

## Methodology validation

- 4,848 sessions contain purchase events.
- 2,000 purchase sessions lack cart addition.
- 2,848 contain all required stages.
- 1,777 satisfy the full sequential funnel.
- Strict and inclusive checkout timestamp
  comparisons produce identical aggregate counts.
- Adjusted purchase selection reduces checkout
  conversion by 5.83 percentage points.

## Data quality findings

Missing transaction IDs increase substantially
at the beginning of November and end of January.

January 31 reaches a 100% missing ID rate.

Financial metrics require sensitivity analysis
across different data-quality periods.

Adjusted revenue is an analytical estimate,
not independently verified accounting revenue.

## Acquisition and device analysis

Google Organic accounts for 31.29% of sessions.

Google CPC revenue per session: $0.48.

Google Store Referral revenue per session: $1.38.

Deleted acquisition labels limit interpretation.

Acquisition fields describe the user's first
acquisition source, not session-level attribution.

Marketing profitability cannot be estimated
without acquisition cost data.

Mobile revenue per session: $0.86.
Desktop revenue per session: approximately $0.85.
Tablet revenue per session: $0.66.

## Growth hypotheses

1. Improve transaction tracking completeness.
2. Simplify checkout and shipping forms.
3. Improve product detail pages.
4. Investigate paid traffic quality.
5. Improve navigation and product discovery.

These are hypotheses, not established causal effects.

## Deliverables

- 10 analytical SQL scripts
- Product metrics CSV exports
- Reproducible Python visualization script
- 6 analytical charts

## Next stage

Retention, cohort analysis and customer lifecycle.
