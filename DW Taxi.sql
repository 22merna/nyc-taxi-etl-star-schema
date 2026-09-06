-- ============================================================
-- Create Database
-- ============================================================

USE master;
GO

IF DB_ID('TaxiDataWarehouse') IS NOT NULL
BEGIN
    ALTER DATABASE TaxiDataWarehouse
    SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;

    DROP DATABASE TaxiDataWarehouse;
END
GO

CREATE DATABASE TaxiDataWarehouse;
GO

USE TaxiDataWarehouse;
GO


-- ============================================================
-- Create DW Schema
-- ============================================================

IF NOT EXISTS (
    SELECT *
    FROM sys.schemas
    WHERE name = 'dw'
)
BEGIN
    EXEC('CREATE SCHEMA dw');
END
GO


-- ============================================================
-- DimDate
-- ============================================================

CREATE TABLE dw.DimDate (
    DateKey     INT         NOT NULL PRIMARY KEY,
    FullDate    DATE        NOT NULL,
    [Year]      INT         NOT NULL,
    Quarter     INT         NOT NULL,
    [Month]     INT         NOT NULL,
    MonthName   VARCHAR(20) NOT NULL,
    [Day]       INT         NOT NULL,
    DayName     VARCHAR(20) NOT NULL,
    WeekOfYear  INT         NOT NULL,
    IsWeekend   BIT         NOT NULL
);
GO


-- ============================================================
-- DimTime
-- ============================================================

CREATE TABLE dw.DimTime (
    TimeKey  INT  NOT NULL PRIMARY KEY,
    FullTime TIME NOT NULL,
    [Hour]   INT NOT NULL,
    [Minute] INT NOT NULL,
    [Second] INT NOT NULL
);
GO


-- ============================================================
-- DimVendor
-- ============================================================

CREATE TABLE dw.DimVendor (
    VendorKey  INT IDENTITY(1,1) PRIMARY KEY,
    VendorID   INT NOT NULL UNIQUE,
    VendorName VARCHAR(100) NULL
);
GO


-- ============================================================
-- DimLocation
-- ============================================================

CREATE TABLE dw.DimLocation (
    LocationKey INT IDENTITY(1,1) PRIMARY KEY,
    LocationID  INT NOT NULL UNIQUE
);
GO


-- ============================================================
-- DimPaymentType
-- ============================================================

CREATE TABLE dw.DimPaymentType (
    PaymentTypeKey  INT IDENTITY(1,1) PRIMARY KEY,
    PaymentTypeCode INT NOT NULL UNIQUE,
    PaymentTypeName VARCHAR(50) NOT NULL
);
GO


-- ============================================================
-- FactTrips
-- ============================================================

CREATE TABLE dw.FactTrips (
    TripKey BIGINT IDENTITY(1,1) PRIMARY KEY,

    PickupDateKey INT NOT NULL
        REFERENCES dw.DimDate(DateKey),

    PickupTimeKey INT NOT NULL
        REFERENCES dw.DimTime(TimeKey),

    DropoffDateKey INT NOT NULL
        REFERENCES dw.DimDate(DateKey),

    DropoffTimeKey INT NOT NULL
        REFERENCES dw.DimTime(TimeKey),

    VendorKey INT NOT NULL
        REFERENCES dw.DimVendor(VendorKey),

    PaymentTypeKey INT NOT NULL
        REFERENCES dw.DimPaymentType(PaymentTypeKey),

    PickupLocationKey INT NOT NULL
        REFERENCES dw.DimLocation(LocationKey),

    DropoffLocationKey INT NOT NULL
        REFERENCES dw.DimLocation(LocationKey),

    RatecodeID SMALLINT NULL,
    StoreAndFwdFlag CHAR(1) NULL,
    PassengerCount SMALLINT NULL,

    TripDistance FLOAT NULL,
    TripDurationHours FLOAT NULL,
    SpeedMPH FLOAT NULL,

    FareAmount DECIMAL(10,2) NULL,
    Extra DECIMAL(10,2) NULL,
    MTATax DECIMAL(10,2) NULL,
    TipAmount DECIMAL(10,2) NULL,
    TollsAmount DECIMAL(10,2) NULL,
    ImprovementSurcharge DECIMAL(10,2) NULL,
    CongestionSurcharge DECIMAL(10,2) NULL,
    AirportFee DECIMAL(10,2) NULL,
    TotalAmount DECIMAL(10,2) NULL,
    CalculatedTotal DECIMAL(10,2) NULL,
    TotalDifference DECIMAL(10,2) NULL
);
GO


-- ============================================================
-- Verify Tables
-- ============================================================

SELECT 
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dw'
ORDER BY TABLE_NAME;
GO


-- Verify DimDate columns
SELECT 
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dw'
  AND TABLE_NAME = 'DimDate'
ORDER BY ORDINAL_POSITION;
GO