-- ============================================
-- 07_stored_procedures.sql
-- Production-ready stored procedures for BI dashboards
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- sp_GetSalesByPeriod: Filtered sales by date range
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_GetSalesByPeriod
    @StartDate DATE,
    @EndDate   DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        d.[Year],
        d.[Month],
        d.MonthName,
        COUNT(DISTINCT f.OrderID) AS Orders,
        SUM(f.Quantity) AS Units,
        SUM(f.SalesAmount) AS Revenue,
        SUM(f.Profit) AS Profit,
        SUM(f.Profit) / NULLIF(SUM(f.SalesAmount),0) AS Margin
    FROM FactSales f
    INNER JOIN DimDate d ON f.DateKey = d.DateKey
    WHERE d.[Date] BETWEEN @StartDate AND @EndDate
    GROUP BY d.[Year], d.[Month], d.MonthName
    ORDER BY d.[Year], d.[Month];
END;
GO

-- --------------------------------------------
-- sp_GetSalesByRep: Sales rep performance drill-down
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_GetSalesByRep
    @RepKey INT = NULL,
    @Year   INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        s.SalesRepKey,
        s.SalesRepName,
        r.Region,
        COUNT(DISTINCT f.OrderID) AS Orders,
        SUM(f.SalesAmount) AS Revenue,
        SUM(f.Profit) AS Profit
    FROM FactSales f
    INNER JOIN DimSalesRep s ON f.SalesRepKey = s.SalesRepKey
    INNER JOIN DimRegion r ON f.RegionKey = r.RegionKey
    INNER JOIN DimDate d ON f.DateKey = d.DateKey
    WHERE (@RepKey IS NULL OR s.SalesRepKey = @RepKey)
      AND (@Year IS NULL OR d.[Year] = @Year)
    GROUP BY s.SalesRepKey, s.SalesRepName, r.Region
    ORDER BY Revenue DESC;
END;
GO

-- --------------------------------------------
-- sp_GetProductRanking: Top / bottom N products
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_GetProductRanking
    @TopN       INT = 10,
    @OrderBy    VARCHAR(20) = 'Revenue', -- Revenue, Profit, Margin
    @SortDirection VARCHAR(4) = 'DESC'    -- ASC / DESC
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sql NVARCHAR(MAX);

    SET @Sql = N'
    SELECT TOP (' + CAST(@TopN AS VARCHAR(10)) + ')
        p.ProductName,
        p.Category,
        SUM(f.SalesAmount) AS Revenue,
        SUM(f.Profit) AS Profit,
        SUM(f.Profit) / NULLIF(SUM(f.SalesAmount),0) AS Margin
    FROM FactSales f
    INNER JOIN DimProduct p ON f.ProductKey = p.ProductKey
    GROUP BY p.ProductName, p.Category
    ORDER BY ' + 
        CASE @OrderBy
            WHEN 'Revenue' THEN 'SUM(f.SalesAmount)'
            WHEN 'Profit' THEN 'SUM(f.Profit)'
            WHEN 'Margin' THEN 'SUM(f.Profit) / NULLIF(SUM(f.SalesAmount),0)'
            ELSE 'SUM(f.SalesAmount)'
        END + ' ' + @SortDirection;

    EXEC sp_executesql @Sql;
END;
GO

-- --------------------------------------------
-- sp_GetCustomerDashboard: Customer summary card
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_GetCustomerDashboard
    @CustomerKey INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.CustomerKey,
        c.CustomerName,
        c.Segment,
        COUNT(DISTINCT f.OrderID) AS TotalOrders,
        SUM(f.SalesAmount) AS TotalRevenue,
        SUM(f.Profit) AS TotalProfit,
        MAX(d.[Date]) AS LastOrderDate,
        DATEDIFF(DAY, MAX(d.[Date]), GETDATE()) AS DaysSinceLastOrder
    FROM FactSales f
    INNER JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
    INNER JOIN DimDate d ON f.DateKey = d.DateKey
    WHERE (@CustomerKey IS NULL OR c.CustomerKey = @CustomerKey)
    GROUP BY c.CustomerKey, c.CustomerName, c.Segment
    ORDER BY TotalRevenue DESC;
END;
GO

-- --------------------------------------------
-- sp_GetMonthlyKPITargets: Variance vs target
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_GetMonthlyKPITargets
    @Year INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        d.[Year],
        d.[Month],
        d.MonthName,
        SUM(f.SalesAmount) AS ActualRevenue,
        SUM(f.Profit) AS ActualProfit,
        CAST(SUM(f.SalesAmount) * 1.10 AS DECIMAL(18,2)) AS TargetRevenue,
        CAST(SUM(f.Profit) * 1.15 AS DECIMAL(18,2)) AS TargetProfit,
        CAST(SUM(f.SalesAmount) * 1.10 AS DECIMAL(18,2)) - SUM(f.SalesAmount) AS RevenueVariance,
        CAST(SUM(f.Profit) * 1.15 AS DECIMAL(18,2)) - SUM(f.Profit) AS ProfitVariance
    FROM FactSales f
    INNER JOIN DimDate d ON f.DateKey = d.DateKey
    WHERE d.[Year] = @Year
    GROUP BY d.[Year], d.[Month], d.MonthName
    ORDER BY d.[Month];
END;
GO

-- --------------------------------------------
-- sp_RefreshMaterialized: Simulate ETL refresh
-- --------------------------------------------
CREATE OR ALTER PROCEDURE sp_RefreshMaterialized
AS
BEGIN
    SET NOCOUNT ON;

    PRINT 'Starting refresh...';

    -- In a real scenario, this would truncate and reload staging tables
    -- Rebuild indexes, update statistics, etc.

    UPDATE STATISTICS FactSales;
    UPDATE STATISTICS DimCustomer;
    UPDATE STATISTICS DimProduct;
    UPDATE STATISTICS DimRegion;
    UPDATE STATISTICS DimSalesRep;
    UPDATE STATISTICS DimDate;

    EXEC sp_recompile 'vw_SalesSummary';
    EXEC sp_recompile 'vw_MonthlySalesKPIs';
    EXEC sp_recompile 'vw_TopCustomers';
    EXEC sp_recompile 'vw_ProductPerformance';

    PRINT 'Refresh complete.';
END;
GO
