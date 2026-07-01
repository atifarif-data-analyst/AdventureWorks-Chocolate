# 🍫 AdventureWorks Chocolate — SQL Data Analysis

A SQL portfolio project analyzing chocolate-bar sales across six countries, built
to demonstrate query skills from **beginner to advanced** level on a realistic
star-schema dataset.

> **Author:** Atif Arif · Assistant Professor of Physics & Data Analyst
> **Tools:** SQL (SQLite-portable), Python (stdlib only)
> **Dataset:** 7,617 sales transactions · Jan 2021 – Mar 2022 · ~43.56M revenue

---

## 📌 What's inside

| Level | File | Covers |
|-------|------|--------|
| Beginner | [`queries/01_beginner.sql`](queries/01_beginner.sql) | `SELECT`, `WHERE`, `ORDER BY`, `DISTINCT`, `LIKE`, `COUNT`, `MIN`/`MAX`, single joins |
| Intermediate | [`queries/02_intermediate.sql`](queries/02_intermediate.sql) | multi-table joins, `GROUP BY`, `HAVING`, subqueries, % of total, margin %, profit calc, data-quality checks |
| Advanced | [`queries/03_advanced.sql`](queries/03_advanced.sql) | window functions (`RANK`, `ROW_NUMBER`, `NTILE`, `LAG`, `AVG OVER`), CTEs, running totals, MoM growth, pivot via conditional aggregation |

**31 fully runnable queries**, every one validated against the data — and each
tied to a business question, not just a syntax demo.

📄 A formatted PDF of all queries with sample results is in
[`docs/AdventureWorks_Chocolate_SQL_Query_Notes.pdf`](docs/AdventureWorks_Chocolate_SQL_Query_Notes.pdf).

---

## 🗂️ Dataset & schema

A classic star schema: one fact table (`sales`) and three dimensions
(`geo`, `people`, `products`).

```mermaid
erDiagram
    GEO ||--o{ SALES : "located in"
    PEOPLE ||--o{ SALES : "sold by"
    PRODUCTS ||--o{ SALES : "of product"
```

Full column-level documentation and an ER diagram are in
[`docs/schema.md`](docs/schema.md).

---

## 🚀 Quick start

