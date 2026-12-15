from pathlib import Path
import pandas as pd
import hashlib
import json

from transform_events import normalize_text

ROOT = Path(__file__).resolve().parents[1]

RAW = ROOT / "data/raw/ga4_items"
OUTPUT = ROOT / "data/processed/ga4_items"

OUTPUT.mkdir(parents=True, exist_ok=True)

df = pd.read_csv(
    RAW / "ga4_purchase_items.csv.gz",
    dtype="string",
    keep_default_na=False,
    na_values=["", r"\N"]
)

assert len(df) == 16003

df["event_date"] = pd.to_datetime(
    df["event_date"],
    format="%Y%m%d"
).dt.date

df["event_timestamp"] = pd.to_numeric(
    df["event_timestamp"],
    errors="raise"
).astype("int64")

df["session_id"] = pd.to_numeric(
    df["session_id"],
    errors="raise"
).astype("Int64")

df["session_key"] = (
    df["user_pseudo_id"]
    + ":"
    + df["session_id"].astype("string")
)

key_columns = [
    "event_date",
    "event_timestamp",
    "user_pseudo_id",
    "session_id",
    "event_name"
]

df["event_key"] = [
    hashlib.sha256(
        json.dumps(
            [str(value) for value in row]
        ).encode("utf-8")
    ).hexdigest()
    for row in df[key_columns].itertuples(
        index=False, name=None
    )
]

text_columns = [
    "transaction_id",
    "item_id",
    "item_name",
    "item_brand",
    "item_category",
    "item_category2"
]

for column in text_columns:
    df[column] = normalize_text(df[column])

for column in ["price_usd", "item_revenue_usd"]:
    df[column] = pd.to_numeric(
        df[column],
        errors="raise"
    ).astype("Float64")

for column in ["quantity", "item_offset"]:
    df[column] = pd.to_numeric(
        df[column],
        errors="raise"
    ).astype("Int64")

df["item_key"] = (
    df["event_key"]
    + ":"
    + df["item_offset"].astype("string")
)

core_fields = [
    "item_id",
    "item_name",
    "price_usd",
    "quantity",
    "item_revenue_usd"
]

df["missing_core_fields"] = (
    df[core_fields].isna().any(axis=1)
)

df["missing_category"] = (
    df["item_category"].isna()
)

df["missing_transaction_id"] = (
    df["transaction_id"].isna()
)

assert len(df) == 16003
assert df["item_key"].notna().all()
assert df["item_key"].is_unique

assert df["missing_core_fields"].sum() == 448
assert df["missing_transaction_id"].sum() == 1798

df.to_parquet(
    OUTPUT / "purchase_items.parquet",
    index=False
)

print("ITEMS TRANSFORMATION REPORT")
print("Total rows:", len(df))
print("Unique item keys:", df["item_key"].nunique())

print(
    "Missing core fields:",
    df["missing_core_fields"].sum()
)

print(
    "Missing transaction IDs:",
    df["missing_transaction_id"].sum()
)

print(
    "Missing categories:",
    df["missing_category"].sum()
)

print("\nITEMS TRANSFORMATION: SUCCESS")
