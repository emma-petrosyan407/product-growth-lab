# Product Growth & Experimentation Lab

### End-to-end Product Analytics, Experimentation & Growth Strategy

An independent analytics portfolio project covering the complete analytical lifecycle: from raw event data extraction and data quality assessment to product analytics, customer segmentation, statistical experimentation, business intelligence, and financial growth modeling.

## Project at a Glance

| Metric | Scale |
|---|---:|
| Events analyzed | 4,295,584 |
| Observed users | 270,154 |
| Sessions | 360,129 |
| Adjusted transactions | 4,436 |
| Experiment participants | 64,000 |
| Analytical SQL files | 23 |
| BI dashboard cards | 36 |
| Dashboard sections | 5 |
| Financial model worksheets | 8 |

**[Read the Executive Business Report](reports/executive_summary.md)**

## Executive Dashboard

![Executive Overview](reports/dashboard/01_executive_overview.png)

## 1. Business Objectives

The project investigates several fundamental questions faced by an e-commerce business:

- Where do customers drop out of the purchasing funnel?
- How reliable are the recorded transaction and revenue metrics?
- How effectively does the business retain its users and customers?
- Which customer segments generate the greatest economic value?
- Which products and product combinations offer growth opportunities?
- Do marketing campaigns produce statistically significant improvements?
- Which growth initiatives should the business prioritize?
- What financial impact could these initiatives generate?

The objective is to transform behavioral and transactional data into measurable, economically justified business recommendations.

## 2. Data Sources

### Google Analytics 4 E-commerce Dataset

Public Google Analytics 4 sample e-commerce event data.

Analysis period: November 1, 2020 – January 31, 2021.

The dataset contains event-level information about user activity, sessions, product interactions, purchases, acquisition channels, devices, and transaction revenue.

### Hillstrom Email Marketing Experiment

An independent randomized marketing experiment involving 64,000 customers assigned to three groups:

- No E-Mail (control)
- Mens E-Mail
- Womens E-Mail

The experiment dataset is used to evaluate causal campaign effects, statistical significance, revenue uplift, and campaign economics.

The two datasets are analyzed independently. Experimental results from Hillstrom are not assumed to transfer directly to the GA4 business.

Source configuration is available in [config/sources.json](config/sources.json).

## 3. Technology Stack

| Area | Technologies and Methods |
|---|---|
| Data extraction | Google BigQuery, SQL |
| Data processing | Python, Pandas, NumPy |
| Database | PostgreSQL |
| SQL analytics | CTEs, JOINs, window functions, aggregations |
| Statistical analysis | SciPy, hypothesis testing, bootstrap |
| Experiment design | A/B testing, SRM, MDE, sample size |
| Customer analytics | Cohort analysis, RFM, Pareto analysis |
| Commercial analytics | ABC analysis, market basket analysis |
| Data visualization | Matplotlib, Metabase |
| Financial modeling | Microsoft Excel |
| Development environment | Jupyter Notebook, Git, GitHub |

## 4. Analytical Workflow

```mermaid
flowchart TD
    A[GA4 Event Data] --> B[BigQuery Extraction]
    B --> C[Python Transformation]
    C --> D[Data Quality Validation]
    D --> E[PostgreSQL Database]
    E --> F[Product and Funnel Analytics]
    E --> G[Retention and Customer Analytics]
    E --> H[Commercial Analytics]
    I[Hillstrom Experiment] --> J[Statistical Experiment Analysis]
    F --> K[Growth Hypotheses]
    G --> K
    H --> K
    K --> L[RICE Prioritization]
    L --> M[Financial Modeling]
    F --> N[Metabase Dashboard]
    G --> N
    J --> N
    M --> N
```

## 5. Data Engineering & Quality

The analytical pipeline includes:

- Extraction and transformation of nested GA4 event data.
- Normalization of event-level and item-level information.
- PostgreSQL database design and indexing.
- Transaction identifier validation.
- Identification of potentially duplicated purchase events.
- Revenue reconciliation and sensitivity analysis.
- Construction of adjusted transaction and product-level datasets.

### Revenue Quality Assessment

| Revenue Scenario | Revenue |
|---|---:|
| Raw recorded revenue | $362,165 |
| Adjusted revenue | $306,678 |
| Conservative revenue | $286,004 |

Adjusted revenue is approximately 15.3% lower than raw recorded revenue.

This difference demonstrates the importance of validating transaction quality before using revenue metrics in product and financial decisions.

The adjusted scenario is a methodological estimate rather than independently verified accounting revenue.

![Transaction Quality](reports/figures/03_transaction_quality.png)

## 6. Product Analytics

### Core Business Metrics

| KPI | Result |
|---|---:|
| Observed users | 270,154 |
| Unique buyers | 3,692 |
| Adjusted orders | 4,436 |
| Adjusted revenue | $306,678 |
| Average order value | $69.13 |
| Revenue per user | $1.14 |
| User purchase rate | 1.37% |
| Repeat buyer share | 11.81% |