Clone the repo and build the local SQLite database from the CSVs (no
dependencies beyond Python's standard library):

```bash
git clone https://github.com/<your-username>/adventureworks-chocolate.git
cd adventureworks-chocolate
python scripts/setup_database.py
```

Then run any query file. With the SQLite CLI:

```bash
sqlite3 data/awc.db < queries/02_intermediate.sql
```

No SQLite CLI installed? Run a file with Python instead:

```bash
python -c "import sqlite3; print(sqlite3.connect('data/awc.db').executescript(open('queries/02_intermediate.sql').read()))"
```

Or open `data/awc.db` in DBeaver, DataGrip, or any SQLite client and run
queries interactively.

---

## 📊 Selected findings

- Blended gross margin is **77.8%**, but products range from **27.7% to 98.4%** —
  profitability, not revenue, is where the decisions are.
- **Almond Choco & Orange Choco** are high-revenue but low-margin; closing Almond
  Choco's margin gap alone is worth **~1.2M in gross profit**.
- **APAC drives 51%** of revenue, yet the six countries sit within **6%** of each
  other — regional concentration, national resilience.
- The **top salesperson out-sells the bottom by just 1.21×** — performance is a
  system strength, not a star-dependency risk.

See the full reasoning in **[Business questions answered](#-business-questions-answered)**
below and the write-up in [`docs/insights.md`](docs/insights.md).

---

## 📈 Visuals

Charts are generated directly from the SQL query outputs via
[`scripts/make_charts.py`](scripts/make_charts.py) — fully reproducible.

| Revenue by region | Category mix |
|---|---|
| ![Revenue by region](docs/charts/revenue_by_region.png) | ![Category mix](docs/charts/category_mix.png) |

![Monthly revenue trend](docs/charts/monthly_trend.png)

![Revenue vs gross profit](docs/charts/revenue_vs_profit.png)

> The last chart is the key analytical point: the highest-revenue products are
> **not** the highest-profit ones once box cost is subtracted.

![Gross margin by product](docs/charts/margin_by_product.png)

> Sorting by **margin** instead of revenue exposes the real problem children —
> Orange Choco and Almond Choco sell well but earn far below the 78% portfolio
> average (shown by the dashed line).

---

## 💼 Business questions answered

This project isn't a syntax showcase — each query exists to answer a question a
sales or category manager would actually ask. Figures below are computed by the
queries in [`/queries`](queries); the reasoning is written up in
[`docs/insights.md`](docs/insights.md).

### Q1 — "Our revenue looks healthy. Are we actually making money on our top sellers?"
Not evenly. Blended gross margin is **77.8%**, but it swings from **27.7%
(Orange Choco)** to **98.4% (White Choc)**. Two high-revenue products —
**Almond Choco (38.1%)** and **Orange Choco (27.7%)** — sit near the bottom on
margin. Almond Choco is the 3rd-highest seller yet the 2nd-*worst* on margin.
> **Recommendation:** Re-examine sourcing or pricing on Almond Choco and Orange
> Choco before spending another rupee promoting them. Closing Almond Choco's
> margin gap to the portfolio average alone would add **~1.2M in gross profit**
> on the same revenue.

### Q2 — "If we shift promotion budget, where's the fastest profit win?"
Caramel Stuffed Bars (**96.4%** margin) and White Choc (**98.4%**) earn roughly
**2.5× the profit per revenue dollar** of Almond Choco. Because unit revenues
across products are tightly clustered (~2.0M each), the lever is *mix*, not
volume.
> **Recommendation:** Redirecting just **10% of Almond Choco's revenue** toward a
> Caramel-margin product converts to **~120K additional gross profit** with no
> increase in total sales — a pure margin-mix gain.

### Q3 — "Which markets carry us, and how exposed are we?"
**APAC = 51%** of revenue, Americas 33%, Europe 16% — but at the country level
the six markets are **within 6% of each other (7.0M–7.4M)**. Concentration is
regional, not national.
> **Recommendation:** The even country split is a *resilience asset* — no single
> market failure sinks the year. Growth investment should target Europe (the
> clear laggard region) rather than defending already-saturated APAC.

### Q4 — "Are we relying on a few star sellers?"
No. Across the active salesforce, the **top performer out-sells the bottom by
only 1.21×** — an unusually flat distribution that points to consistent process
over individual heroics.
> **Recommendation:** Performance is a *system* strength, not a person-dependency
> risk. Coaching should aim to lift the whole band, since there's no long tail of
> underperformers to rescue.

### Q5 (data quality) — "Can we trust the salesperson roster?"
**8 of 33 salespeople have no sales at all**, and **5 records have a blank team**.
Surfacing this is part of the analysis.
> **Recommendation:** Reconcile the roster before using headcount-based metrics;
> the inactive 8 and the unteamed 5 will distort any per-rep or per-team KPI.

---


## 🛠️ Skills demonstrated

- Relational modelling and reading a star schema
- Aggregation, filtering, and grouping at increasing complexity
- Subqueries (scalar, correlated) and CTEs
- Window functions for ranking, running totals, and period-over-period growth
- Translating business questions into SQL and SQL output into insight
- Writing portable SQL with documented dialect differences

---

## 📁 Repository structure

```
adventureworks-chocolate/
├── README.md
├── LICENSE
├── requirements.txt
├── .gitignore
├── data/
│   ├── geo.csv
│   ├── people.csv
│   ├── products.csv
│   ├── sales.csv
│   └── awc.db                 # generated by setup_database.py
├── queries/
│   ├── 01_beginner.sql
│   ├── 02_intermediate.sql
│   └── 03_advanced.sql
├── scripts/
│   ├── setup_database.py       # builds data/awc.db from the CSVs
│   └── make_charts.py          # regenerates docs/charts/ from the database
└── docs/
    ├── schema.md
    ├── data_dictionary.md
    ├── insights.md
    ├── charts/                 # PNG visuals used in the README
    └── AdventureWorks_Chocolate_SQL_Query_Notes.pdf
```

---

## 📝 Notes

Queries are written in SQLite so the project runs with zero setup, and are
portable to PostgreSQL, SQL Server, and MySQL 8+. Dialect differences (mainly
date formatting) are documented in [`docs/schema.md`](docs/schema.md).

---

## 📄 License

Released under the MIT License — see [`LICENSE`](LICENSE).
