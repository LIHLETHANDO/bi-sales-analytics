-- ============================================
-- 08_indexes.sql
-- Performance tuning: indexes for reporting queries
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- FactSales: clustered index on SaleKey (PK already covers this)
-- Non-clustered indexes for common filter/group patterns
-- --------------------------------------------

-- Date filtering / grouping
CREATE NONCLUSTERED INDEX IX_FactSales_DateKey ON FactSales(DateKey);
GO

-- Customer drill-down
CREATE NONCLUSTERED INDEX IX_FactSales_CustomerKey ON FactSales(CustomerKey);
GO

-- Product analysis
CREATE NONCLUSTERED INDEX IX_FactSales_ProductKey ON FactSales(ProductKey);
GO

-- Region slicing
CREATE NONCLUSTERED INDEX IX_FactSales_RegionKey ON FactSales(RegionKey);
GO

-- Sales rep performance
CREATE NONCLUSTERED INDEX IX_FactSales_SalesRepKey ON FactSales(SalesRepKey);
GO

-- Composite index for period + product queries (common in YoY)
CREATE NONCLUSTERED INDEX IX_FactSales_Date_Product ON FactSales(DateKey, ProductKey) INCLUDE (SalesAmount, Profit, Quantity);
GO

-- Composite index for region + date queries
CREATE NONCLUSTERED INDEX IX_FactSales_Region_Date ON FactSales(RegionKey, DateKey) INCLUDE (SalesAmount, Profit);
GO

-- --------------------------------------------
-- Dimension table lookups
-- --------------------------------------------

CREATE NONCLUSTERED INDEX IX_DimCustomer_Segment ON DimCustomer(Segment);
GO

CREATE NONCLUSTERED INDEX IX_DimProduct_Category ON DimProduct(Category);
GO

CREATE NONCLUSTERED INDEX IX_DimProduct_SubCategory ON DimProduct(SubCategory);
GO

CREATE NONCLUSTERED INDEX IX_DimDate_Year_Month ON DimDate([Year], [Month]);
GO

CREATE NONCLUSTERED INDEX IX_DimDate_Quarter ON DimDate([Quarter]);
GO

CREATE NONCLUSTERED INDEX IX_DimDate_FiscalYear ON DimDate(FiscalYear);
GO

-- --------------------------------------------
-- Columnstore index for large analytical scans (optional)
-- Uncomment on SQL Server Enterprise Edition:
-- CREATE CLUSTERED COLUMNSTORE INDEX CCI_FactSales ON FactSales;
-- GO

-- --------------------------------------------
-- Update statistics after index creation
-- --------------------------------------------
UPDATE STATISTICS FactSales;
UPDATE STATISTICS DimCustomer;
UPDATE STATISTICS DimProduct;
UPDATE STATISTICS DimRegion;
UPDATE STATISTICS DimSalesRep;
UPDATE STATISTICS DimDate;
GO

-- Verify indexes
SELECT 
    t.name AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    i.is_primary_key AS IsPK
FROM sys.indexes i
INNER JOIN sys.tables t ON i.object_id = t.object_id
WHERE t.name IN ('FactSales','DimCustomer','DimProduct','DimRegion','DimSalesRep','DimDate')
ORDER BY t.name, i.name;
GO