### Sequential Funnel Analysis

A session-level sequential funnel was constructed using event timestamps to preserve the order of customer interactions.

| Funnel Stage | Sessions |
|---|---:|
| Page view | 333,683 |
| Product view | 76,423 |
| Add to cart | 15,017 |
| Begin checkout | 5,379 |
| Shipping information | 3,095 |
| Payment information | 2,416 |
| Purchase event | 1,777 |

The final stage of the full funnel represents recorded purchase events.

### Checkout Optimization

A separate checkout funnel uses adjusted transactions to estimate sequential checkout completion.

- Checkout sessions: 11,106
- Adjusted purchase sessions: 2,643
- Sequential checkout conversion: 23.80%
- Sequential checkout drop-off: 76.20%

The largest absolute stage-level loss occurs between checkout initiation and shipping information.

This identifies a priority area for further investigation and controlled product experimentation. Missing tracking events may also contribute to the observed drop-off.

![Funnel Dashboard](reports/dashboard/02_funnel_conversion.png)

## 7. Retention & Customer Analytics

The customer analytics module includes:

- Daily, weekly, and monthly active users.
- User stickiness.
- Exact-day retention.
- Cohort retention analysis.
- Repeat purchase behavior.
- RFM customer segmentation.
- Revenue concentration and customer value analysis.

### User Retention

| Retention Metric | Result |
|---|---:|
| Day 1 | 4.68% |
| Day 7 | 0.78% |
| Day 14 | 0.41% |
| Day 30 | 0.18% |

Retention is measured relative to the first observed user activity, with eligibility restrictions based on the available observation period.

Low exact-day retention should not be interpreted as permanent customer churn.

### Customer Value

- Repeat buyers account for 11.81% of buyers.
- Repeat buyers generate approximately 24.7% of revenue.
- The top 20% of buyers contribute approximately 53.15% of revenue.
- Eight customer segments are identified through RFM analysis.

These findings support further experimentation with repeat purchase campaigns, customer reactivation, and high-value customer retention.

![Cohort Retention](reports/figures/07_retention_heatmap.png)

[View customer analytics dashboard](reports/dashboard/03_retention_customer_analytics.png)

## 8. Commercial Analytics

The commercial analysis evaluates:

- Product and category revenue performance.
- ABC product classification.
- Revenue concentration.
- Product associations.
- Cross-sell opportunities.

The analysis identifies 87 candidate product associations satisfying the selected minimum order-frequency and lift thresholds.

These associations represent hypotheses for recommendation experiments rather than proven causal cross-sell effects.

![Cross-Sell Opportunities](reports/figures/14_cross_sell_opportunities.png)

## 9. A/B Testing & Experimentation

The independent Hillstrom marketing experiment is analyzed using:

- Sample ratio mismatch testing.
- Baseline covariate balance assessment.
- Two-proportion z-tests.
- Holm multiple-testing correction.
- Newcombe confidence intervals.
- Bootstrap revenue inference.
- Minimum detectable effect estimation.
- Statistical power and sample size planning.

### Experimental Results

| Metric | Control | Mens E-Mail | Womens E-Mail |
|---|---:|---:|---:|
| Participants | 21,306 | 21,307 | 21,387 |
| Visit rate | 10.62% | 18.28% | 15.14% |
| Purchase conversion | 0.573% | 1.253% | 0.884% |
| Revenue per customer | $0.653 | $1.423 | $1.077 |
| Relative conversion uplift | — | +118.84% | +54.33% |

Both campaigns demonstrate statistically significant conversion improvements relative to the control group after multiple-testing correction.

### Conversion Treatment Effects

| Campaign | Absolute Uplift | 95% Confidence Interval |
|---|---:|---:|
| Mens E-Mail | +0.6805 pp | [0.5014; 0.8641] pp |
| Womens E-Mail | +0.3111 pp | [0.1502; 0.4745] pp |

![Conversion Uplift](reports/figures/15_conversion_uplift.png)

### Campaign Economics

Scenario assumptions:

- 100,000 contacted customers per campaign.
- Contribution margin: 40%.
- Contact cost: $0.05 per customer.

| Metric | Mens E-Mail | Womens E-Mail |
|---|---:|---:|
| Projected incremental profit | $25,793 | $11,976 |
| Projected campaign ROI | 515.86% | 239.53% |
| Break-even contact cost | $0.308 | $0.170 |

These figures are scenario-based projections, not realized financial results.

[Experiment notebook](notebooks/Product_Growth_Lab_AB_Testing.ipynb) |
[Experiment report](reports/day07_experiment_summary.md) |
[Statistical results](reports/tables/day07/statistical_results.csv) |
[Experiment dashboard](reports/dashboard/04_ab_testing.png)

## 10. Growth Strategy & Financial Modeling

Product insights are translated into actionable growth hypotheses using RICE prioritization.

Priority initiatives include:

