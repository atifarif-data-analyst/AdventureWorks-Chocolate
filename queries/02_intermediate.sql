-- ============================================================
-- AdventureWorks Chocolate (AWC) — Intermediate SQL Queries
-- Author: Atif Arif
-- Tables: geo, people, products, sales
-- Dialect: SQLite (portable to PostgreSQL / SQL Server / MySQL 8+)
-- ============================================================

-- I1. Total sales amount by region
SELECT g.Region, ROUND(SUM(s.Amount),2) AS TotalSales
FROM sales s JOIN geo g ON s.GeoID=g.GeoID
GROUP BY g.Region ORDER BY TotalSales DESC;

-- I2. Top 10 salespeople by revenue
SELECT p.Salesperson, p.Team, ROUND(SUM(s.Amount),2) AS Revenue
FROM sales s JOIN people p ON s.SPID=p.SPID
GROUP BY p.SPID, p.Salesperson, p.Team
ORDER BY Revenue DESC LIMIT 10;

-- I3. Revenue and boxes by product category
SELECT pr.Category, ROUND(SUM(s.Amount),2) AS Revenue, SUM(s.Boxes) AS Boxes
FROM sales s JOIN products pr ON s.PID=pr.PID
GROUP BY pr.Category ORDER BY Revenue DESC;

-- I4. Average revenue per sale by team
SELECT p.Team, COUNT(*) AS Deals, ROUND(AVG(s.Amount),2) AS AvgDealValue
FROM sales s JOIN people p ON s.SPID=p.SPID
GROUP BY p.Team ORDER BY AvgDealValue DESC;

-- I5. Monthly revenue trend
SELECT strftime('%Y-%m', SaleDate) AS Month, ROUND(SUM(Amount),2) AS Revenue, SUM(Boxes) AS Boxes
FROM sales GROUP BY Month ORDER BY Month;

-- I6. Categories with revenue above the average category revenue
SELECT pr.Category, ROUND(SUM(s.Amount),2) AS Revenue
FROM sales s JOIN products pr ON s.PID=pr.PID
GROUP BY pr.Category
HAVING SUM(s.Amount) > (
  SELECT AVG(catrev) FROM (
    SELECT SUM(s2.Amount) AS catrev FROM sales s2 JOIN products p2 ON s2.PID=p2.PID GROUP BY p2.Category
  )
) ORDER BY Revenue DESC;

-- I7. Estimated gross profit by product (Amount - Boxes*Cost_per_box)
SELECT pr.Product, ROUND(SUM(s.Amount),2) AS Revenue,
       ROUND(SUM(s.Boxes*pr.Cost_per_box),2) AS Cost,
       ROUND(SUM(s.Amount) - SUM(s.Boxes*pr.Cost_per_box),2) AS GrossProfit
FROM sales s JOIN products pr ON s.PID=pr.PID
GROUP BY pr.PID, pr.Product ORDER BY GrossProfit DESC;

-- I8. Revenue by country with share of grand total
SELECT g.Geo,
       ROUND(SUM(s.Amount),2) AS Revenue,
       ROUND(100.0*SUM(s.Amount)/(SELECT SUM(Amount) FROM sales),2) AS PctOfTotal
FROM sales s JOIN geo g ON s.GeoID=g.GeoID
GROUP BY g.Geo ORDER BY Revenue DESC;

-- I9. Salespeople with no sales in 'Bars' category
SELECT p.Salesperson FROM people p
WHERE p.SPID NOT IN (
  SELECT DISTINCT s.SPID FROM sales s JOIN products pr ON s.PID=pr.PID WHERE pr.Category='Bars'
) ORDER BY p.Salesperson;

-- I10. Gross margin % by product (Q1: which sellers actually make money)
SELECT pr.Product,
       ROUND(SUM(s.Amount),2) AS Revenue,
       ROUND(100.0*(SUM(s.Amount) - SUM(s.Boxes*pr.Cost_per_box))/SUM(s.Amount),1) AS MarginPct
FROM sales s JOIN products pr ON s.PID=pr.PID
GROUP BY pr.PID, pr.Product
ORDER BY MarginPct ASC;

-- I11. Data quality: salespeople on the roster with zero sales
SELECT p.Salesperson, p.SPID, p.Team
FROM people p
LEFT JOIN sales s ON p.SPID = s.SPID
WHERE s.SPID IS NULL
ORDER BY p.SPID;

-- I12. Data quality: records with a missing team
SELECT Salesperson, SPID, Location
FROM people
WHERE Team IS NULL OR TRIM(Team) = ''
ORDER BY SPID;

