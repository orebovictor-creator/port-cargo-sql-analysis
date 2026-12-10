"""Build the SQLite database from the CSV files and run every query.

Usage:  python run_all.py
Writes: cargo.db and one CSV per query in results/. Standard library only.
"""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).parent
TABLES = ["dim_cargo_type", "dim_shipping_line", "dim_customer", "ref_country_alias", "vessel_call", "stg_manifest"]


def main():
    db = ROOT / "cargo.db"
    db.unlink(missing_ok=True)
    con = sqlite3.connect(db)
    con.executescript((ROOT / "sql" / "00_schema.sql").read_text(encoding="utf-8"))
    for table in TABLES:
        with open(ROOT / "data" / f"{table}.csv", newline="", encoding="utf-8") as f:
            reader = csv.reader(f)
            header = next(reader)
            marks = ",".join("?" * len(header))
            con.executemany(f"INSERT INTO {table} ({','.join(header)}) VALUES ({marks})", reader)
    con.executescript((ROOT / "sql" / "01_clean_view.sql").read_text(encoding="utf-8"))
    con.commit()

    (ROOT / "results").mkdir(exist_ok=True)
    for path in sorted((ROOT / "sql").glob("[0-9]*.sql")):
        if path.name[:2] in ("00", "01"):
            continue
        cur = con.execute(path.read_text(encoding="utf-8").strip().rstrip(";"))
        rows = cur.fetchall()
        with open(ROOT / "results" / f"{path.stem}.csv", "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow([d[0] for d in cur.description])
            w.writerows(rows)
        print(f"{path.name}: {len(rows)} rows")
    con.close()


if __name__ == "__main__":
    main()
