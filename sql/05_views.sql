-- ============================================
-- 05_views.sql
-- Reusable analytical views for reporting
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- vw_SalesSummary: Core joined view
-- --------------------------------------------
CREATE OR ALTER VIEW vw_SalesSummary AS
SELECT
    f.OrderID,
    f.DateKey,
    d.[Date],
    d.[Year],
    d.[Month],
    d.MonthName,
    d.[Quarter],
    d.FiscalYear,
    f.CustomerKey,
    c.CustomerName,
    c.Segment,
    c.City AS CustomerCity,
    c.[State] AS CustomerState,
    f.ProductKey,
    p.ProductName,
    p.Category,
    p.SubCategory,
    f.RegionKey,
    r.Region,
    r.[State] AS RegionState,
    f.SalesRepKey,
    s.SalesRepName,
    f.Quantity,
    f.SalesAmount,
    f.Discount,
    f.Profit,
    f.ShippingCost,
    f.OrderStatus,
    f.ProfitMargin
FROM FactSales f
INNER JOIN DimDate d ON f.DateKey = d.DateKey
INNER JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
INNER JOIN DimProduct p ON f.ProductKey = p.ProductKey
INNER JOIN DimRegion r ON f.RegionKey = r.RegionKey
INNER JOIN DimSalesRep s ON f.SalesRepKey = s.SalesRepKey;
GO

-- --------------------------------------------
-- vw_MonthlySalesKPIs: Monthly aggregation
-- --------------------------------------------
CREATE OR ALTER VIEW vw_MonthlySalesKPIs AS
SELECT
    [Year],
    [Month],
    MonthName,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(Quantity) AS UnitsSold,
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    AVG(SalesAmount) AS AvgOrderValue,
    SUM(Profit) / NULLIF(SUM(SalesAmount),0) AS ProfitMargin
FROM vw_SalesSummary
GROUP BY [Year], [Month], MonthName;
GO

-- --------------------------------------------
-- vw_TopCustomers: Customer ranking
-- --------------------------------------------
CREATE OR ALTER VIEW vw_TopCustomers AS
SELECT
    CustomerKey,
    CustomerName,
    Segment,
    COUNT(DISTINCT OrderID) AS OrderCount,
    SUM(SalesAmount) AS TotalRevenue,
    SUM(Profit) AS TotalProfit,
    SUM(SalesAmount) / NULLIF(COUNT(DISTINCT OrderID),0) AS AvgOrderValue
FROM vw_SalesSummary
GROUP BY CustomerKey, CustomerName, Segment;
GO

-- --------------------------------------------
-- vw_ProductPerformance: Product-level metrics
-- --------------------------------------------
CREATE OR ALTER VIEW vw_ProductPerformance AS
SELECT
    ProductKey,
    ProductName,
    Category,
    SubCategory,
    COUNT(DISTINCT OrderID) AS Orders,
    SUM(Quantity) AS UnitsSold,
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    SUM(Profit) / NULLIF(SUM(SalesAmount),0) AS ProfitMargin
FROM vw_SalesSummary
GROUP BY ProductKey, ProductName, Category, SubCategory;
GO

-- --------------------------------------------
-- vw_SalesRepPerformance: Rep-level metrics
-- --------------------------------------------
CREATE OR ALTER VIEW vw_SalesRepPerformance AS
SELECT
    SalesRepKey,
    SalesRepName,
    Region,
    COUNT(DISTINCT OrderID) AS Orders,
    SUM(SalesAmount) AS Revenue,
    SUM(Profit) AS Profit,
    SUM(SalesAmount) / NULLIF(COUNT(DISTINCT OrderID),0) AS AvgOrderValue
FROM vw_SalesSummary
GROUP BY SalesRepKey, SalesRepName, Region;
GO

-- --------------------------------------------
-- vw_YoYGrowth: Year-over-year comparison
-- --------------------------------------------
CREATE OR ALTER VIEW vw_YoYGrowth AS
WITH YearSales AS (
    SELECT
        [Year],
        SUM(SalesAmount) AS Revenue,
        SUM(Profit) AS Profit
    FROM vw_SalesSummary
    GROUP BY [Year]
)
SELECT
    cy.[Year] AS CurrentYear,
    cy.Revenue AS CurrentRevenue,
    py.Revenue AS PriorRevenue,
    cy.Revenue - py.Revenue AS RevenueChange,
    (cy.Revenue - py.Revenue) / NULLIF(py.Revenue,0) AS YoYGrowthPct
FROM YearSales cy
LEFT JOIN YearSales py ON cy.[Year] = py.[Year] + 1;
GO
