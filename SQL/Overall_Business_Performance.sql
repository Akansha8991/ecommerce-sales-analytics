Create Database ecommerce_analytics;

Use ecommerce_analytics;

Create Table customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName VARCHAR(100),
    City VARCHAR(100),
    CustomerSegment VARCHAR(50),
    SignupDate DATE
);

Create Table products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(150),
    Category VARCHAR(100),
    UnitPrice DECIMAL(10,2)
);

Create Table customer_orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    OrderDate DATE,
    OrderStatus VARCHAR(30),
    PaymentMethod VARCHAR(50),

    FOREIGN KEY (CustomerID)
        REFERENCES customers(CustomerID)
);


Create Table order_details (
    OrderDetailID INT PRIMARY KEY,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    DiscountPct DECIMAL(4,2),
    LineTotal DECIMAL(12,2),

    FOREIGN KEY (OrderID)
        REFERENCES customer_orders(OrderID),

    FOREIGN KEY (ProductID)
        REFERENCES products(ProductID)
);


Select Count(*) From customers; Select * From customers;

Select Count(*) From products; Select * From products;

Select Count(*) From customer_orders; Select * From customer_orders; 

Select Count(*) From order_details; Select * From order_details;



-- SQL business analysis

-- The analysis will cover five areas:

-- Overall sales performance

-- Monthly revenue trends

-- Product and category performance

-- Customer behaviour and repeat purchases

-- Order status and payment analysis


-- Query 1 - Overall business performance (KPIs)
-- How is the e-commerce business performing overall?

SELECT
    COUNT(DISTINCT o.OrderID) AS Total_Orders,

    COUNT(DISTINCT CASE
        WHEN o.OrderStatus = 'Completed'
        THEN o.OrderID
    END) AS Completed_Orders,

    COUNT(DISTINCT CASE
        WHEN o.OrderStatus = 'Cancelled'
        THEN o.OrderID
    END) AS Cancelled_Orders,

    COUNT(DISTINCT CASE
        WHEN o.OrderStatus = 'Returned'
        THEN o.OrderID
    END) AS Returned_Orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.OrderStatus = 'Completed'
            THEN o.OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Completed_Percentage,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.OrderStatus = 'Cancelled'
            THEN o.OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Cancelled_Percentage,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.OrderStatus = 'Returned'
            THEN o.OrderID
        END) * 100.0 /
        NULLIF(COUNT(DISTINCT o.OrderID), 0),
        2
    ) AS Returned_Percentage,

    ROUND(
        SUM(CASE
            WHEN o.OrderStatus = 'Completed'
            THEN od.LineTotal
            ELSE 0
        END),
        2
    ) AS Total_Revenue,

    ROUND(
        SUM(CASE
            WHEN o.OrderStatus = 'Completed'
            THEN od.LineTotal
            ELSE 0
        END) /
        NULLIF(
            COUNT(DISTINCT CASE
                WHEN o.OrderStatus = 'Completed'
                THEN o.OrderID
            END),
            0
        ),
        2
    ) AS Average_Order_Value

FROM customer_orders o
LEFT JOIN order_details od
    ON o.OrderID = od.OrderID;
    
-- Query 2 - Monthly revenue analysis
-- Which month generate the highest revenue?

SELECT
    DATE_FORMAT(o.OrderDate, '%Y-%m') AS Sales_Month,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    ROUND(SUM(od.LineTotal), 2) AS Monthly_Revenue
FROM customer_orders o
JOIN order_details od
    ON o.OrderID = od.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY DATE_FORMAT(o.OrderDate, '%Y-%m')
ORDER BY Sales_Month;

-- Query 3 — Product category performance
-- Which product categories contribute the most revenue?

SELECT
    p.Category,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    SUM(od.Quantity) AS Units_Sold,
    ROUND(SUM(od.LineTotal), 2) AS Total_Revenue
FROM customer_orders o
JOIN order_details od
    ON o.OrderID = od.OrderID
JOIN products p
    ON od.ProductID = p.ProductID
WHERE o.OrderStatus = 'Completed'
GROUP BY p.Category
ORDER BY Total_Revenue DESC; 

-- Query 4 – Top 5 products by revenue
-- Which five products generate the highest revenue?

SELECT
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(od.Quantity) AS TotalQuantitySold,
    ROUND(SUM(od.LineTotal), 2) AS TotalRevenue
FROM customer_orders o
JOIN order_details od
    ON o.OrderID = od.OrderID
JOIN products p
    ON od.ProductID = p.ProductID
WHERE o.OrderStatus = 'Completed'
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category
ORDER BY TotalRevenue DESC
LIMIT 5;

-- Business insights
-- Fashion dominates: Two of the top five products belong to Fashion.
-- Sneakers 4 leads: It generates the highest revenue at 80,318.95.
-- Beauty performs strongly: Two perfume products also feature in the top five.
-- Books have a presence: Data Analytics Book 1 ranks fifth.

-- Query 5 – Revenue by city
-- Which cities generate the highest revenue?

SELECT
    c.City,
    COUNT(DISTINCT o.OrderID) AS TotalCompletedOrders,
    ROUND(SUM(od.LineTotal), 2) AS TotalRevenue,
    ROUND(
        SUM(od.LineTotal) / COUNT(DISTINCT o.OrderID),
        2
    ) AS AverageOrderValue
