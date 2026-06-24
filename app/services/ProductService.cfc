component output="false" {

  property name="dsn";

  public any function init(required struct config) {
    if (!structKeyExists(arguments.config, "dsn") || !len(trim(arguments.config.dsn))) {
      throw(type = "ConfigurationError", message = "Datasource is not configured for products.");
    }

    variables.dsn = trim(arguments.config.dsn);
    return this;
  }

  public query function listActive() {
    return queryExecute(
      "
        SELECT
          ProductID,
          Slug,
          Name,
          Description,
          PriceCents,
          Currency,
          ProductType,
          ImagePath,
          LandingPageUrl,
          CreatedAt,
          UpdatedAt
        FROM dbo.Products
        WHERE IsActive = :isActive
        ORDER BY Name ASC
      ",
      {
        isActive = { value = 1, cfsqltype = "cf_sql_bit" }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getActiveBySlug(required string slug) {
    return queryExecute(
      "
        SELECT TOP 1
          ProductID,
          Slug,
          Name,
          Description,
          PriceCents,
          Currency,
          ProductType,
          ImagePath,
          DownloadFilePath,
          CreatedAt,
          UpdatedAt
        FROM dbo.Products
        WHERE IsActive = :isActive
          AND Slug = :slug
      ",
      {
        isActive = { value = 1, cfsqltype = "cf_sql_bit" },
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getActiveById(required numeric productId) {
    return queryExecute(
      "
        SELECT TOP 1
          ProductID,
          Slug,
          Name,
          Description,
          PriceCents,
          Currency,
          ProductType,
          ImagePath,
          DownloadFilePath,
          CreatedAt,
          UpdatedAt
        FROM dbo.Products
        WHERE IsActive = :isActive
          AND ProductID = :productId
      ",
      {
        isActive = { value = 1, cfsqltype = "cf_sql_bit" },
        productId = { value = arguments.productId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getCheckoutBySlug(required string slug) {
    return queryExecute(
      "
        SELECT TOP 1
          ProductID,
          Slug,
          Name,
          PriceCents,
          Currency,
          StripePriceID,
          ProductType,
          LandingPageUrl
        FROM dbo.Products
        WHERE IsActive = :isActive
          AND Slug = :slug
      ",
      {
        isActive = { value = 1, cfsqltype = "cf_sql_bit" },
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 }
      },
      { datasource = variables.dsn }
    );
  }

  public string function formatPrice(required numeric priceCents, string currency = "usd") {
    return uCase(arguments.currency) & " " & numberFormat(arguments.priceCents / 100, "9,999.00");
  }

  public query function listAdmin() {
    return queryExecute(
      "
        SELECT
          ProductID,
          Slug,
          Name,
          PriceCents,
          Currency,
          ProductType,
          IsActive,
          LandingPageUrl,
          CreatedAt,
          UpdatedAt
        FROM dbo.Products
        ORDER BY UpdatedAt DESC, CreatedAt DESC
      ",
      {},
      { datasource = variables.dsn }
    );
  }

  public query function getById(required numeric productId) {
    return queryExecute(
      "
        SELECT TOP 1
          ProductID,
          Slug,
          Name,
          Description,
          PriceCents,
          Currency,
          StripePriceID,
          ProductType,
          IsActive,
          ImagePath,
          DownloadFilePath,
          LandingPageUrl,
          CreatedAt,
          UpdatedAt,
          CreatedBy,
          UpdatedBy
        FROM dbo.Products
        WHERE ProductID = :productId
      ",
      {
        productId = { value = arguments.productId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public boolean function slugExists(required string slug, numeric exceptProductId = 0) {
    var result = queryExecute(
      "
        SELECT TOP 1 ProductID
        FROM dbo.Products
        WHERE Slug = :slug
          AND ProductID <> :exceptProductId
      ",
      {
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
        exceptProductId = { value = arguments.exceptProductId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );

    return result.recordCount GT 0;
  }

  public numeric function saveAdminProduct(required struct product) {
    var productId = val(arguments.product.productId ?: 0);
    var params = {
      slug = { value = arguments.product.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
      name = { value = arguments.product.name, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
      description = { value = arguments.product.description, cfsqltype = "cf_sql_longnvarchar", null = !len(arguments.product.description) },
      priceCents = { value = arguments.product.priceCents, cfsqltype = "cf_sql_integer" },
      currency = { value = arguments.product.currency, cfsqltype = "cf_sql_char", maxlength = 3 },
      stripePriceId = { value = arguments.product.stripePriceId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
      productType = { value = arguments.product.productType, cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
      isActive = { value = arguments.product.isActive, cfsqltype = "cf_sql_bit" },
      imagePath = { value = arguments.product.imagePath, cfsqltype = "cf_sql_nvarchar", maxlength = 500, null = !len(arguments.product.imagePath) },
      downloadFilePath = { value = arguments.product.downloadFilePath, cfsqltype = "cf_sql_nvarchar", maxlength = 500, null = !len(arguments.product.downloadFilePath) },
      landingPageUrl = { value = arguments.product.landingPageUrl, cfsqltype = "cf_sql_nvarchar", maxlength = 500, null = !len(arguments.product.landingPageUrl) },
      updatedBy = { value = arguments.product.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.product.updatedBy) }
    };

    if (productId GT 0) {
      params.productId = { value = productId, cfsqltype = "cf_sql_integer" };

      queryExecute(
        "
          UPDATE dbo.Products
          SET
            Slug = :slug,
            Name = :name,
            Description = :description,
            PriceCents = :priceCents,
            Currency = :currency,
            StripePriceID = :stripePriceId,
            ProductType = :productType,
            IsActive = :isActive,
            ImagePath = :imagePath,
            DownloadFilePath = :downloadFilePath,
            LandingPageUrl = :landingPageUrl,
            UpdatedAt = SYSUTCDATETIME(),
            UpdatedBy = :updatedBy
          WHERE ProductID = :productId
        ",
        params,
        { datasource = variables.dsn }
      );

      return productId;
    }

    params.createdBy = { value = arguments.product.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.product.updatedBy) };

    var result = queryExecute(
      "
        INSERT INTO dbo.Products (
          Slug,
          Name,
          Description,
          PriceCents,
          Currency,
          StripePriceID,
          ProductType,
          IsActive,
          ImagePath,
          DownloadFilePath,
          LandingPageUrl,
          CreatedBy,
          UpdatedBy
        )
        OUTPUT INSERTED.ProductID
        VALUES (
          :slug,
          :name,
          :description,
          :priceCents,
          :currency,
          :stripePriceId,
          :productType,
          :isActive,
          :imagePath,
          :downloadFilePath,
          :landingPageUrl,
          :createdBy,
          :updatedBy
        )
      ",
      params,
      { datasource = variables.dsn }
    );

    return result.ProductID[1];
  }

}
