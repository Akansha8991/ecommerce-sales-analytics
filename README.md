# E-Commerce Sales Analytics (2024–2025)

An end-to-end E-Commerce Sales Analytics project using **Microsoft Excel, MySQL, and Power BI** to analyse sales performance, customer behaviour, product trends, and business KPIs across 2024–2025.

## 1. Project Overview

This project analyses e-commerce transactional data from January 2024 to December 2025 to evaluate sales performance, customer purchasing behaviour, product performance, and sales trends.

## 2. Business Objectives

- Evaluate overall revenue and order performance.
- Analyse completed, cancelled, and returned orders.
- Identify top-performing product categories and products.
- Understand customer purchasing patterns and repeat purchases.
- Compare sales performance across cities and payment methods.
- Track monthly revenue trends and month-over-month growth.
- Build interactive dashboards to support business decisions.

## 3. Tools Used

- Microsoft Excel
- MySQL
- Microsoft Power BI

## 4. Dataset Overview

The project uses four datasets:

| Dataset | Records |
|---|---:|
| Customers | 2,000 |
| Orders | 5,000 |
| Order Details | 12,000 |
| Products | 120 |
| **Total Records** | **19,120** |

## 5. Project Workflow

- **Data Collection**
  - Worked with four datasets covering customers, orders, order details, and products.

- **Data Cleaning**
  - Inspected data quality.
  - Checked for missing values and duplicate records.
  - Standardised inconsistent values.

- **SQL Analysis**
  - Used MySQL JOINs, aggregations, filtering, and conditional logic to analyse business performance.

- **Data Modelling**
  - Established relationships between customers, orders, order details, and products in Power BI.

- **DAX Calculations**
  - Created measures for revenue, orders, Average Order Value (AOV), completion rate, and customer metrics.

- **Dashboard Development**
  - Built interactive dashboards to communicate business performance and customer insights.

## 6. Data Model & Relationships

The Power BI data model consists of four main tables and a Calendar table.

### Tables

- **Customers:** Customer information and registration details.
- **Orders:** Order dates, customer IDs, payment methods, and order statuses.
- **Order Details:** Product quantities, prices, and line totals for each order.
- **Products:** Product names, categories, and product IDs.
- **Calendar:** Date dimension used for time-based analysis.

### Relationships

- Customers (1) → Orders (*), using `CustomerID`.
- Orders (1) → Order Details (*), using `OrderID`.
- Products (1) → Order Details (*), using `ProductID`.
- Calendar (1) → Orders (*), using `Date` and `OrderDate`.

## 7. SQL Analysis

MySQL was used to answer key business questions through:

- Overall business performance and KPI analysis.
- Order status and completion rate analysis.
- Monthly revenue and growth analysis.
- Revenue by product category and city.
- Payment method analysis.
- Customer segmentation.
- Top customers by revenue.
- Customer order frequency.
- Top products by quantity sold.

### SQL Concepts Used

- JOINs
- GROUP BY
- Aggregate functions
- CASE statements
- Subqueries
- Date functions

## 8. Power BI Dashboard

The project includes two interactive dashboard pages.

### Page 1: Business Performance Overview

This dashboard covers:

- Revenue and order KPIs.
- Monthly revenue trends and growth.
- Revenue by product category and city.
- Payment method distribution.
- Order status distribution.
- Customer segment performance.
- Top-performing products.

### Page 2: Customer & Product Insights

This dashboard covers:

- Customer distribution by segment and city.
- Top customers by revenue.
- Customer registration trends.
- Completed order frequency by customer.
- Top products by quantity sold.
- Revenue versus quantity by product category.

## 9. Key Business Insights

- **Revenue Performance**
  - Generated ₹43,83,105.81 in revenue from completed orders across 2024–2025.

- **Order Completion & AOV**
  - 87.96% of the 5,000 orders were completed.
  - Average Order Value (AOV) was ₹996.61.

- **Product Categories**
  - Fashion was the highest revenue-generating category, contributing ₹10,08,670.72.

- **Customer Segments**
  - Consumer customers represented the largest customer segment, with 1,328 customers.

- **Payment Preferences**
  - Mobile Money was the most frequently used payment method, accounting for 2,014 orders.

- **Monthly Performance**
  - October 2025 recorded the highest monthly revenue at ₹2,11,435.31.

## 10. Business Recommendations

- **Improve Order Fulfilment**
  - Investigate cancellation and return reasons to improve order fulfilment.

- **Focus on High-Performing Categories**
  - Focus marketing campaigns on high-performing product categories.

- **Improve Customer Retention**
  - Encourage repeat purchases through targeted customer retention campaigns.

- **Identify Regional Growth Opportunities**
  - Analyse city-level performance to identify opportunities for regional growth.

- **Strengthen Sales Planning**
  - Monitor monthly revenue trends to improve sales planning and forecasting.