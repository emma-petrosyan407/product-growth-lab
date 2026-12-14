# Draft metric contract — confirm against data on Day 2

| Metric | Definition / denominator |
|---|---|
| Observed users | Distinct non-null user_pseudo_id with a recorded event in period (not official GA4 Active Users). |
| DAU / WAU / MAU | Observed users over day / trailing 7 / trailing 30 calendar days. Incomplete windows flagged. |
| Session conversion | Sessions containing a valid purchase / observed sessions with valid IDs. |
| User conversion | Users with a valid purchase / observed users. |
| Gross purchase revenue (USD) | Sum of validated, deduplicated purchase revenue in USD; refunds reported separately if supported. |
| AOV | Gross purchase revenue / valid transactions with measured revenue (coverage reported). |
| ARPU | Gross purchase revenue / observed users. |
| Repeat purchase rate | Purchasers with at least two valid transactions / purchasers in observation window. |
| D7 retention | Users observed exactly 7 calendar days after first observed event / eligible cohort users. Not necessarily first-ever visit. |
| Funnel | Distinct sessions completing ordered stages in the same session / eligible starting sessions; stage-to-stage rates also shown. |
| Experiment conversion | Customers with conversion=1 / customers assigned to the arm. |
| Experiment spend | Mean spend over all assigned customers, including zero spend. |

Zero denominators return NULL, not zero. Missing values are not silently replaced by zero. No cross-dataset revenue aggregation.