1. Checkout optimization.
2. Repeat purchase campaigns.
3. Cross-sell recommendations.
4. Customer reactivation.
5. High-value customer CRM.

Data quality improvement is treated as an enabling requirement.

### Projected Base Scenario

| Financial Metric | Projected Impact |
|---|---:|
| Revenue growth | +9.17% |
| Incremental profit | Approximately $4,254 |
| Strategy ROI | 60.78% |
| Implementation budget | $7,000 |

The financial model includes pessimistic, base, and optimistic scenarios, sensitivity analysis, implementation costs, margin assumptions, and an implementation roadmap.

The model accounts for potential overlap between checkout and repeat-purchase initiatives to reduce double counting.

All financial effects are hypothetical projections based on explicitly stated assumptions over a 92-day operating period.

![Growth Strategy Dashboard](reports/dashboard/05_growth_strategy_finance.png)

[Download financial model](reports/financial_model/Growth_Strategy_Financial_Model.xlsx) |
[Growth strategy report](reports/day08_growth_strategy.md)

## 11. Business Recommendations

| Priority | Recommendation | Validation Metric |
|---|---|---|
| High | Investigate checkout and shipping-stage friction | Checkout conversion |
| High | Test repeat purchase CRM campaigns | Repeat purchase rate |
| High | Improve transaction tracking and revenue validation | Transaction quality |
| Medium | Test product recommendations | Incremental revenue per order |
| Medium | Develop customer-specific retention campaigns | Incremental customer value |

Recommended initiatives should be validated through controlled experiments before full implementation.

## 12. Business Intelligence Dashboard

The Metabase dashboard contains 36 analytical cards across five sections.

| Dashboard Section | Preview |
|---|---|
| Executive Overview | [View dashboard](reports/dashboard/01_executive_overview.png) |
| Funnel & Conversion | [View dashboard](reports/dashboard/02_funnel_conversion.png) |
| Retention & Customer Analytics | [View dashboard](reports/dashboard/03_retention_customer_analytics.png) |
| A/B Testing & Experimentation | [View dashboard](reports/dashboard/04_ab_testing.png) |
| Growth Strategy & Finance | [View dashboard](reports/dashboard/05_growth_strategy_finance.png) |

Metabase runs locally. Dashboard screenshots are included for portfolio review; a publicly hosted dashboard is not provided.

## 13. Repository Structure

```text
product-growth-lab/
├── config/                  # Data source configuration
├── data/                    # Local data directories
├── docs/                    # Methodology and development documentation
├── notebooks/               # Extraction and experimentation notebooks
├── scripts/                 # Transformation and analytical scripts
├── sql/
│   ├── analytics/           # 23 analytical SQL files
│   └── bigquery/            # Source exploration
├── src/                     # Python package
├── tests/                   # Setup tests
├── reports/
│   ├── dashboard/           # Metabase dashboard screenshots
│   ├── figures/             # 18 analytical visualizations
│   ├── financial_model/     # Excel financial model
│   └── tables/              # Statistical results
├── requirements.txt
├── pyproject.toml
└── README.md
```

## 14. Local Setup

Create and activate a Python virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Install development dependencies:

```bash
pip install -r requirements-dev.txt
```

Run the environment checks:

```bash
python scripts/check_setup.py
python -m pytest
```

The data extraction notebook, source configuration, PostgreSQL initialization files, analytical SQL queries, and transformation scripts are included in the repository.

Raw datasets, processed datasets, local credentials, and the virtual environment are not distributed as part of the tracked project.

Reproducing the analysis requires access to the original datasets, a configured PostgreSQL environment, and the necessary data extraction permissions.

Metabase dashboard configuration remains local; the repository contains dashboard previews rather than an exported dashboard application.

## 15. Documentation

- [Project specification](docs/project_spec.md)
- [Data model](docs/data_model.md)
- [Metric dictionary](docs/metric_dictionary.md)
- [Data extraction notebook](notebooks/Product_Growth_Lab_Data_Extraction.ipynb)
- [A/B testing notebook](notebooks/Product_Growth_Lab_AB_Testing.ipynb)
- [Experiment summary](reports/day07_experiment_summary.md)
- [Growth strategy](reports/day08_growth_strategy.md)
- [Financial model](reports/financial_model/Growth_Strategy_Financial_Model.xlsx)

## 16. Limitations

- GA4 event tracking may be incomplete.
- Observed user identifiers do not necessarily correspond to unique individuals.
- Adjusted revenue depends on transaction quality rules.
- Retention estimates depend on the observation window.
- Customer segmentation and market basket associations are descriptive.
- Hillstrom experimental results cannot be automatically generalized to the GA4 business.
- Financial forecasts depend on assumed treatment effects, costs, and contribution margins.

## Author

**Emma Petrosyan**

Economics student, Lomonosov Moscow State University.

Areas of interest: Product Analytics, Data Analytics, Experimentation, Business Intelligence, and Financial Modeling.

Independent portfolio project developed for analytical research and professional skill demonstration.
