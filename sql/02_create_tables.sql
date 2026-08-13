-- ============================================
-- 02_create_tables.sql
-- Create star-schema dimension and fact tables
-- ============================================

USE BI_Sales_Analytics;
GO

-- --------------------------------------------
-- DimDate
-- --------------------------------------------
CREATE TABLE DimDate (
    DateKey         INT PRIMARY KEY,
    [Date]          DATE NOT NULL,
    [Year]          INT NOT NULL,
    [Quarter]       INT NOT NULL,
    [Month]         INT NOT NULL,
    MonthName       NVARCHAR(20) NOT NULL,
    [Day]           INT NOT NULL,
    DayOfWeek       INT NOT NULL,
    DayName         NVARCHAR(20) NOT NULL,
    IsWeekend       BIT NOT NULL,
    FiscalYear      INT NOT NULL,
    FiscalQuarter   INT NOT NULL
);
GO

CREATE UNIQUE INDEX IX_DimDate_Date ON DimDate([Date]);
GO

-- --------------------------------------------
-- DimCustomer
-- --------------------------------------------
CREATE TABLE DimCustomer (
    CustomerKey     INT PRIMARY KEY,
    CustomerID      NVARCHAR(20) NOT NULL,
    CustomerName    NVARCHAR(100) NOT NULL,
    Segment         NVARCHAR(50) NOT NULL,
    City            NVARCHAR(50) NOT NULL,
    [State]         NVARCHAR(50) NOT NULL,
    Region          NVARCHAR(50) NOT NULL,
    Country         NVARCHAR(50) NOT NULL,
    JoinDate        DATE NOT NULL
);
GO

CREATE UNIQUE INDEX IX_DimCustomer_CustomerID ON DimCustomer(CustomerID);
GO

-- --------------------------------------------
-- DimProduct
-- --------------------------------------------
CREATE TABLE DimProduct (
    ProductKey      INT PRIMARY KEY,
    ProductID       NVARCHAR(20) NOT NULL,
    ProductName     NVARCHAR(100) NOT NULL,
    Category        NVARCHAR(50) NOT NULL,
    SubCategory     NVARCHAR(50) NOT NULL,
    UnitCost        DECIMAL(10,2) NOT NULL,
    UnitPrice       DECIMAL(10,2) NOT NULL,
    Supplier        NVARCHAR(50) NOT NULL
);
GO

CREATE UNIQUE INDEX IX_DimProduct_ProductID ON DimProduct(ProductID);
GO

-- --------------------------------------------
-- DimRegion
-- --------------------------------------------
CREATE TABLE DimRegion (
    RegionKey       INT PRIMARY KEY,
    Region          NVARCHAR(50) NOT NULL,
    [State]         NVARCHAR(50) NOT NULL,
    City            NVARCHAR(50) NOT NULL,
    Country         NVARCHAR(50) NOT NULL,
    Market          NVARCHAR(50) NOT NULL
);
GO

-- --------------------------------------------
-- DimSalesRep
-- --------------------------------------------
CREATE TABLE DimSalesRep (
    SalesRepKey     INT PRIMARY KEY,
    SalesRepID      NVARCHAR(20) NOT NULL,
    SalesRepName    NVARCHAR(100) NOT NULL,
    Region          NVARCHAR(50) NOT NULL,
    HireDate        DATE NOT NULL,
    PerformanceRating NVARCHAR(20) NOT NULL,
    Email           NVARCHAR(100) NOT NULL
);
GO

CREATE UNIQUE INDEX IX_DimSalesRep_SalesRepID ON DimSalesRep(SalesRepID);
GO

-- --------------------------------------------
-- FactSales
-- --------------------------------------------
CREATE TABLE FactSales (
    SaleKey         INT IDENTITY(1,1) PRIMARY KEY,
    OrderID         NVARCHAR(20) NOT NULL,
    DateKey         INT NOT NULL,
    CustomerKey     INT NOT NULL,
    ProductKey      INT NOT NULL,
    RegionKey       INT NOT NULL,
    SalesRepKey     INT NOT NULL,
    Quantity        INT NOT NULL,
    SalesAmount     DECIMAL(12,2) NOT NULL,
    Discount        DECIMAL(5,4) NOT NULL,
    Profit          DECIMAL(12,2) NOT NULL,
    ShippingCost    DECIMAL(10,2) NOT NULL,
    OrderStatus     NVARCHAR(20) NOT NULL,

    CONSTRAINT FK_FactSales_DimDate FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
    CONSTRAINT FK_FactSales_DimCustomer FOREIGN KEY (CustomerKey) REFERENCES DimCustomer(CustomerKey),
    CONSTRAINT FK_FactSales_DimProduct FOREIGN KEY (ProductKey) REFERENCES DimProduct(ProductKey),
    CONSTRAINT FK_FactSales_DimRegion FOREIGN KEY (RegionKey) REFERENCES DimRegion(RegionKey),
    CONSTRAINT FK_FactSales_DimSalesRep FOREIGN KEY (SalesRepKey) REFERENCES DimSalesRep(SalesRepKey)
);
GO

CREATE INDEX IX_FactSales_DateKey ON FactSales(DateKey);
CREATE INDEX IX_FactSales_CustomerKey ON FactSales(CustomerKey);
CREATE INDEX IX_FactSales_ProductKey ON FactSales(ProductKey);
CREATE INDEX IX_FactSales_RegionKey ON FactSales(RegionKey);
CREATE INDEX IX_FactSales_SalesRepKey ON FactSales(SalesRepKey);
GO
