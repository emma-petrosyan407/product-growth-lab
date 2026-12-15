# A/B/C Testing & Campaign Economics

## Business Objective

Evaluate the effectiveness of randomized email
marketing campaigns and assess their potential
financial impact.

## Experimental Design

- Dataset: Hillstrom Email Marketing Experiment
- Sample size: 64,000 customers
- Experimental groups: 3
- Primary metric: Purchase Conversion Rate
- Secondary metric: Visit Rate
- Economic metric: Revenue per Customer
- Significance level: 5%

## Experiment Validation

- SRM p-value: 0.9037
- Maximum absolute SMD: 0.0137
- No material imbalance detected

## Statistical Methodology

- Two-proportion Z-tests
- Welch's t-tests
- Newcombe confidence intervals
- Holm multiple-testing correction
- Bootstrap: 10,000 resamples per group
- Statistical power and MDE analysis
- Sample size planning

## Key Findings

| Metric | Mens E-Mail | Womens E-Mail |
|---|---:|---:|
| Conversion uplift | 118.84% | 54.33% |
| Revenue per customer uplift | 117.93% | 65.02% |
| Incremental revenue per customer | $0.7698 | $0.4244 |

Both campaigns demonstrate statistically significant
improvements relative to the control group.

Direct comparisons between the campaigns are
exploratory and require further confirmation.

## Financial Scenario Analysis

Assumptions:

- Target audience: 100,000 customers
- Contribution margin: 40%
- Contact cost: $0.05
- Total campaign cost: $5,000

| Metric | Mens E-Mail | Womens E-Mail |
|---|---:|---:|
| Incremental revenue | $76,982.72 | $42,441.22 |
| Incremental profit | $25,793.09 | $11,976.49 |
| Campaign ROI | 515.86% | 239.53% |
| Break-even contact cost | $0.3079 | $0.1698 |

24 financial scenarios were evaluated.

## Business Recommendations

1. Prioritize Mens E-Mail for controlled scaling.
2. Maintain a randomized control group.
3. Validate campaign costs and contribution margins.
4. Monitor conversion, revenue and incremental profit.
5. Confirm campaign superiority in a new experiment.

## Limitations

- Financial assumptions are illustrative.
- Scaling estimates are not realized financial results.
- Treatment effects may change across audiences.
- Bootstrap confidence intervals are individual.
- Hillstrom and GA4 are independent datasets.
- Historical treatment effects cannot be directly
  transferred to the GA4 business.

## Deliverables

- Reproducible Jupyter Notebook
- 8 analytical CSV tables
- 4 experiment visualizations
- 24 financial scenarios
- Business recommendations
