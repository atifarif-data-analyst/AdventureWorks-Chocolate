-- ============================================================
-- Adventure Chocolate Works (AWC) — Beginner SQL Queries
-- Author: Atif Arif
-- Tables: geo, people, products, sales
-- Dialect: SQLite (portable to PostgreSQL / SQL Server / MySQL 8+)
-- ============================================================

-- B1. View all salespeople
SELECT * FROM people;

-- B2. List distinct product categories
SELECT DISTINCT Category FROM products;

-- B3. All sales in a single country (India), latest first
SELECT s.* FROM sales s JOIN geo g ON s.GeoID=g.GeoID
WHERE g.Geo='India' ORDER BY s.SaleDate DESC;

-- B4. Products costing more than 5 per box
SELECT Product, Category, Cost_per_box FROM products
WHERE Cost_per_box > 5 ORDER BY Cost_per_box DESC;

-- B5. Count of salespeople per team
SELECT Team, COUNT(*) AS NumPeople FROM people GROUP BY Team ORDER BY NumPeople DESC;

-- B6. Total amount, boxes and customers overall
SELECT ROUND(SUM(Amount),2) AS TotalAmount, SUM(Boxes) AS TotalBoxes, SUM(Customers) AS TotalCustomers FROM sales;

-- B7. Products whose name contains 'Dark'
SELECT Product, Category FROM products WHERE Product LIKE '%Dark%';

-- B8. Cheapest and most expensive product cost
SELECT MIN(Cost_per_box) AS Cheapest, MAX(Cost_per_box) AS Dearest FROM products;

-- ========== INTERMEDIATE ==========