FROM customers c
JOIN customer_orders o
    ON c.CustomerID = o.CustomerID
JOIN order_details od
    ON o.OrderID = od.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY c.City
ORDER BY TotalRevenue DESC;

-- Key business insights
-- Jowhar leads revenue with 596,465.57.
-- Mogadishu ranks second with 576,487.35 and 511 orders.
-- Borama has the highest average revenue per order at 1,135.05.
-- Garowe has the lowest revenue among the eight cities.

-- Query 6 - Payment method analysis
SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(
        COUNT(DISTINCT OrderID) * 100.0 /
        (SELECT COUNT(*) FROM customer_orders),
        2
    ) AS Order_Percentage
FROM customer_orders
GROUP BY PaymentMethod
ORDER BY Total_Orders DESC;

-- Query 7 — Top 10 customers by revenue
-- Who are our highest-value customers?

SELECT
    c.CustomerID,
    CONCAT(c.FirstName, ' ', c.LastName) AS Customer_Name,
    c.City,
    c.CustomerSegment,
    COUNT(DISTINCT o.OrderID) AS Total_Orders,
    ROUND(SUM(od.LineTotal), 2) AS Total_Spending
FROM customers c
JOIN customer_orders o
    ON c.CustomerID = o.CustomerID
JOIN order_details od
    ON o.OrderID = od.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.City,
    c.CustomerSegment
ORDER BY Total_Spending DESC
LIMIT 10;

-- Query 8 – Customer segmentation by spending:
-- How are customers distributed across different customer segments?

SELECT
    CustomerSegment,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    ROUND(
        COUNT(DISTINCT CustomerID) * 100.0 /
        (SELECT COUNT(DISTINCT CustomerID) FROM customers),
        2
    ) AS Customer_Percentage
FROM customers
GROUP BY CustomerSegment
ORDER BY Total_Customers DESC;

-- Query 9 — Product quantity analysis
-- Which products sell the highest quantities?

SELECT
    p.ProductName,
    p.Category,
    SUM(od.Quantity) AS Total_Quantity_Sold
FROM products p
JOIN order_details od
    ON p.ProductID = od.ProductID
JOIN customer_orders o
    ON od.OrderID = o.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY
    p.ProductID,
    p.ProductName,
    p.Category
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;

-- Product quantity by category (Revenue vs Quantity by Product Category)
SELECT
    p.Category,
    SUM(od.Quantity) AS Total_Quantity_Sold,
    ROUND(SUM(od.LineTotal), 2) AS Total_Revenue
FROM products p
JOIN order_details od
    ON p.ProductID = od.ProductID
JOIN customer_orders o
    ON od.OrderID = o.OrderID
WHERE o.OrderStatus = 'Completed'
GROUP BY p.Category
ORDER BY Total_Quantity_Sold DESC;

-- Query 10 – Monthly revenue growth (MoM)
-- This calculates month-over-month revenue growth.

WITH MonthlyRevenue AS (
    SELECT
        DATE_FORMAT(o.OrderDate, '%Y-%m') AS RevenueMonth,
        SUM(od.LineTotal) AS Revenue
    FROM customer_orders o
    JOIN order_details od
        ON o.OrderID = od.OrderID
    WHERE o.OrderStatus = 'Completed'
    GROUP BY DATE_FORMAT(o.OrderDate, '%Y-%m')
),
RevenueGrowth AS (
    SELECT
        RevenueMonth,
        Revenue,
        LAG(Revenue) OVER (ORDER BY RevenueMonth) AS PreviousMonthRevenue
    FROM MonthlyRevenue
)
SELECT
    RevenueMonth,
    ROUND(Revenue, 2) AS Revenue,
    ROUND(PreviousMonthRevenue, 2) AS PreviousMonthRevenue,
    ROUND(
        (Revenue - PreviousMonthRevenue)
        / NULLIF(PreviousMonthRevenue, 0) * 100,
        2
    ) AS MoM_Growth_Percentage
FROM RevenueGrowth
ORDER BY RevenueMonth;

-- Analysis period- Jan 2024 – Dec 2025
-- Total months- 24
-- Highest monthly revenue- October 2025
-- Highest revenue- 211,435.31
-- Lowest monthly revenue- February 2024
-- Lowest revenue- 157,816.84

-- Important business insights:
-- 1. October 2025 was the strongest month
-- Revenue reached 211,435.31, the highest monthly value in the dataset.

-- 2. February 2024 experienced a significant decline
-- Revenue dropped by 26.38% compared with January 2024.

-- 3. September 2024 showed strong growth
-- Revenue increased by 15.64% compared with August 2024.

-- 4. April 2025 performed well
-- Revenue grew by 13.09% compared with March 2025.

-- 5. December 2025 experienced a decline
-- Revenue decreased by 1.42% compared with November 2025.



-- Business insights
-- Strong completion rate: 87.96% of orders were completed.
-- Cancellation rate: 7.08% of orders were cancelled.
-- Return rate: 4.96% of orders were returned.
-- Opportunity: The business can investigate reasons for cancellations and returns to improve customer experience.


-- DROP TABLE IF EXISTS customers;









