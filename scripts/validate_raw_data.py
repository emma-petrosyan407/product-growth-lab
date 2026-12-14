import csv
import gzip
from pathlib import Path
from collections import Counter
from datetime import date, timedelta

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"


def validate_events():
    folder = RAW / "ga4_events"
    files = sorted(folder.glob("events_*.csv.gz"))

    start = date(2020, 11, 1)
    expected_names = {
        f"events_{start + timedelta(days=i):%Y%m%d}.csv.gz"
        for i in range(92)
    }

    assert {f.name for f in files} == expected_names

    counts = Counter()

    for path in files:
        with gzip.open(path, "rt", encoding="utf-8") as file:
            reader = csv.DictReader(file)

            assert len(reader.fieldnames) == 16

            for row in reader:
                counts["total"] += 1
                counts[row["event_name"]] += 1

    assert counts["total"] == 4295584
    assert counts["page_view"] == 1350428
    assert counts["purchase"] == 5692

    print("GA4 events: PASS")
    print("Event files:", len(files))
    print("Total events:", counts["total"])


def validate_items():
    path = RAW / "ga4_items" / "ga4_purchase_items.csv.gz"

    with gzip.open(path, "rt", encoding="utf-8") as file:
        reader = csv.DictReader(file)
        assert len(reader.fieldnames) == 15
        count = sum(1 for row in reader)

    assert count == 16003

    print("GA4 purchase items: PASS")
    print("Item rows:", count)


def validate_hillstrom():
    path = RAW / "hillstrom" / "hillstrom.csv"

    with open(path, encoding="utf-8") as file:
        reader = csv.DictReader(file)
        assert len(reader.fieldnames) == 12

        groups = Counter(
            row["segment"] for row in reader
        )

    assert sum(groups.values()) == 64000

    assert groups == {
        "Womens E-Mail": 21387,
        "Mens E-Mail": 21307,
        "No E-Mail": 21306
    }

    print("Hillstrom: PASS")
    print("Customers:", sum(groups.values()))


if __name__ == "__main__":
    validate_events()
    validate_items()
    validate_hillstrom()

    print("\nRAW DATA VALIDATION: SUCCESS")
