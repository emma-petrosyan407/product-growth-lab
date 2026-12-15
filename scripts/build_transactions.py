from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "data/processed/transactions"

purchases = pd.read_parquet(
    FOLDER / "purchase_events_profiled.parquet"
)

single = purchases[
    purchases["quality_category"] == "single_event"
].copy()

duplicates = purchases[
    purchases["quality_category"] == "probable_duplicate"
].copy()

deduplicated = duplicates.sort_values(
    ["event_timestamp", "event_key"]
).drop_duplicates(
    subset=["transaction_id"],
    keep="first"
)

transactions = pd.concat(
    [single, deduplicated],
    ignore_index=True
)

assert len(transactions) == 4436
assert transactions["transaction_id"].notna().all()
assert transactions["transaction_id"].is_unique
assert transactions["purchase_revenue_usd"].notna().all()
assert (transactions["purchase_revenue_usd"] > 0).all()

raw_revenue = purchases["purchase_revenue_usd"].sum()

conservative_revenue = single["purchase_revenue_usd"].sum()

adjusted_revenue = transactions["purchase_revenue_usd"].sum()

duplicate_adjustment = (
    duplicates["purchase_revenue_usd"].sum()
    - deduplicated["purchase_revenue_usd"].sum()
)

difference = raw_revenue - adjusted_revenue

report = pd.DataFrame([
    {
        "scenario": "raw",
        "revenue_usd": raw_revenue,
        "purchase_records": len(purchases),
        "estimated_orders": None
    },
    {
        "scenario": "conservative",
        "revenue_usd": conservative_revenue,
        "purchase_records": len(single),
        "estimated_orders": len(single)
    },
    {
        "scenario": "adjusted",
        "revenue_usd": adjusted_revenue,
        "purchase_records": len(transactions),
        "estimated_orders": len(transactions)
    }
])

report["difference_from_raw_pct"] = (
    (raw_revenue - report["revenue_usd"])
    / raw_revenue * 100
).round(2)

print("REVENUE SCENARIO ANALYSIS")
print(report.to_string(index=False))

print("\nAdjusted revenue:", round(adjusted_revenue, 2))
print("Estimated orders:", len(transactions))

print(
    "Adjusted AOV:",
    round(adjusted_revenue / len(transactions), 2)
)

print(
    "Duplicate revenue adjustment:",
    round(duplicate_adjustment, 2)
)

print("Total revenue adjustment:", round(difference, 2))

transactions.to_parquet(
    FOLDER / "transactions_clean.parquet",
    index=False
)

report.to_csv(
    FOLDER / "revenue_scenarios.csv",
    index=False
)

print("\nTRANSACTIONS BUILD: SUCCESS")
