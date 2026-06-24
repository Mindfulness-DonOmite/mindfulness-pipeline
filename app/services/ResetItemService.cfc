component output="false" {

  property name="dsn";

  public any function init(required struct config) {
    if (!structKeyExists(arguments.config, "dsn") || !len(trim(arguments.config.dsn))) {
      throw(type = "ConfigurationError", message = "Datasource is not configured for reset items.");
    }

    variables.dsn = trim(arguments.config.dsn);
    return this;
  }

  public query function listActive() {
    return queryExecute(
      "
        SELECT
          ResetItemID,
          Slug,
          Title,
          ShortDescription,
          Duration,
          Category,
          SortOrder,
          CreatedAt,
          UpdatedAt
        FROM dbo.ResetItems
        WHERE IsActive = :isActive
        ORDER BY SortOrder ASC, Title ASC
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
          ResetItemID,
          Slug,
          Title,
          ShortDescription,
          Body,
          Duration,
          Category,
          SortOrder,
          CreatedAt,
          UpdatedAt
        FROM dbo.ResetItems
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

  public query function listAdmin() {
    return queryExecute(
      "
        SELECT
          ResetItemID,
          Slug,
          Title,
          Duration,
          Category,
          SortOrder,
          IsActive,
          CreatedAt,
          UpdatedAt
        FROM dbo.ResetItems
        ORDER BY SortOrder ASC, Title ASC
      ",
      {},
      { datasource = variables.dsn }
    );
  }

  public query function getById(required numeric resetItemId) {
    return queryExecute(
      "
        SELECT TOP 1
          ResetItemID,
          Slug,
          Title,
          ShortDescription,
          Body,
          Duration,
          Category,
          SortOrder,
          IsActive,
          CreatedAt,
          UpdatedAt,
          CreatedBy,
          UpdatedBy
        FROM dbo.ResetItems
        WHERE ResetItemID = :resetItemId
      ",
      {
        resetItemId = { value = arguments.resetItemId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public boolean function slugExists(required string slug, numeric exceptResetItemId = 0) {
    var result = queryExecute(
      "
        SELECT TOP 1 ResetItemID
        FROM dbo.ResetItems
        WHERE Slug = :slug
          AND ResetItemID <> :exceptResetItemId
      ",
      {
        slug = { value = arguments.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
        exceptResetItemId = { value = arguments.exceptResetItemId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );

    return result.recordCount GT 0;
  }

  public numeric function saveAdminResetItem(required struct resetItem) {
    var resetItemId = val(arguments.resetItem.resetItemId ?: 0);
    var params = {
      slug = { value = arguments.resetItem.slug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
      title = { value = arguments.resetItem.title, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
      shortDescription = { value = arguments.resetItem.shortDescription, cfsqltype = "cf_sql_nvarchar", maxlength = 500, null = !len(arguments.resetItem.shortDescription) },
      body = { value = arguments.resetItem.body, cfsqltype = "cf_sql_longnvarchar" },
      duration = { value = arguments.resetItem.duration, cfsqltype = "cf_sql_nvarchar", maxlength = 50, null = !len(arguments.resetItem.duration) },
      category = { value = arguments.resetItem.category, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.resetItem.category) },
      sortOrder = { value = arguments.resetItem.sortOrder, cfsqltype = "cf_sql_integer" },
      isActive = { value = arguments.resetItem.isActive, cfsqltype = "cf_sql_bit" },
      updatedBy = { value = arguments.resetItem.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.resetItem.updatedBy) }
    };

    if (resetItemId GT 0) {
      params.resetItemId = { value = resetItemId, cfsqltype = "cf_sql_integer" };

      queryExecute(
        "
          UPDATE dbo.ResetItems
          SET
            Slug = :slug,
            Title = :title,
            ShortDescription = :shortDescription,
            Body = :body,
            Duration = :duration,
            Category = :category,
            SortOrder = :sortOrder,
            IsActive = :isActive,
            UpdatedAt = SYSUTCDATETIME(),
            UpdatedBy = :updatedBy
          WHERE ResetItemID = :resetItemId
        ",
        params,
        { datasource = variables.dsn }
      );

      return resetItemId;
    }

    params.createdBy = { value = arguments.resetItem.updatedBy, cfsqltype = "cf_sql_nvarchar", maxlength = 120, null = !len(arguments.resetItem.updatedBy) };

    var result = queryExecute(
      "
        INSERT INTO dbo.ResetItems (
          Slug,
          Title,
          ShortDescription,
          Body,
          Duration,
          Category,
          SortOrder,
          IsActive,
          CreatedBy,
          UpdatedBy
        )
        OUTPUT INSERTED.ResetItemID
        VALUES (
          :slug,
          :title,
          :shortDescription,
          :body,
          :duration,
          :category,
          :sortOrder,
          :isActive,
          :createdBy,
          :updatedBy
        )
      ",
      params,
      { datasource = variables.dsn }
    );

    return result.ResetItemID[1];
  }

}
