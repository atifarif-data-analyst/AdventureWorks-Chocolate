# Key Insights

These findings come directly from running the queries in `/queries` against the
Adventure Chocolate Works (AWC) dataset (Jan 2021 – Mar 2022). Figures are in the dataset's currency units.

## Headline numbers
- **Total revenue:** ~43.56M across **7,617** transactions
- **Boxes sold:** ~2.90M
- **Coverage:** 6 countries, 3 regions, 33 salespeople, 22 products

## Revenue by region (query I1)
| Region | Revenue | Share |
|--------|--------:|------:|
| APAC | 22.01M | 51% |
| Americas | 14.36M | 33% |
| Europe | 7.19M | 16% |

APAC alone drives over half of all revenue.

![Revenue by region](charts/revenue_by_region.png)

## Revenue is remarkably even across countries (query I8)
The six countries are tightly clustered between **7.01M and 7.44M** — New Zealand
leads, USA trails, but the spread is under 6%. No single market dominates, which
points to a balanced distribution strategy rather than reliance on one geography.

## Category mix (query I3)
| Category | Revenue |
|----------|--------:|
| Bars | 21.75M |
| Bites | 13.98M |
| Other | 7.84M |

Bars are the backbone of the business at roughly half of total revenue.

## Top products by revenue (query I3 / A4)
1. After Nines — 2.11M
2. Raspberry Choco — 2.09M
3. Almond Choco — 2.06M

## Top products by gross profit (query I7)
Ranking shifts once cost is considered:
1. Caramel Stuffed Bars — 1.94M
2. White Choc — 1.88M
3. 85% Dark Bars — 1.87M

The highest-revenue products are **not** the most profitable — a classic case
for looking past top-line sales when deciding what to promote.

![Revenue vs gross profit](charts/revenue_vs_profit.png)

## Top salespeople (query I2 / A1)
1. Wilone O'Kielt — 1.91M
2. Gunar Cockshoot — 1.90M
3. Roddy Speechley — 1.89M

Like the geographies, top performers are clustered closely, suggesting consistent
team performance rather than dependence on a few star sellers.

## Analytical takeaways
- **Promote on margin, not just revenue** — the profit leaderboard reorders the
  revenue leaderboard.
- **APAC is the growth engine** but the even country split is a resilience asset.
- **Bars carry the portfolio**; Bites are a solid second pillar worth protecting.
