CREATE TABLE dbo.ResetItems (
    ResetItemID INT IDENTITY(1,1) NOT NULL,
    Slug NVARCHAR(180) NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    ShortDescription NVARCHAR(500) NULL,
    Body NVARCHAR(MAX) NOT NULL,
    Duration NVARCHAR(50) NULL,
    Category NVARCHAR(120) NULL,
    SortOrder INT NOT NULL CONSTRAINT DF_ResetItems_SortOrder DEFAULT (100),
    IsActive BIT NOT NULL CONSTRAINT DF_ResetItems_IsActive DEFAULT (0),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_ResetItems_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_ResetItems_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    CreatedBy NVARCHAR(120) NULL,
    UpdatedBy NVARCHAR(120) NULL,
    CONSTRAINT PK_ResetItems PRIMARY KEY CLUSTERED (ResetItemID),
    CONSTRAINT UQ_ResetItems_Slug UNIQUE (Slug),
    CONSTRAINT CK_ResetItems_SortOrder CHECK (SortOrder >= 0)
);

CREATE INDEX IX_ResetItems_IsActive_SortOrder_Title
ON dbo.ResetItems (IsActive, SortOrder, Title);
