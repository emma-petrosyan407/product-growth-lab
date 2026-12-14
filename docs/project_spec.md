# Project specification

## Business objective
Identify opportunities to improve e-commerce conversion and repeat purchasing, and demonstrate independent experiment evaluation. Findings from historical sample data are not current advice to Google or causal claims.

## Deliverables
- Reproducible source extraction, loading and data quality report.
- SQL data marts, documented KPIs, ordered funnel, cohort retention and RFM.
- Hillstrom experiment analysis: group balance, effects and uncertainty, multiplicity correction.
- Sample-size calculator and explicit scenario model for incremental revenue.
- BI dashboard, experiment interface, business memo, tests and reproducibility instructions.

## Scope guardrails
GA4 and Hillstrom are separate analytical cases. No profit, CAC, full lifetime value or causal claims from GA4 without adequate inputs. A 92-day window limits retention and lifetime interpretation. K-means, CUPED and uplift modeling are optional, subject to validity and time. No production service or cloud deployment is required for v1.0.

## Schedule (working days, estimate)
1. Specification, source verification, repository scaffold.
2. Source exploration and extraction.
3. PostgreSQL load and quality checks.
4. KPI marts.
5. Ordered funnel.
6. Revenue decomposition and segment analysis.
7. Cohorts and retention.
8. RFM; optional clustering.
9. Experiment design and power calculator.
10. Hillstrom effect estimation.
11. Robustness and multiple testing; optional heterogeneity analysis.
12. Business scenarios and recommendations.
13. Dashboard and interface.
14. End-to-end tests, documentation and demo.

## Definition of done
Results reproducible from documented sources; data quality issues visible; explicit denominators and currency; analytical conclusions supported by results; uncertainty and limitations disclosed; all implemented tests pass. No invented outcomes.
