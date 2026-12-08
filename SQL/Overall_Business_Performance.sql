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
        LAG(Revenue) OVER (ORDER BY RevenueMonth) AS Previous_Month_Revenue
    FROM MonthlyRevenue
)
SELECT
    RevenueMonth,
    ROUND(Revenue, 2) AS Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Month_Revenue,
    ROUND(
        (Revenue - Previous_Month_Revenue)
        / NULLIF(Previous_Month_Revenue, 0) * 100,
        2
    ) AS MoM_Growth_Percentage
FROM RevenueGrowth
ORDER BY RevenueMonth;





