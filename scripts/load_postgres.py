from pathlib import Path
import pandas as pd
import psycopg
from psycopg import sql

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data/processed"

EXPECTED = {
    "events": 4295584,
    "orders": 4436,
    "order_items": 13176,
    "hillstrom": 64000
}


def load_dataframe(cur, table, df):

    columns = [
        row[0] for row in cur.execute(
            """
            SELECT column_name
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = %s
            ORDER BY ordinal_position
            """,
            (table,)
        ).fetchall()
    ]

    df = df[columns]

    statement = sql.SQL(
        "COPY {} ({}) FROM STDIN"
    ).format(
        sql.Identifier("public", table),
        sql.SQL(", ").join(
            map(sql.Identifier, columns)
        )
    )

    with cur.copy(statement) as copy:

        for row in df.itertuples(
            index=False, name=None
        ):

            clean_row = tuple(
                None if pd.isna(value)
                else value
                for value in row
            )

            copy.write_row(clean_row)

    return len(df)


def main():

    with psycopg.connect(
        "dbname=product_growth_lab"
    ) as conn:

        with conn.cursor() as cur:

            for table in EXPECTED:

                cur.execute(
                    sql.SQL(
                        "SELECT EXISTS (SELECT 1 FROM {})"
                    ).format(
                        sql.Identifier("public", table)
                    )
                )

                if cur.fetchone()[0]:
                    raise RuntimeError(
                        f"Table {table} is not empty"
                    )

            files = sorted(
                (DATA / "ga4_events").glob(
                    "events_*.parquet"
                )
            )

            assert len(files) == 92

            total = 0

            for number, path in enumerate(
                files, start=1
            ):

                df = pd.read_parquet(path)

                total += load_dataframe(
                    cur, "events", df
                )

                print(
                    f"[{number}/92] "
                    f"Events loaded: {total}",
                    flush=True
                )

            orders = pd.read_parquet(
                DATA / "transactions/transactions_clean.parquet"
            )

            load_dataframe(cur, "orders", orders)

            items = pd.read_parquet(
                DATA / "ga4_items/order_items_clean.parquet"
            )

            load_dataframe(cur, "order_items", items)

            hillstrom = pd.read_csv(
                ROOT / "data/raw/hillstrom/hillstrom.csv"
            )

            load_dataframe(cur, "hillstrom", hillstrom)

            print("\nDATABASE VALIDATION")

            for table, expected in EXPECTED.items():

                cur.execute(
                    sql.SQL(
                        "SELECT COUNT(*) FROM {}"
                    ).format(
                        sql.Identifier("public", table)
                    )
                )

                actual = cur.fetchone()[0]

                assert actual == expected, (
                    f"{table}: {actual} != {expected}"
                )

                print(f"{table}: {actual} — PASS")

        conn.commit()

    print("\nPOSTGRESQL DATA LOADING: SUCCESS")


if __name__ == "__main__":
    main()
