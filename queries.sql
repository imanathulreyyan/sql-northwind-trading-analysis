-- ============================================================
-- Northwind Trading Analysis: SQL queries (SQLite)
-- Author: Imanathul Reyyan
-- Business question: Which products, suppliers and employees perform best?
-- Revenue = UnitPrice * Quantity * (1 - Discount), from "Order Details"
-- ============================================================


-- Query 1: Data check. How many rows are in each main table?
SELECT 'Orders' AS table_name, COUNT(*) AS row_count FROM Orders
UNION ALL SELECT 'Order Details', COUNT(*) FROM "Order Details"
UNION ALL SELECT 'Products', COUNT(*) FROM Products
UNION ALL SELECT 'Suppliers', COUNT(*) FROM Suppliers
UNION ALL SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL SELECT 'Categories', COUNT(*) FROM Categories;


-- Query 2: Sales overview. Orders, revenue, average order value and date range.
SELECT COUNT(DISTINCT o.OrderID) AS orders,
       COUNT(DISTINCT o.CustomerID) AS customers_who_ordered,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)) / COUNT(DISTINCT o.OrderID), 2) AS avg_order_value,
       MIN(o.OrderDate) AS first_order,
       MAX(o.OrderDate) AS last_order
FROM Orders o
JOIN "Order Details" d ON d.OrderID = o.OrderID;


-- Query 3: Top 10 products by revenue.
SELECT p.ProductName,
       c.CategoryName,
       SUM(d.Quantity) AS units_sold,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(100.0 * SUM(d.UnitPrice * d.Quantity * (1 - d.Discount))
             / (SELECT SUM(UnitPrice * Quantity * (1 - Discount)) FROM "Order Details"), 1) AS pct_of_revenue
FROM "Order Details" d
JOIN Products p ON p.ProductID = d.ProductID
JOIN Categories c ON c.CategoryID = p.CategoryID
GROUP BY p.ProductID
ORDER BY revenue DESC
LIMIT 10;


-- Query 4: Revenue by category.
SELECT c.CategoryName,
       COUNT(DISTINCT p.ProductID) AS products,
       SUM(d.Quantity) AS units_sold,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(100.0 * SUM(d.UnitPrice * d.Quantity * (1 - d.Discount))
             / (SELECT SUM(UnitPrice * Quantity * (1 - Discount)) FROM "Order Details"), 1) AS pct_of_revenue
FROM "Order Details" d
JOIN Products p ON p.ProductID = d.ProductID
JOIN Categories c ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryID
ORDER BY revenue DESC;


-- Query 5: Top 10 suppliers by revenue.
SELECT s.CompanyName AS supplier,
       s.Country,
       COUNT(DISTINCT p.ProductID) AS products_supplied,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue
FROM "Order Details" d
JOIN Products p ON p.ProductID = d.ProductID
JOIN Suppliers s ON s.SupplierID = p.SupplierID
GROUP BY s.SupplierID
ORDER BY revenue DESC
LIMIT 10;


-- Query 6: Employee performance. Orders, revenue and rank by revenue.
SELECT e.FirstName || ' ' || e.LastName AS employee,
       e.Title,
       COUNT(DISTINCT o.OrderID) AS orders,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)) / COUNT(DISTINCT o.OrderID), 2) AS avg_order_value,
       RANK() OVER (ORDER BY SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)) DESC) AS revenue_rank
FROM Employees e
JOIN Orders o ON o.EmployeeID = e.EmployeeID
JOIN "Order Details" d ON d.OrderID = o.OrderID
GROUP BY e.EmployeeID
ORDER BY revenue DESC;


