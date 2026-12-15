import pandas as pd
import numpy as np

df = pd.read_csv(
    "data/processed/analytics/customer_sensitivity.csv",
    dtype={"user_pseudo_id": str}
)

results = []

for scenario, group in df.groupby("scenario"):

    customers = len(group)
    orders = group["frequency"].sum()
    revenue = group["monetary"].sum()

    repeat_buyers = (
        group["frequency"] > 1
    ).sum()

    top_n = int(np.ceil(customers * 0.2))

    top20_share = (
        group.nlargest(top_n, "monetary")
        ["monetary"].sum() / revenue * 100
    )

    x = np.sort(group["monetary"].to_numpy())
    n = len(x)

    gini = (
        2 * np.sum(np.arange(1, n + 1) * x)
        / (n * x.sum())
        - (n + 1) / n
    )

    results.append({
        "scenario": scenario,
        "customers": customers,
        "orders": orders,
        "revenue": revenue,
        "aov": revenue / orders,
        "purchase_frequency": orders / customers,
        "repeat_purchase_pct":
            repeat_buyers / customers * 100,
        "revenue_per_customer":
            revenue / customers,
        "median_recency":
            group["recency"].median(),
        "top20_revenue_share_pct": top20_share,
        "gini": gini
    })

summary = pd.DataFrame(results).set_index(
    "scenario"
)

full = summary.loc["full_period"]

assert full["customers"] == 3692
assert full["orders"] == 4436
assert np.isclose(full["revenue"], 306678)

summary.round(4).to_csv(
    "data/processed/analytics/customer_sensitivity_summary.csv"
)

print("CUSTOMER SENSITIVITY ANALYSIS\n")

print(summary.T.round(4).to_string())

print("\nCUSTOMER SENSITIVITY: SUCCESS")
