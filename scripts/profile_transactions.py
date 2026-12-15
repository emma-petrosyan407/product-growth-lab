from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
EVENTS = ROOT / "data/processed/ga4_events"

columns = [
    "event_date",
    "event_timestamp",
    "event_key",
    "user_pseudo_id",
    "session_key",
    "transaction_id",
    "purchase_revenue_usd",
    "items_count"
]

parts = []

for path in sorted(EVENTS.glob("events_*.parquet")):

    df = pd.read_parquet(
        path,
        columns=columns,
        filters=[("is_purchase", "==", True)]
    )

    parts.append(df)

purchases = pd.concat(parts, ignore_index=True)

assert len(purchases) == 5692
assert purchases["event_key"].is_unique

valid = purchases[
    purchases["transaction_id"].notna()
]

groups = valid.groupby("transaction_id").agg(
    event_count=("event_key", "size"),
    unique_buyers=("user_pseudo_id", "nunique"),
    unique_revenues=("purchase_revenue_usd", "nunique"),
    missing_revenues=("purchase_revenue_usd",
                      lambda x: x.isna().sum()),
    raw_revenue=("purchase_revenue_usd", "sum"),
    min_revenue=("purchase_revenue_usd", "min"),
    max_revenue=("purchase_revenue_usd", "max")
).reset_index()

groups["quality_category"] = "conflicting_transaction"

groups.loc[
    (groups["event_count"] == 1),
    "quality_category"
] = "single_event"

groups.loc[
    (groups["event_count"] > 1)
    & (groups["unique_buyers"] == 1)
    & (groups["unique_revenues"] == 1)
    & (groups["missing_revenues"] == 0),
    "quality_category"
] = "probable_duplicate"

purchases = purchases.merge(
    groups[["transaction_id", "quality_category"]],
    on="transaction_id",
    how="left",
    validate="many_to_one"
)

purchases["quality_category"] = (
    purchases["quality_category"].fillna("missing_id")
)

summary = purchases.groupby("quality_category").agg(
    purchase_events=("event_key", "size"),
    unique_transactions=("transaction_id", "nunique"),
    raw_revenue=("purchase_revenue_usd", "sum")
)

summary["share_pct"] = (
    summary["purchase_events"] / len(purchases) * 100
).round(2)

assert len(purchases) == 5692
assert summary["purchase_events"].sum() == 5692

print("TRANSACTION QUALITY REPORT")
print(summary.to_string())

print("\nTotal purchase events:", len(purchases))
print("Raw revenue USD:", purchases["purchase_revenue_usd"].sum())

output = ROOT / "data/processed/transactions"
output.mkdir(parents=True, exist_ok=True)

purchases.to_parquet(
    output / "purchase_events_profiled.parquet",
    index=False
)

groups.to_csv(
    output / "transaction_groups.csv",
    index=False
)

summary.to_csv(
    output / "transaction_quality_report.csv"
)

print("\nTRANSACTION PROFILING: SUCCESS")
