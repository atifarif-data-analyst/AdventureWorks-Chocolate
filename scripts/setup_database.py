"""
setup_database.py
-----------------
Builds a local SQLite database (awc.db) from the four Adventure Chocolate Works CSV files
so the queries in /queries can be run end-to-end.

Usage:
    python scripts/setup_database.py

Requires only the Python standard library.
Author: Atif Arif
"""
import csv
import os
import sqlite3

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DATA = os.path.join(ROOT, "data")
DB = os.path.join(DATA, "awc.db")

SCHEMA = """
DROP TABLE IF EXISTS geo;
DROP TABLE IF EXISTS people;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS sales;

CREATE TABLE geo (
    GeoID  TEXT PRIMARY KEY,
    Geo    TEXT,
    Region TEXT
);

CREATE TABLE people (
    Salesperson TEXT,
    SPID        TEXT PRIMARY KEY,
    Team        TEXT,
    Location    TEXT
);

CREATE TABLE products (
    PID          TEXT PRIMARY KEY,
    Product      TEXT,
    Category     TEXT,
    Size         TEXT,
    Cost_per_box REAL
);

CREATE TABLE sales (
    SPID      TEXT REFERENCES people(SPID),
    GeoID     TEXT REFERENCES geo(GeoID),
    PID       TEXT REFERENCES products(PID),
    SaleDate  TEXT,
    Amount    REAL,
    Customers INTEGER,
    Boxes     INTEGER
);
"""

LOADERS = {
    "geo.csv":      ("geo", 3),
    "people.csv":   ("people", 4),
    "products.csv": ("products", 5),
    "sales.csv":    ("sales", 7),
}


def load(cur, path, table, ncols):
    with open(path, newline="", encoding="utf-8") as fh:
        reader = csv.reader(fh, delimiter=";")
        next(reader)  # skip header
        rows = [tuple(x.strip() for x in r) for r in reader if r]
    cur.executemany(
        f"INSERT INTO {table} VALUES ({','.join('?' * ncols)})", rows
    )
    return len(rows)


def main():
    con = sqlite3.connect(DB)
    cur = con.cursor()
    cur.executescript(SCHEMA)
    for fname, (table, ncols) in LOADERS.items():
        n = load(cur, os.path.join(DATA, fname), table, ncols)
        print(f"  loaded {n:>5} rows into {table}")
    con.commit()
    total = cur.execute("SELECT ROUND(SUM(Amount)) FROM sales").fetchone()[0]
    print(f"\nDatabase built at: {DB}")
    print(f"Total sales amount: {total:,.0f}")
    con.close()


if __name__ == "__main__":
    main()
