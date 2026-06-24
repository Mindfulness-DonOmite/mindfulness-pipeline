CREATE TABLE dbo.Articles (
    ArticleID INT IDENTITY(1,1) NOT NULL,
    Slug NVARCHAR(180) NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    SeoTitle NVARCHAR(255) NULL,
    MetaDescription NVARCHAR(320) NULL,
    CanonicalUrl NVARCHAR(500) NULL,
    Summary NVARCHAR(1000) NULL,
    Body NVARCHAR(MAX) NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Articles_Status DEFAULT ('draft'),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Articles_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Articles_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    PublishedAt DATETIME2(0) NULL,
    CreatedBy NVARCHAR(120) NULL,
    UpdatedBy NVARCHAR(120) NULL,
    CONSTRAINT PK_Articles PRIMARY KEY CLUSTERED (ArticleID),
    CONSTRAINT UQ_Articles_Slug UNIQUE (Slug),
    CONSTRAINT CK_Articles_Status CHECK (Status IN ('draft', 'published'))
);

CREATE INDEX IX_Articles_Status_PublishedAt
ON dbo.Articles (Status, PublishedAt DESC);
