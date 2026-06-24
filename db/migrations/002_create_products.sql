CREATE TABLE dbo.Products (
    ProductID INT IDENTITY(1,1) NOT NULL,
    Slug NVARCHAR(180) NOT NULL,
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    PriceCents INT NOT NULL,
    Currency CHAR(3) NOT NULL CONSTRAINT DF_Products_Currency DEFAULT ('usd'),
    StripePriceID NVARCHAR(255) NOT NULL,
    ProductType NVARCHAR(50) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Products_IsActive DEFAULT (1),
    ImagePath NVARCHAR(500) NULL,
    DownloadFilePath NVARCHAR(500) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Products_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    CreatedBy NVARCHAR(120) NULL,
    UpdatedBy NVARCHAR(120) NULL,
    CONSTRAINT PK_Products PRIMARY KEY CLUSTERED (ProductID),
    CONSTRAINT UQ_Products_Slug UNIQUE (Slug),
    CONSTRAINT CK_Products_PriceCents CHECK (PriceCents >= 0),
    CONSTRAINT CK_Products_ProductType CHECK (ProductType IN ('ebook', 'audio', 'course', 'physical', 'service', 'other'))
);

CREATE INDEX IX_Products_IsActive_Slug
ON dbo.Products (IsActive, Slug);
