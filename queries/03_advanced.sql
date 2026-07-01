-- ============================================================
-- AdventureWorks Chocolate (AWC) — Advanced SQL Queries
-- Author: Atif Arif
-- Tables: geo, people, products, sales
-- Dialect: SQLite (portable to PostgreSQL / SQL Server / MySQL 8+)
-- ============================================================

-- A1. Rank salespeople by revenue within their team (window)
SELECT Team, Salesperson, Revenue,
       RANK() OVER (PARTITION BY Team ORDER BY Revenue DESC) AS TeamRank
FROM (
  SELECT p.Team, p.Salesperson, SUM(s.Amount) AS Revenue
  FROM sales s JOIN people p ON s.SPID=p.SPID
  GROUP BY p.SPID, p.Team, p.Salesperson
) t ORDER BY Team, TeamRank;

-- A2. Running (cumulative) monthly revenue
WITH m AS (
  SELECT strftime('%Y-%m', SaleDate) AS Month, SUM(Amount) AS Revenue
  FROM sales GROUP BY Month
)
SELECT Month, ROUND(Revenue,2) AS Revenue,
       ROUND(SUM(Revenue) OVER (ORDER BY Month),2) AS CumulativeRevenue
FROM m ORDER BY Month;

-- A3. Month-over-month growth %
WITH m AS (
  SELECT strftime('%Y-%m', SaleDate) AS Month, SUM(Amount) AS Revenue
  FROM sales GROUP BY Month
)
SELECT Month, ROUND(Revenue,2) AS Revenue,
       ROUND(LAG(Revenue) OVER (ORDER BY Month),2) AS PrevMonth,
       ROUND(100.0*(Revenue - LAG(Revenue) OVER (ORDER BY Month))/LAG(Revenue) OVER (ORDER BY Month),2) AS MoM_Pct
FROM m ORDER BY Month;

-- A4. Top product per region (window + filter)
SELECT Region, Product, Revenue FROM (
  SELECT g.Region, pr.Product, SUM(s.Amount) AS Revenue,
         ROW_NUMBER() OVER (PARTITION BY g.Region ORDER BY SUM(s.Amount) DESC) AS rn
  FROM sales s JOIN geo g ON s.GeoID=g.GeoID JOIN products pr ON s.PID=pr.PID
  GROUP BY g.Region, pr.Product
) WHERE rn=1;

-- A5. Each salesperson's revenue vs team average (window AVG)
SELECT Salesperson, Team, ROUND(Revenue,2) AS Revenue,
       ROUND(AVG(Revenue) OVER (PARTITION BY Team),2) AS TeamAvg,
       ROUND(Revenue - AVG(Revenue) OVER (PARTITION BY Team),2) AS DiffFromAvg
FROM (
  SELECT p.SPID, p.Salesperson, p.Team, SUM(s.Amount) AS Revenue
  FROM sales s JOIN people p ON s.SPID=p.SPID GROUP BY p.SPID, p.Salesperson, p.Team
) ORDER BY Team, Revenue DESC;

-- A6. Revenue quartiles (NTILE) across all deals
SELECT Salesperson, ROUND(Revenue,2) AS Revenue,
       NTILE(4) OVER (ORDER BY Revenue DESC) AS Quartile
FROM (
  SELECT p.Salesperson, SUM(s.Amount) AS Revenue
  FROM sales s JOIN people p ON s.SPID=p.SPID GROUP BY p.SPID, p.Salesperson
) ORDER BY Revenue DESC;

-- A7. Pivot: revenue by region (rows) across categories (cols) using conditional aggregation
SELECT g.Region,
  ROUND(SUM(CASE WHEN pr.Category='Bars'   THEN s.Amount ELSE 0 END),0) AS Bars,
  ROUND(SUM(CASE WHEN pr.Category='Bites'  THEN s.Amount ELSE 0 END),0) AS Bites,
  ROUND(SUM(CASE WHEN pr.Category='Other'  THEN s.Amount ELSE 0 END),0) AS Other,
  ROUND(SUM(s.Amount),0) AS Total
FROM sales s JOIN geo g ON s.GeoID=g.GeoID JOIN products pr ON s.PID=pr.PID
GROUP BY g.Region ORDER BY Total DESC;

-- A8. Contribution of top product to each salesperson's total (correlated)
WITH sp_prod AS (
  SELECT s.SPID, s.PID, SUM(s.Amount) AS prod_rev
  FROM sales s GROUP BY s.SPID, s.PID
)
SELECT p.Salesperson, pr.Product AS TopProduct, ROUND(sp.prod_rev,2) AS ProductRev,
       ROUND(100.0*sp.prod_rev/(SELECT SUM(prod_rev) FROM sp_prod x WHERE x.SPID=sp.SPID),2) AS PctOfSPTotal
FROM sp_prod sp
JOIN people p ON sp.SPID=p.SPID
JOIN products pr ON sp.PID=pr.PID
WHERE sp.prod_rev = (SELECT MAX(prod_rev) FROM sp_prod y WHERE y.SPID=sp.SPID)
ORDER BY ProductRev DESC;

-- A9. Days with revenue above overall daily average (CTE + subquery)
WITH daily AS (
  SELECT date(SaleDate) AS d, SUM(Amount) AS rev FROM sales GROUP BY d
)
SELECT d AS HighDay, ROUND(rev,2) AS Revenue FROM daily
WHERE rev > (SELECT AVG(rev) FROM daily)
ORDER BY rev DESC LIMIT 15;

-- A10. Best month for each salesperson (window ROW_NUMBER over months)
SELECT Salesperson, BestMonth, ROUND(Revenue,2) AS Revenue FROM (
  SELECT p.Salesperson, strftime('%Y-%m', s.SaleDate) AS BestMonth, SUM(s.Amount) AS Revenue,
         ROW_NUMBER() OVER (PARTITION BY p.SPID ORDER BY SUM(s.Amount) DESC) AS rn
  FROM sales s JOIN people p ON s.SPID=p.SPID
  GROUP BY p.SPID, p.Salesperson, BestMonth
) WHERE rn=1 ORDER BY Revenue DESC;

-- A11. Margin-mix opportunity: rank products by margin and flag below-average
--      lines (Q1/Q2 — where to rebalance promotion for profit)
WITH prod AS (
  SELECT pr.Product,
         SUM(s.Amount) AS Revenue,
         SUM(s.Amount) - SUM(s.Boxes*pr.Cost_per_box) AS Profit,
         100.0*(SUM(s.Amount) - SUM(s.Boxes*pr.Cost_per_box))/SUM(s.Amount) AS MarginPct
  FROM sales s JOIN products pr ON s.PID=pr.PID
  GROUP BY pr.PID, pr.Product
)
SELECT Product,
       ROUND(Revenue) AS Revenue,
       ROUND(Profit)  AS Profit,
       ROUND(MarginPct,1) AS MarginPct,
       ROUND(AVG(MarginPct) OVER (),1) AS PortfolioAvgMargin,
       CASE WHEN MarginPct < AVG(MarginPct) OVER () THEN 'BELOW - review' ELSE 'above' END AS Flag,
       RANK() OVER (ORDER BY MarginPct DESC) AS MarginRank
FROM prod
ORDER BY MarginPct ASC;
