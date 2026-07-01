# Insights & Recommendations

A business-oriented read of the AdventureWorks Chocolate (AWC) sales data
(Jan 2021 – Mar 2022). Every figure below is produced by a query in
[`/queries`](../queries); this document adds the interpretation and the
"so what."

---

## Executive summary

- The business is **healthy on revenue but uneven on profit**. Blended gross
  margin is **77.8%**, but individual products range from **27.7% to 98.4%**.
- The biggest opportunity is **margin mix, not volume**: revenue is spread
  almost evenly across products, salespeople, and countries, so the fastest
  profit gains come from shifting emphasis toward high-margin lines rather than
  chasing more sales.
- Two high-revenue products — **Almond Choco** and **Orange Choco** — are
  quietly eroding profitability and should be reviewed before receiving any
  further promotion.
- A **data-quality gap** (inactive salespeople, blank teams) should be cleaned
  up before headcount-based KPIs are trusted.

---

## Headline numbers
- **Total revenue:** ~43.56M across **7,617** transactions
- **Boxes sold:** ~2.90M
- **Blended gross margin:** 77.8%
- **Coverage:** 6 countries, 3 regions, 33 salespeople (25 active), 22 products

---

## Q1 — Are we making money on our top sellers?

Not evenly. Sorting by margin instead of revenue tells a different story:

| Product | Revenue | Gross margin |
|---------|--------:|-------------:|
| White Choc | 1.91M | **98.4%** |
| Caramel Stuffed Bars | 2.01M | **96.4%** |
| 85% Dark Bars | 1.95M | **96.0%** |
| … | | |
| Choco Coated Almonds | 1.98M | 59.6% |
| **Almond Choco** | **2.06M** | **38.1%** |
| **Orange Choco** | **1.90M** | **27.7%** |

Almond Choco is the **3rd-highest seller** yet the **2nd-worst on margin**.
Orange Choco earns barely a quarter on the dollar.

![Gross margin by product](charts/margin_by_product.png)

> **Recommendation:** Review sourcing/pricing on Almond Choco and Orange Choco
> before promoting them further. Lifting Almond Choco's margin to the portfolio
> average on the same revenue would add **~1.2M in gross profit**.

---

## Q2 — Where is the fastest profit win?

Because product revenues are tightly clustered (~2.0M each), the lever is
**mix**. High-margin lines (Caramel Stuffed Bars 96.4%, White Choc 98.4%) return
roughly **2.5× the profit per revenue dollar** of Almond Choco (38.1%).

> **Recommendation:** Redirecting just **10% of Almond Choco's revenue** (~206K)
> toward a Caramel-margin product yields **~120K additional gross profit** with
> zero increase in total sales — a pure margin-mix gain that repeats every period.

---

## Q3 — Which markets carry us, and how exposed are we?

| Region | Revenue | Share |
|--------|--------:|------:|
| APAC | 22.01M | 51% |
| Americas | 14.36M | 33% |
| Europe | 7.19M | 16% |

![Revenue by region](charts/revenue_by_region.png)

Yet at the **country** level the six markets sit within **6% of each other
(7.0M–7.4M)**. Concentration is regional, not national — no single country
failure sinks the year.

> **Recommendation:** Treat the even country split as a resilience asset. Direct
> growth investment at **Europe** (the clear laggard region) rather than
> defending an already-saturated APAC.

---

## Q4 — Are we relying on a few star sellers?

No. Among active salespeople the **top performer out-sells the bottom by only
1.21×** — an unusually flat spread. Teams are similarly close (Delish 13.85M,
Yummies 12.53M, Jucies 10.27M).

> **Recommendation:** Performance is a **system** strength, not a
> person-dependency risk. Coaching should lift the whole band; there is no long
> tail of underperformers to rescue.

---

## Q5 — Can we trust the roster? (data quality)

- **8 of 33 salespeople have no sales at all.**
- **5 salesperson records have a blank team.**

> **Recommendation:** Reconcile the roster before using any per-rep or per-team
> KPI; the inactive 8 and unteamed 5 will distort headcount-based metrics.

---

## Category context

| Category | Revenue | Margin |
|----------|--------:|-------:|
| Bars | 21.75M | 77.3% |
| Bites | 13.98M | 74.6% |
| Other | 7.84M | 85.0% |

![Category mix](charts/category_mix.png)

Bars are the backbone (~half of revenue); the smaller "Other" category quietly
earns the **highest margin (85%)** and may be under-exploited.

---

## Method note

All figures are reproducible: run `python scripts/setup_database.py` to build the
database, then execute the query files in `/queries`, or `python
scripts/make_charts.py` to regenerate every chart from those same queries.
Gross profit is computed as `Amount − (Boxes × Cost_per_box)`.
