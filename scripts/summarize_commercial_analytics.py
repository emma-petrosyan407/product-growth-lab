from pathlib import Path
import pandas as pd

DATA = Path("data/processed/analytics")

# RFM segment summary
rfm = pd.read_csv(
    DATA / "rfm_segments.csv",
    dtype={"user_pseudo_id": str}
)

summary = rfm.groupby("segment").agg(
    customers=("user_pseudo_id", "count"),
    orders=("frequency", "sum"),
    revenue=("monetary", "sum"),
    avg_recency=("recency", "mean"),
    avg_frequency=("frequency", "mean"),
    avg_monetary=("monetary", "mean")
)

summary["customer_share_pct"] = (
    summary["customers"] / len(rfm) * 100
)

summary["revenue_share_pct"] = (
    summary["revenue"] / rfm["monetary"].sum() * 100
)

summary["aov"] = (
    summary["revenue"] / summary["orders"]
)

summary.sort_values(
    "revenue", ascending=False
).round(2).to_csv(
    DATA / "rfm_segment_summary.csv"
)

# Customer ABC analysis
customers = pd.read_csv(
    DATA / "revenue_concentration.csv",
    dtype={"user_pseudo_id": str}
)

abc = customers.groupby("abc_class").agg(
    customers=("user_pseudo_id", "count"),
    orders=("frequency", "sum"),
    revenue=("revenue", "sum")
)

abc["customer_share_pct"] = (
    abc["customers"] / len(customers) * 100
)

abc["revenue_share_pct"] = (
    abc["revenue"] / customers["revenue"].sum() * 100
)

abc["revenue_per_customer"] = (
    abc["revenue"] / abc["customers"]
)

abc.round(2).to_csv(
    DATA / "customer_abc_summary.csv"
)

# Product ABC analysis
products = pd.read_csv(
    DATA / "product_analytics.csv",
    dtype={"item_id": str}
)

abc = products.groupby("abc_class").agg(
    products=("item_id", "count"),
    units_sold=("units_sold", "sum"),
    revenue=("revenue", "sum")
)

abc["product_share_pct"] = (
    abc["products"] / len(products) * 100
)

abc["revenue_share_pct"] = (
    abc["revenue"] / products["revenue"].sum() * 100
)

abc.round(2).to_csv(
    DATA / "product_abc_summary.csv"
)

# Cross-sell candidates
pairs = pd.read_csv(
    DATA / "market_basket.csv",
    dtype={"item_a": str, "item_b": str}
)

candidates = pairs[
    (pairs["pair_orders"] >= 10)
    & (pairs["lift"] >= 1.5)
].sort_values(
    ["lift", "pair_orders"],
    ascending=False
)

candidates.to_csv(
    DATA / "cross_sell_candidates.csv",
    index=False
)

assert len(rfm) == 3692
assert len(products) == 789
assert len(candidates) == 87

print("COMMERCIAL SUMMARY: SUCCESS")