-- Query 7: Monthly revenue with month-over-month change (CTE and LAG window function).
WITH monthly AS (
    SELECT STRFTIME('%Y-%m', o.OrderDate) AS month,
           ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue
    FROM Orders o
    JOIN "Order Details" d ON d.OrderID = o.OrderID
    GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS previous_month,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS pct_change
FROM monthly
ORDER BY month;


-- Query 8: Top 10 customers by revenue.
SELECT c.CompanyName AS customer,
       c.Country,
       COUNT(DISTINCT o.OrderID) AS orders,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(100.0 * SUM(d.UnitPrice * d.Quantity * (1 - d.Discount))
             / (SELECT SUM(UnitPrice * Quantity * (1 - Discount)) FROM "Order Details"), 1) AS pct_of_revenue
FROM Customers c
JOIN Orders o ON o.CustomerID = c.CustomerID
JOIN "Order Details" d ON d.OrderID = o.OrderID
GROUP BY c.CustomerID
ORDER BY revenue DESC
LIMIT 10;


-- Query 9: Customer spending groups (CTE and NTILE window function).
-- Group 1 = top 25% of customers by revenue, group 4 = bottom 25%.
WITH customer_revenue AS (
    SELECT o.CustomerID,
           SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)) AS revenue
    FROM Orders o
    JOIN "Order Details" d ON d.OrderID = o.OrderID
    GROUP BY o.CustomerID
),
grouped AS (
    SELECT CustomerID, revenue, NTILE(4) OVER (ORDER BY revenue DESC) AS spending_group
    FROM customer_revenue
)
SELECT spending_group,
       COUNT(*) AS customers,
       ROUND(SUM(revenue), 2) AS revenue,
       ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM customer_revenue), 1) AS pct_of_revenue
FROM grouped
GROUP BY spending_group
ORDER BY spending_group;


-- Query 10: Top 10 countries by revenue (customer country).
SELECT c.Country,
       COUNT(DISTINCT c.CustomerID) AS customers,
       COUNT(DISTINCT o.OrderID) AS orders,
       ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue,
       ROUND(100.0 * SUM(d.UnitPrice * d.Quantity * (1 - d.Discount))
             / (SELECT SUM(UnitPrice * Quantity * (1 - Discount)) FROM "Order Details"), 1) AS pct_of_revenue
FROM Customers c
JOIN Orders o ON o.CustomerID = c.CustomerID
JOIN "Order Details" d ON d.OrderID = o.OrderID
GROUP BY c.Country
ORDER BY revenue DESC
LIMIT 10;


-- Query 11: Shipper performance. Shipping time and late shipments.
-- Late = shipped after the required date. Orders not yet shipped are left out.
SELECT sh.CompanyName AS shipper,
       COUNT(*) AS shipped_orders,
       ROUND(AVG(JULIANDAY(o.ShippedDate) - JULIANDAY(o.OrderDate)), 1) AS avg_days_to_ship,
       SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN o.ShippedDate > o.RequiredDate THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late,
       ROUND(AVG(o.Freight), 2) AS avg_freight
FROM Orders o
JOIN Shippers sh ON sh.ShipperID = o.ShipVia
WHERE o.ShippedDate IS NOT NULL
GROUP BY sh.ShipperID
ORDER BY pct_late DESC;


-- Query 12: Discount impact. Do discounted order lines sell more units?
SELECT CASE WHEN Discount > 0 THEN 'Discounted' ELSE 'Full price' END AS price_type,
       COUNT(*) AS order_lines,
       ROUND(AVG(Quantity), 1) AS avg_units_per_line,
       ROUND(SUM(UnitPrice * Quantity * (1 - Discount)), 2) AS revenue,
       ROUND(SUM(UnitPrice * Quantity * Discount), 2) AS discount_given
FROM "Order Details"
GROUP BY price_type;


-- Query 13: Top 3 products in each category (RANK window function).
WITH product_revenue AS (
    SELECT c.CategoryName,
           p.ProductName,
           ROUND(SUM(d.UnitPrice * d.Quantity * (1 - d.Discount)), 2) AS revenue
    FROM "Order Details" d
    JOIN Products p ON p.ProductID = d.ProductID
    JOIN Categories c ON c.CategoryID = p.CategoryID
    GROUP BY p.ProductID
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY CategoryName ORDER BY revenue DESC) AS rank_in_category
    FROM product_revenue
)
SELECT CategoryName, rank_in_category, ProductName, revenue
FROM ranked
WHERE rank_in_category <= 3
ORDER BY CategoryName, rank_in_category;


-- Query 14: Products to reorder. Stock plus units on order is at or below the reorder level.
-- Discontinued products are left out.
SELECT p.ProductName,
       s.CompanyName AS supplier,
       p.UnitsInStock,
       p.UnitsOnOrder,
       p.ReorderLevel
FROM Products p
JOIN Suppliers s ON s.SupplierID = p.SupplierID
WHERE p.Discontinued = '0'
  AND p.UnitsInStock + p.UnitsOnOrder <= p.ReorderLevel
ORDER BY p.UnitsInStock;


-- Query 15: Customers who never placed an order (LEFT JOIN).
SELECT c.CustomerID, c.CompanyName, c.Country
FROM Customers c
LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
WHERE o.OrderID IS NULL;
