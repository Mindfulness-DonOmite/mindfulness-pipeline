IF OBJECT_ID('dbo.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders (
        OrderID INT IDENTITY(1,1) NOT NULL,
        OrderNumber NVARCHAR(40) NOT NULL,
        StripeSessionID NVARCHAR(255) NOT NULL,
        StripePaymentIntentID NVARCHAR(255) NULL,
        CustomerEmail NVARCHAR(320) NULL,
        AmountTotalCents INT NOT NULL,
        Currency CHAR(3) NOT NULL,
        PaymentStatus NVARCHAR(50) NOT NULL,
        OrderStatus NVARCHAR(50) NOT NULL CONSTRAINT DF_Orders_OrderStatus DEFAULT ('paid'),
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Orders_CreatedAt DEFAULT (SYSUTCDATETIME()),
        UpdatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Orders_UpdatedAt DEFAULT (SYSUTCDATETIME()),
        PaidAt DATETIME2(0) NULL,
        CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID),
        CONSTRAINT UQ_Orders_OrderNumber UNIQUE (OrderNumber),
        CONSTRAINT UQ_Orders_StripeSessionID UNIQUE (StripeSessionID),
        CONSTRAINT CK_Orders_AmountTotalCents CHECK (AmountTotalCents >= 0)
    );
END;
GO

IF OBJECT_ID('dbo.OrderItems', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrderItems (
        OrderItemID INT IDENTITY(1,1) NOT NULL,
        OrderID INT NOT NULL,
        ProductID INT NOT NULL,
        ProductSlug NVARCHAR(180) NOT NULL,
        ProductName NVARCHAR(255) NOT NULL,
        ProductType NVARCHAR(50) NOT NULL,
        StripePriceID NVARCHAR(255) NOT NULL,
        Quantity INT NOT NULL CONSTRAINT DF_OrderItems_Quantity DEFAULT (1),
        UnitAmountCents INT NOT NULL,
        Currency CHAR(3) NOT NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_OrderItems_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT PK_OrderItems PRIMARY KEY CLUSTERED (OrderItemID),
        CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID),
        CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products (ProductID),
        CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
        CONSTRAINT CK_OrderItems_UnitAmountCents CHECK (UnitAmountCents >= 0)
    );
END;
GO

IF OBJECT_ID('dbo.StripeWebhookEvents', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.StripeWebhookEvents (
        StripeEventID NVARCHAR(255) NOT NULL,
        EventType NVARCHAR(100) NOT NULL,
        StripeCreatedAt DATETIME2(0) NULL,
        ProcessedAt DATETIME2(0) NULL,
        ProcessingStatus NVARCHAR(50) NOT NULL CONSTRAINT DF_StripeWebhookEvents_ProcessingStatus DEFAULT ('received'),
        ErrorMessage NVARCHAR(1000) NULL,
        StripeSessionID NVARCHAR(255) NULL,
        RawPayload NVARCHAR(MAX) NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_StripeWebhookEvents_CreatedAt DEFAULT (SYSUTCDATETIME()),
        CONSTRAINT PK_StripeWebhookEvents PRIMARY KEY CLUSTERED (StripeEventID)
    );
END;
GO

IF OBJECT_ID('dbo.DownloadEntitlements', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DownloadEntitlements (
        DownloadEntitlementID INT IDENTITY(1,1) NOT NULL,
        OrderID INT NOT NULL,
        OrderItemID INT NOT NULL,
        ProductID INT NOT NULL,
        ProductSlug NVARCHAR(180) NOT NULL,
        EntitlementTokenHash NVARCHAR(128) NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_DownloadEntitlements_IsActive DEFAULT (1),
        DownloadCount INT NOT NULL CONSTRAINT DF_DownloadEntitlements_DownloadCount DEFAULT (0),
        MaxDownloads INT NULL,
        ExpiresAt DATETIME2(0) NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_DownloadEntitlements_CreatedAt DEFAULT (SYSUTCDATETIME()),
        LastDownloadedAt DATETIME2(0) NULL,
        CONSTRAINT PK_DownloadEntitlements PRIMARY KEY CLUSTERED (DownloadEntitlementID),
        CONSTRAINT FK_DownloadEntitlements_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID),
        CONSTRAINT FK_DownloadEntitlements_OrderItems FOREIGN KEY (OrderItemID) REFERENCES dbo.OrderItems (OrderItemID),
        CONSTRAINT FK_DownloadEntitlements_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products (ProductID),
        CONSTRAINT CK_DownloadEntitlements_DownloadCount CHECK (DownloadCount >= 0),
        CONSTRAINT CK_DownloadEntitlements_MaxDownloads CHECK (MaxDownloads IS NULL OR MaxDownloads > 0)
    );
END;
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Orders_CustomerEmail' AND object_id = OBJECT_ID('dbo.Orders'))
BEGIN
    CREATE INDEX IX_Orders_CustomerEmail ON dbo.Orders (CustomerEmail);
END;
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_Orders_CreatedAt' AND object_id = OBJECT_ID('dbo.Orders'))
BEGIN
    CREATE INDEX IX_Orders_CreatedAt ON dbo.Orders (CreatedAt DESC);
END;
GO

IF OBJECT_ID('dbo.OrderItems', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_OrderItems_ProductID' AND object_id = OBJECT_ID('dbo.OrderItems'))
BEGIN
    CREATE INDEX IX_OrderItems_ProductID ON dbo.OrderItems (ProductID);
END;
GO

IF OBJECT_ID('dbo.DownloadEntitlements', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DownloadEntitlements_ProductSlug' AND object_id = OBJECT_ID('dbo.DownloadEntitlements'))
BEGIN
    CREATE INDEX IX_DownloadEntitlements_ProductSlug ON dbo.DownloadEntitlements (ProductSlug);
END;
GO

IF OBJECT_ID('dbo.DownloadEntitlements', 'U') IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'IX_DownloadEntitlements_IsActive' AND object_id = OBJECT_ID('dbo.DownloadEntitlements'))
BEGIN
    CREATE INDEX IX_DownloadEntitlements_IsActive ON dbo.DownloadEntitlements (IsActive);
END;
GO
