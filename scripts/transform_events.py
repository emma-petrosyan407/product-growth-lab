from pathlib import Path
import pandas as pd
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]

RAW = ROOT / "data/raw/ga4_events"
OUTPUT = ROOT / "data/processed/ga4_events"

OUTPUT.mkdir(parents=True, exist_ok=True)


def normalize_text(series):
    series = series.astype("string").str.strip()

    return series.mask(
        series.str.lower().isin(["", "(not set)"])
    )


def transform_day(path):

    df = pd.read_csv(
        path,
        dtype="string",
        keep_default_na=False,
        na_values=["", r"\N"]
    )

    initial_rows = len(df)

    df["event_date"] = pd.to_datetime(
        df["event_date"],
        format="%Y%m%d"
    ).dt.date

    df["event_timestamp"] = pd.to_numeric(
        df["event_timestamp"],
        errors="raise"
    ).astype("int64")

    df["event_datetime_utc"] = pd.to_datetime(
        df["event_timestamp"],
        unit="us",
        utc=True
    )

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

    df["transaction_id"] = normalize_text(
        df["transaction_id"]
    )

    df["purchase_revenue_usd"] = pd.to_numeric(
        df["purchase_revenue_usd"],
        errors="raise"
    ).astype("Float64")

    df["items_count"] = pd.to_numeric(
        df["items_count"],
        errors="raise"
    ).astype("Int64")

    df["is_purchase"] = (
        df["event_name"] == "purchase"
    )

    df["missing_transaction_id"] = (
        df["is_purchase"]
        & df["transaction_id"].isna()
    )

    assert len(df) == initial_rows
    assert df["session_key"].notna().all()
    assert df["event_key"].is_unique

    return df


if __name__ == "__main__":

    path = RAW / "events_20210131.csv.gz"

    df = transform_day(path)

    output_path = OUTPUT / "events_20210131.parquet"

    df.to_parquet(
        output_path,
        index=False
    )

    restored = pd.read_parquet(output_path)

    assert len(restored) == 26489
    assert (restored["event_name"] == "page_view").sum() == 9498
    assert restored["is_purchase"].sum() == 19

    print("Rows:", len(restored))
    print("Columns:", len(restored.columns))
    print("Purchases:", restored["is_purchase"].sum())
    print("Transformation: SUCCESS")

    print("\nData types:")
    print(restored.dtypes)
