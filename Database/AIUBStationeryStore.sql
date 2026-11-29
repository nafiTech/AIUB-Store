/* =====================================================================
   AIUB Stationery Store - database setup
   Run this ONCE in SSMS, connected to  .\SQLEXPRESS  (Windows Authentication).
   It is safe to run again: it only creates what is missing.
   ===================================================================== */

IF DB_ID(N'dbAIUBStore') IS NULL
    CREATE DATABASE dbAIUBStore;
GO

USE dbAIUBStore;
GO

/* ---------- Users ---------- */
IF OBJECT_ID(N'dbo.tbl_users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_users
    (
        UserId       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_users PRIMARY KEY,
        FullName     NVARCHAR(100) NOT NULL,
        Phone        NVARCHAR(20)  NOT NULL,
        Username     NVARCHAR(30)  NOT NULL CONSTRAINT UQ_tbl_users_Username UNIQUE,
        PasswordHash NVARCHAR(255) NOT NULL,
        Role         NVARCHAR(10)  NOT NULL CONSTRAINT CK_tbl_users_Role CHECK (Role IN (N'User', N'Admin')),
        CreatedAt    DATETIME      NOT NULL CONSTRAINT DF_tbl_users_CreatedAt DEFAULT (GETDATE())
    );
END
GO

/* ---------- Categories ---------- */
IF OBJECT_ID(N'dbo.tbl_categories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_categories
    (
        CategoryId   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_categories PRIMARY KEY,
        CategoryName NVARCHAR(100)     NOT NULL CONSTRAINT UQ_tbl_categories_Name UNIQUE
    );
END
GO

/* ---------- Products ---------- */
IF OBJECT_ID(N'dbo.tbl_products', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_products
    (
        ProductId     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_products PRIMARY KEY,
        ProductName   NVARCHAR(150) NOT NULL,
        CategoryId    INT           NOT NULL CONSTRAINT FK_tbl_products_Category
                                    FOREIGN KEY REFERENCES dbo.tbl_categories (CategoryId),
        Price         DECIMAL(10,2) NOT NULL CONSTRAINT CK_tbl_products_Price CHECK (Price >= 0),
        StockQuantity INT           NOT NULL CONSTRAINT CK_tbl_products_Stock CHECK (StockQuantity >= 0),
        Description   NVARCHAR(500) NULL,
        CreatedAt     DATETIME      NOT NULL CONSTRAINT DF_tbl_products_CreatedAt DEFAULT (GETDATE())
    );
END
GO

/* ---------- Dummy categories ---------- */
INSERT INTO dbo.tbl_categories (CategoryName)
SELECT v.Name
FROM (VALUES (N'Pen'),
             (N'Notebook'),
             (N'Paper & Files'),
             (N'Drawing & Geometry'),
             (N'Calculator'),
             (N'Lab Items'),
             (N'Other')) AS v(Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.tbl_categories c WHERE c.CategoryName = v.Name);
GO

/* ---------- Dummy products (only inserted when the products table is empty) ---------- */
IF NOT EXISTS (SELECT 1 FROM dbo.tbl_products)
BEGIN
    INSERT INTO dbo.tbl_products (ProductName, CategoryId, Price, StockQuantity, Description)
    SELECT p.Name, c.CategoryId, p.Price, p.Stock, p.Descr
    FROM (VALUES
        (N'Ball Pen (Blue)',        N'Pen',                10.00,  200, N'Smooth writing ball pen, blue ink'),
        (N'Gel Pen (Black)',        N'Pen',                25.00,  120, N'0.5 mm gel pen, black ink'),
        (N'Highlighter Set',        N'Pen',                90.00,   40, N'Pack of 4 assorted colours'),
        (N'Notebook 200 Pages',     N'Notebook',          120.00,   80, N'Ruled notebook, hard cover'),
        (N'Spiral Notebook A5',     N'Notebook',           95.00,   60, N'Spiral bound, 120 pages'),
        (N'A4 Paper Ream',          N'Paper & Files',     520.00,   30, N'500 sheets, 80 gsm'),
        (N'Plastic File Folder',    N'Paper & Files',      35.00,   90, N'A4 size with button closure'),
        (N'Geometry Box',           N'Drawing & Geometry',180.00,   25, N'Compass, divider, protractor and rulers'),
        (N'Scientific Calculator',  N'Calculator',       1200.00,   15, N'240 functions, two-line display'),
        (N'Lab Record Book',        N'Lab Items',         140.00,   50, N'Plain and ruled pages for lab reports'),
        (N'Stapler',                N'Other',             150.00,    3, N'Standard desktop stapler'),
        (N'Sticky Notes',           N'Other',              45.00,   70, N'Pack of 100 notes')
    ) AS p(Name, CategoryName, Price, Stock, Descr)
    INNER JOIN dbo.tbl_categories c ON c.CategoryName = p.CategoryName;
END
GO

/* ---------- Quick check ---------- */
SELECT COUNT(*) AS Categories FROM dbo.tbl_categories;
SELECT COUNT(*) AS Products   FROM dbo.tbl_products;
GO
