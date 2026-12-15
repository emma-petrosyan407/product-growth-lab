from transform_events import transform_day, RAW, OUTPUT
import pandas as pd

files = sorted(RAW.glob("events_*.csv.gz"))

assert len(files) == 92

report = []

for number, path in enumerate(files, start=1):

    df = transform_day(path)

    output_path = OUTPUT / path.name.replace(
        ".csv.gz", ".parquet"
    )

    df.to_parquet(
        output_path,
        index=False
    )

    report.append({
        "file": output_path.name,
        "rows": len(df),
        "page_views": int(
            (df["event_name"] == "page_view").sum()
        ),
        "purchases": int(df["is_purchase"].sum()),
        "missing_transaction_ids": int(
            df["missing_transaction_id"].sum()
        )
    })

    print(f"[{number}/92] {output_path.name}: {len(df)} rows")

report_df = pd.DataFrame(report)

report_df.to_csv(
    OUTPUT / "transformation_report.csv",
    index=False
)

assert len(report_df) == 92
assert report_df["rows"].sum() == 4295584
assert report_df["page_views"].sum() == 1350428
assert report_df["purchases"].sum() == 5692

print("\nTRANSFORMATION REPORT")
print("Files:", len(report_df))
print("Total events:", report_df["rows"].sum())
print("Page views:", report_df["page_views"].sum())
print("Purchase events:", report_df["purchases"].sum())
print("Missing transaction IDs:",
      report_df["missing_transaction_ids"].sum())

print("\nALL EVENTS TRANSFORMATION: SUCCESS")
