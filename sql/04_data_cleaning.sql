-- ============================================
-- 04_data_cleaning.sql
-- Data quality checks, standardisation and fixes
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- 1. Check for missing/null keys in FactSales
-- --------------------------------------------
SELECT 
    'Missing DateKey' AS CheckType, COUNT(*) AS Issues
FROM FactSales f
LEFT JOIN DimDate d ON f.DateKey = d.DateKey
WHERE d.DateKey IS NULL

UNION ALL

SELECT 
    'Missing CustomerKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
WHERE c.CustomerKey IS NULL

UNION ALL

SELECT 
    'Missing ProductKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimProduct p ON f.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL;
GO

-- --------------------------------------------
-- 2. Standardise text case in dimension tables
-- --------------------------------------------
UPDATE DimCustomer SET CustomerName = UPPER(LEFT(CustomerName,1)) + LOWER(SUBSTRING(CustomerName,2,LEN(CustomerName)));
UPDATE DimProduct SET ProductName = UPPER(LEFT(ProductName,1)) + LOWER(SUBSTRING(ProductName,2,LEN(ProductName)));
UPDATE DimSalesRep SET SalesRepName = UPPER(LEFT(SalesRepName,1)) + LOWER(SUBSTRING(SalesRepName,2,LEN(SalesRepName)));
GO

-- --------------------------------------------
-- 3. Flag negative profit and extreme discounts
-- --------------------------------------------
SELECT 
    OrderID,
    SalesAmount,
    Profit,
    Discount,
    CASE 
        WHEN Profit < 0 THEN 'Loss'
        WHEN Discount > 0.15 THEN 'High Discount'
        ELSE 'OK'
    END AS QualityFlag
FROM FactSales
WHERE Profit < 0 OR Discount > 0.15
ORDER BY Profit ASC;
GO

-- --------------------------------------------
-- 4. Remove duplicate orders (if any)
-- --------------------------------------------
WITH Duplicates AS (
    SELECT 
        OrderID,
        ROW_NUMBER() OVER (PARTITION BY OrderID ORDER BY SaleKey) AS rn
    FROM FactSales
)
DELETE FROM Duplicates WHERE rn > 1;
GO

-- --------------------------------------------
-- 5. Validate date range consistency
-- --------------------------------------------
SELECT 
    MIN(DateKey) AS MinDateKey,
    MAX(DateKey) AS MaxDateKey,
    COUNT(DISTINCT DateKey) AS DistinctDates
FROM FactSales;
GO

-- --------------------------------------------
-- 6. Add computed column for Profit Margin in FactSales
-- --------------------------------------------
ALTER TABLE FactSales ADD ProfitMargin AS 
    CASE 
        WHEN SalesAmount = 0 THEN 0 
        ELSE CAST(Profit / SalesAmount AS DECIMAL(10,4)) 
    END PERSISTED;
GO
