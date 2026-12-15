# Day 6 — Customer Segmentation & Revenue Analytics

## Objectives

- Build a customer-level analytical data mart.
- Develop adaptive RFM scoring.
- Analyze customer and product revenue concentration.
- Evaluate the sensitivity of commercial metrics.
- Identify cross-selling opportunities.

## Key findings

- 3,692 buyers and 4,436 estimated orders.
- Adjusted order revenue: $306,678.
- Average order value: $69.13.
- Repeat purchase rate: 11.81%.
- Eight RFM customer segments.
- High-value one-time buyers represent 4.60% of
  customers and generate 15.65% of revenue.
- Top 20% of customers generate 53.15% of revenue.
- Customer revenue Gini coefficient: 0.4835.
- 789 distinct product IDs.
- 264 class A products generate 80.01% of item revenue.
- 87 potential cross-sell combinations.

## Sensitivity analysis

Compared the full observation period with
November 12, 2020 — January 25, 2021.

AOV, repeat purchase rate and revenue concentration
remain similar across the two periods.

Recency is sensitive to the observation cutoff.

## Business recommendations

1. Improve transaction tracking quality.
2. Encourage second purchases among one-time buyers.
3. Test reactivation campaigns for high-value customers.
4. Investigate checkout friction.
5. Experiment with product bundles and recommendations.
6. Monitor availability of class A products.

## Methodological limitations

- Transaction records contain missing identifiers.
- Adjusted revenue is a methodological estimate.
- RFM segments are descriptive, not churn predictions.
- Different observation windows affect comparisons.
- Product variants may have different item IDs.
- Association rules do not establish causal uplift.
- Product costs and margins are unavailable.
- Business recommendations require experimental validation.

## Reproducibility

SQL queries: sql/analytics/17 through 23.
Summary script: scripts/summarize_commercial_analytics.py.
Sensitivity script: scripts/analyze_customer_sensitivity.py.
Visualization script: scripts/visualize_commercial_analytics.py.
Figures: reports/figures/10 through 14.

## Next stage

A/B testing, statistical inference, confidence intervals,
experiment evaluation and incremental revenue estimation.
