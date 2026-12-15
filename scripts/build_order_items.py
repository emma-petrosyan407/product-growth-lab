from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data/processed"

items = pd.read_parquet(
    DATA / "ga4_items/purchase_items.parquet"
)

purchases = pd.read_parquet(
    DATA / "transactions/purchase_events_profiled.parquet"
)

orders = pd.read_parquet(
    DATA / "transactions/transactions_clean.parquet"
)

assert purchases["event_key"].is_unique
assert orders["event_key"].is_unique
assert items["item_key"].is_unique

# Check item-to-event relationships

linked = items.merge(
    purchases[["event_key", "quality_category"]],
    on="event_key",
    how="left",
    validate="many_to_one",
    indicator=True
)

assert len(linked) == 16003

orphan_rows = int(
    (linked["_merge"] == "left_only").sum()
)

print("RELATIONSHIP VALIDATION")
print("Total item rows:", len(items))
print("Unmatched item rows:", orphan_rows)

assert orphan_rows == 0

# Select items from retained purchase events

selected = linked[
    linked["event_key"].isin(orders["event_key"])
].copy()

# Select usable product records

clean = selected[
    ~selected["missing_core_fields"]
    & (selected["quantity"] > 0)
    & (selected["item_revenue_usd"] >= 0)
].copy()

clean["item_category"] = (
    clean["item_category"].fillna("Unknown")
)

clean = clean.drop(columns=["_merge"])

assert clean["item_key"].is_unique

assert clean["event_key"].isin(
    orders["event_key"]
).all()

covered_orders = clean["event_key"].nunique()

order_revenue = orders[
    "purchase_revenue_usd"
].sum()

item_revenue = clean[
    "item_revenue_usd"
].sum()

print("\nORDER ITEMS REPORT")
print("Selected item rows:", len(selected))
print("Usable item rows:", len(clean))
print("Excluded item rows:", len(items) - len(clean))
print("Estimated orders:", len(orders))
print("Orders with usable items:", covered_orders)
print("Orders without usable items:",
      len(orders) - covered_orders)

print("\nOrder revenue USD:", round(order_revenue, 2))
print("Item revenue USD:", round(item_revenue, 2))
print("Revenue difference:",
      round(order_revenue - item_revenue, 2))

clean.to_parquet(
    DATA / "ga4_items/order_items_clean.parquet",
    index=False
)

print("\nORDER ITEMS BUILD: SUCCESS")
