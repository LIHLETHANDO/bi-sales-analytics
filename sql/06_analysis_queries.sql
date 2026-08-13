-- ============================================
-- 06_analysis_queries.sql
-- Ad-hoc analytical queries and deep-dive examples
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- Q1: Total Revenue, Profit, Margin by Year
-- --------------------------------------------
SELECT
    [Year],
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    SUM(SalesAmount) / NULLIF(COUNT(DISTINCT OrderID),0) AS AvgOrderValue,
    SUM(Profit) / NULLIF(SUM(SalesAmount),0) AS MarginPct
FROM vw_SalesSummary
GROUP BY [Year]
ORDER BY [Year];
GO

-- --------------------------------------------
-- Q2: Revenue by Category and Quarter (Matrix)
-- --------------------------------------------
SELECT
    Category,
    [Year],
    [Quarter],
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit
FROM vw_SalesSummary
GROUP BY Category, [Year], [Quarter]
ORDER BY Category, [Year], [Quarter];
GO

-- --------------------------------------------
-- Q3: Top 10 Products by Revenue
-- --------------------------------------------
SELECT TOP 10
    ProductName,
    Category,
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    SUM(Profit) / NULLIF(SUM(SalesAmount),0) AS MarginPct
FROM vw_SalesSummary
GROUP BY ProductName, Category
ORDER BY Revenue DESC;
GO

-- --------------------------------------------
-- Q4: Bottom 10 Products by Margin
-- --------------------------------------------
SELECT TOP 10
    ProductName,
    Category,
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    SUM(Profit) / NULLIF(SUM(SalesAmount),0) AS MarginPct
FROM vw_SalesSummary
GROUP BY ProductName, Category
ORDER BY MarginPct ASC;
GO

-- --------------------------------------------
-- Q5: Monthly trend with YoY comparison
-- --------------------------------------------
WITH Monthly AS (
    SELECT
        [Year],
        [Month],
        SUM(SalesAmount) AS Revenue
    FROM vw_SalesSummary
    GROUP BY [Year], [Month]
)
SELECT
    m1.[Year],
    m1.[Month],
    m1.Revenue AS Revenue,
    m2.Revenue AS PriorYearRevenue,
    m1.Revenue - m2.Revenue AS YoYDelta,
    (m1.Revenue - m2.Revenue) / NULLIF(m2.Revenue,0) AS YoYGrowth
FROM Monthly m1
LEFT JOIN Monthly m2 ON m1.[Year] = m2.[Year] + 1 AND m1.[Month] = m2.[Month]
ORDER BY m1.[Year], m1.[Month];
GO

-- --------------------------------------------
-- Q6: Customer cohort: first purchase + lifetime value
-- --------------------------------------------
WITH FirstOrder AS (
    SELECT
        CustomerKey,
        MIN(DateKey) AS FirstDateKey
    FROM vw_SalesSummary
    GROUP BY CustomerKey
)
SELECT
    c.CustomerKey,
    c.CustomerName,
    c.Segment,
    f.FirstDateKey,
    d.[Year] AS FirstYear,
    SUM(s.SalesAmount) AS LifetimeValue
FROM FirstOrder f
INNER JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
INNER JOIN DimDate d ON f.FirstDateKey = d.DateKey
INNER JOIN vw_SalesSummary s ON c.CustomerKey = s.CustomerKey
GROUP BY c.CustomerKey, c.CustomerName, c.Segment, f.FirstDateKey, d.[Year]
ORDER BY LifetimeValue DESC;
GO

-- --------------------------------------------
-- Q7: Discount impact analysis
-- --------------------------------------------
SELECT
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.05 THEN 'Low (<=5%)'
        WHEN Discount <= 0.10 THEN 'Medium (<=10%)'
        ELSE 'High (>10%)'
    END AS DiscountBand,
    COUNT(*) AS OrderCount,
    AVG(SalesAmount) AS AvgOrderValue,
    AVG(Profit) AS AvgProfit,
    AVG(ProfitMargin) AS AvgMargin
FROM vw_SalesSummary
GROUP BY
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.05 THEN 'Low (<=5%)'
        WHEN Discount <= 0.10 THEN 'Medium (<=10%)'
        ELSE 'High (>10%)'
    END
ORDER BY AvgOrderValue DESC;
GO

-- --------------------------------------------
-- Q8: Region-wise market share
-- --------------------------------------------
WITH RegionSales AS (
    SELECT Region, SUM(SalesAmount) AS Revenue FROM vw_SalesSummary GROUP BY Region
),
Total AS (
    SELECT SUM(SalesAmount) AS TotalRevenue FROM vw_SalesSummary
)
SELECT
    r.Region,
    r.Revenue,
    t.TotalRevenue,
    CAST(r.Revenue AS DECIMAL(18,4)) / t.TotalRevenue AS MarketShare
FROM RegionSales r
CROSS JOIN Total t
ORDER BY MarketShare DESC;
GO
